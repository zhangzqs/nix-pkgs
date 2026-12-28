#define _GNU_SOURCE
#include <dlfcn.h>
#include <link.h>
#include <string.h>

int dlclose(void *handle) {
    int (*close_library)(void *) = dlsym(RTLD_NEXT, "dlclose");
    struct link_map *library = NULL;

    if (dlinfo(handle, RTLD_DI_LINKMAP, &library) == 0 && library && library->l_name &&
        strcmp(library->l_name, BAIDUNETDISK_LIBKERNEL) == 0) {
        void *retained = dlopen(library->l_name, RTLD_LAZY | RTLD_NOLOAD | RTLD_NODELETE);
        if (retained) {
            close_library(retained);
        }
    }

    return close_library(handle);
}
