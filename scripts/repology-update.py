#!/usr/bin/env python3
"""Scan recipe metadata without executing pacscripts; update verifiable releases."""
import argparse
import hashlib
import json
from pathlib import Path
import re
import shlex
import subprocess
import time
import urllib.error
import urllib.parse
import urllib.request

USER_AGENT = 'DebstallRecipeUpdater/1.0 (+https://github.com/Xdavius/debstall-recipes)'
ASSIGNMENT = re.compile(
    r'''^([A-Za-z_]\w*)=(\((?:[^'"()]|'[^']*'|"(?:\\.|[^"\\])*")*\)|[^\n]*)''',
    re.MULTILINE,
)
VARIABLE = re.compile(r'\$\{([A-Za-z_]\w*)\}|\$([A-Za-z_]\w*)')
VERSION = re.compile(r'[0-9]+(?:\.[0-9]+)*')
HASHES = {'sha256': 'sha256', 'sha512': 'sha512', 'sha384': 'sha384',
          'sha224': 'sha224', 'sha1': 'sha1', 'md5': 'md5', 'b2': 'blake2b'}
EMPTY_REPORT = '# Suivi Repology\n\nAucune mise à jour nécessitant une intervention manuelle.\n'


class ManualUpdate(ValueError):
    pass


def assignments(text):
    # Only inspect the global preamble; never source the shell script.
    preamble = re.split(r'^\s*(?:function\s+)?[\w-]+\s*\(\)\s*[({]', text, maxsplit=1, flags=re.M)[0]
    result = {}
    for match in ASSIGNMENT.finditer(preamble):
        name, raw = match.group(1, 2)
        array = raw.startswith('(')
        tokens = shlex.split(raw[1:-1] if array else raw, comments=True)
        result[name] = (tokens, match.start(2), match.end(2), array, raw)
    return result


def literal(fields, name):
    values = fields.get(name, ([],))[0]
    if len(values) != 1 or re.search(r'[$`\n]', values[0]):
        raise ManualUpdate(f'{name} doit être une valeur littérale unique')
    return values[0]


def check_expansion(raw):
    if re.search(r"'[^']*[$`][^']*'", raw) or '\\$' in raw:
        raise ManualUpdate('variables protégées par des quotes ou échappements : vérification manuelle')


def expand(value, fields, version, depth=0):
    if depth > 12:
        raise ManualUpdate('variables récursives')
    def replace(match):
        key = match.group(1) or match.group(2)
        if key == 'pkgver':
            return version
        values = fields.get(key, ([],))[0]
        if len(values) != 1:
            raise ManualUpdate(f'variable non résolue : {key}')
        check_expansion(fields[key][4])
        return expand(values[0], fields, version, depth + 1)
    value = VARIABLE.sub(replace, value)
    if re.search(r'[$`\n]', value):
        raise ManualUpdate('expression shell non prise en charge')
    return value


def newer(candidate, current):
    # Do not impose Debian ordering on upstream prereleases or rolling versions.
    if not VERSION.fullmatch(candidate) or not VERSION.fullmatch(current):
        return None
    a, b = [list(map(int, v.split('.'))) for v in (candidate, current)]
    size = max(len(a), len(b))
    return a + [0] * (size - len(a)) > b + [0] * (size - len(b))


class Repology:
    def __init__(self, fixtures=None):
        self.cache = {}
        self.fixtures = fixtures
        self.last_request = 0

    def get(self, project):
        if project in self.cache:
            return self.cache[project]
        if self.fixtures:
            data = json.loads((self.fixtures / f'{project}.json').read_text())
        else:
            url = 'https://repology.org/api/v1/project/' + urllib.parse.quote(project, safe='')
            for attempt in range(3):
                time.sleep(max(0, 1.1 - (time.monotonic() - self.last_request)))
                self.last_request = time.monotonic()
                try:
                    request = urllib.request.Request(url, headers={'User-Agent': USER_AGENT})
                    with urllib.request.urlopen(request, timeout=30) as response:
                        data = json.load(response)
                    break
                except urllib.error.HTTPError as error:
                    if error.code == 404:
                        data = []
                        break
                    if error.code not in (429, 500, 502, 503, 504) or attempt == 2:
                        raise
                    time.sleep(5 * (attempt + 1))
                except (urllib.error.URLError, TimeoutError):
                    if attempt == 2:
                        raise
                    time.sleep(5 * (attempt + 1))
        if not isinstance(data, list) or any(not isinstance(row, dict) for row in data):
            raise ValueError(f'réponse Repology invalide pour {project}')
        self.cache[project] = data
        return data


