#include <errno.h>
#include <fcntl.h>
#include <sys/stat.h>
#include <unistd.h>

// Android 6 MediaTek returns F_ID by value in the ARM32 ABI.
typedef struct { int fd, id, read_only; } F_ID;

F_ID NVM_GetFileDesc(int id, int *size, int *count, int read_only) {
    F_ID result = {-1, id, read_only};
    if (id != 1 || !read_only || !size || !count) {
        errno = EACCES;
        return result;
    }
    int fd = open("/nvdata/APCFG/APRDEB/BT_Addr", O_RDONLY | O_NOFOLLOW | O_CLOEXEC);
    if (fd < 0) return result;
    struct stat st;
    if (fstat(fd, &st) || !S_ISREG(st.st_mode) || st.st_size != 66) {
        close(fd);
        errno = EINVAL;
        return result;
    }
    // The controller consumes one 64-byte record, excluding the checksum.
    *size = 64;
    *count = 1;
    result.fd = fd;
    return result;
}

int NVM_CloseFileDesc(F_ID record) {
    return record.fd >= 0 && close(record.fd) == 0;
}
