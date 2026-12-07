#include <dlfcn.h>
#include <unistd.h>
int main(void) {
    pid_t (*lookup_getpid)(void) = dlsym(RTLD_DEFAULT, "getpid");
    return !lookup_getpid || lookup_getpid() != getpid();
}