def download_hashes(url):
    if urllib.parse.urlsplit(url).scheme != 'https':
        raise ManualUpdate(f'la source doit utiliser HTTPS : {url}')
    request = urllib.request.Request(url, headers={'User-Agent': USER_AGENT})
    hashes = {name: hashlib.new(algo) for name, algo in HASHES.items()}
    with urllib.request.urlopen(request, timeout=60) as response:
        if urllib.parse.urlsplit(response.url).scheme != 'https':
            raise ManualUpdate('redirection vers une source non HTTPS')
        if 'text/html' in response.headers.get('Content-Type', ''):
            raise ManualUpdate('la source renvoie du HTML')
        size = 0
        while chunk := response.read(1024 * 1024):
            size += len(chunk)
            if size > 1024 * 1024 * 1024:
                raise ManualUpdate('source supérieure à 1 Gio')
            for digest in hashes.values():
                digest.update(chunk)
    if not size:
        raise ManualUpdate('source vide')
    return {name: digest.hexdigest() for name, digest in hashes.items()}


def update_recipe(path, text, fields, current, target, fetch):
    if 'debian_source' in fields:
        raise ManualUpdate('source Debian : actualiser le .dsc, les patches et les dépendances ensemble')
    if path.stem.endswith('-git'):
        raise ManualUpdate('recette Git : suivre les commits, pas la version de publication')
    if current in text[:fields['pkgver'][1]] + text[fields['pkgver'][2]:]:
        raise ManualUpdate('version également écrite en dur hors de pkgver')
    sources = [key for key in fields if key == 'source' or key.startswith('source_')]
    if not sources:
        raise ManualUpdate('aucune source déclarée')
    replacements = [(fields['pkgver'][1], fields['pkgver'][2], json.dumps(target))]
    if 'pkgrel' in fields:
        replacements.append((fields['pkgrel'][1], fields['pkgrel'][2], '"1"'))
    for key in sources:
        check_expansion(fields[key][4])
        for token in fields[key][0]:
            url = expand(token, fields, current).split('::')[-1]
            if not url.startswith(('https://', 'http://')) or url.endswith('.git') or '.git#' in url:
                raise ManualUpdate('source Git ou fichier local/patch à revalider')
    changed = False
    for key in sources:
        suffix = key[len('source'):]
        tokens = fields[key][0]
        sums = [(algo, f'{algo}sums{suffix}') for algo in HASHES if f'{algo}sums{suffix}' in fields]
        if not sums or any(len(fields[name][0]) != len(tokens) for _, name in sums):
            raise ManualUpdate(f'sommes de contrôle absentes ou incohérentes : {key}')
        new_sums = {name: list(fields[name][0]) for _, name in sums}
        for index, token in enumerate(tokens):
            old = expand(token, fields, current).split('::')[-1]
            new = expand(token, fields, target).split('::')[-1]
            if not old.startswith(('https://', 'http://')) or old.endswith('.git') or '.git#' in old:
                raise ManualUpdate('source Git ou fichier local/patch à revalider')
            if old == new:
                continue
            digests = fetch(new)
            for algo, name in sums:
                new_sums[name][index] = digests[algo]
            changed = True
        for name, values in new_sums.items():
            replacements.append((fields[name][1], fields[name][2], '(' + '\n  '.join(json.dumps(v) for v in values) + ')'))
    if not changed:
        raise ManualUpdate('les URL des sources ne dépendent pas de pkgver')
    for start, end, value in sorted(replacements, reverse=True):
        text = text[:start] + value + text[end:]
    syntax = subprocess.run(['bash', '-n'], input=text, text=True, capture_output=True)
    if syntax.returncode:
        raise ManualUpdate('syntaxe Bash invalide après modification')
    return text


def cell(value):
    return str(value).replace('|', '\\|').replace('\n', ' ')


def table(rows):
    return ('| Recette | Version locale | Repology | Résultat |\n'
            '| --- | --- | --- | --- |\n' + ''.join(
                '| ' + ' | '.join(cell(v) for v in row) + ' |\n' for row in rows))


