# Brave Browser APT repository

This recipe configures Brave's signed stable archive on Debian 12 and 13
(amd64 and arm64).

```sh
debstall -I brave-repo
debstall --repo-packages brave-repo brave-browser
```

If the same Brave stable source is already configured manually, disable that
entry before installing the recipe. APT expects a single signature
configuration for a given archive and suite.

[Official Brave installation instructions](https://brave.com/linux/)
