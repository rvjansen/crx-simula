#include <errno.h>
// Emscripten's standalone runtime retains these non-WASI filesystem calls.
int __syscall_faccessat(int a,int b,int c,int d){return -ENOSYS;}
int __syscall_fchmod(int a,int b){return -ENOSYS;}
int __syscall_chmod(int a,int b){return -ENOSYS;}
int __syscall_getcwd(int a,int b){return -ENOSYS;}
int __syscall_readlinkat(int a,int b,int c,int d){return -ENOSYS;}
int __syscall_unlinkat(int a,int b,int c){return -ENOSYS;}
int __syscall_rmdir(int a){return -ENOSYS;}