def scan(root, api, apply=False, fetch=download_hashes):
    rows, manual, changes = [], [], []
    downloads = {}
    def cached_fetch(url):
        if url not in downloads:
            downloads[url] = fetch(url)
        return downloads[url]
    for path in sorted((root / 'packages').rglob('*.pacscript')):
        relative = path.relative_to(root).as_posix()
        text = path.read_text()
        current, latest = '?', '—'
        try:
            fields = assignments(text)
            current = literal(fields, 'pkgver')
            projects = [v.removeprefix('project: ').strip() for v in fields.get('repology', ([],))[0]
                        if v.startswith('project: ')]
            if len(projects) != 1:
                raise ManualUpdate('identifiant repology project absent ou ambigu')
            data = api.get(projects[0])
            candidates = sorted({p['version'] for p in data if p.get('status') == 'newest' and isinstance(p.get('version'), str)})
            latest = ', '.join(candidates) or '—'
            if not data:
                raise ManualUpdate('projet absent de Repology')
            if len(candidates) != 1:
                raise ManualUpdate('aucune version stable unique dans Repology')
            target = candidates[0]
            if path.stem.endswith('-git'):
                raise ManualUpdate('recette Git : suivi des commits à faire manuellement')
            if target == current:
                continue
            comparison = newer(target, current)
            if comparison is None:
                raise ManualUpdate('versions non numériques : comparaison manuelle')
            if not comparison:
                continue  # Never downgrade a recipe ahead of Repology.
            if not apply:
                result = 'mise à jour disponible (mode vérification)'
                manual.append((relative, current, latest, result))
            else:
                updated = update_recipe(path, text, fields, current, target, cached_fetch)
                changes.append((path, updated))
                result = 'pkgver, pkgrel et sommes de contrôle actualisés ; compilation à valider'
            rows.append((relative, current, latest, result))
        except (ValueError, urllib.error.URLError, TimeoutError) as error:
            # StrictRepology raises APIError for API outages, aborting before any writes.
            row = (relative, current, latest, str(error))
            manual.append(row)
            rows.append(row)
    # Stage all updates only after every Repology query has succeeded.
    for path, text in changes:
        path.write_text(text)
    report = '# Suivi Repology\n\nRecettes nécessitant une intervention manuelle :\n\n' + table(manual) if manual else EMPTY_REPORT
    body = ('Mises à jour regroupées à partir de Repology. Les sources modifiées sont téléchargées '
            'et leurs sommes de contrôle recalculées. Aucune compilation complète effectuée.\n\n'
            + (table(rows) if rows else 'Toutes les recettes vérifiables sont à jour.\n'))
    if not apply:
        body = 'Vérification Repology : aucune recette modifiée et aucune source téléchargée.\n\n' + (table(rows) if rows else 'Toutes les recettes vérifiables sont à jour.\n')
    return report, body, [path for path, _ in changes]


class APIError(RuntimeError):
    pass


class StrictRepology(Repology):
    def get(self, project):
        try:
            return super().get(project)
        except (urllib.error.URLError, TimeoutError, ValueError, OSError) as error:
            raise APIError(f'Échec Repology pour {project}: {error}') from error


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--root', type=Path, default=Path(__file__).resolve().parents[1])
    parser.add_argument('--apply', action='store_true')
    parser.add_argument('--fixtures', type=Path, help='Réponses API locales pour les tests hors ligne')
    parser.add_argument('--body', type=Path, help='Destination du corps de PR')
    args = parser.parse_args()
    root = args.root.resolve()
    report, body, changed = scan(root, StrictRepology(args.fixtures), args.apply)
    if args.apply:
        (root / '.github').mkdir(exist_ok=True)
        (root / '.github/repology-report.md').write_text(report)
        # Only top-level recipes belong in the repository index.
        for path in changed:
            if path.parent.parent == root / 'packages':
                subprocess.run(['bash', 'scripts/srcinfo.sh', 'write', str(path)], cwd=root, check=True)
                srcinfo = path.with_name('.SRCINFO')
                version = literal(assignments(path.read_text()), 'pkgver')
                if not srcinfo.is_file() or f'\tpkgver = {version}\n' not in srcinfo.read_text():
                    raise RuntimeError(f'.SRCINFO absent ou périmé pour {path}')
        if changed:
            subprocess.run(['bash', 'scripts/srcinfo.sh', 'build', 'all'], cwd=root, check=True)
    if args.body:
        args.body.write_text(body)
    print(body)


if __name__ == '__main__':
    main()
