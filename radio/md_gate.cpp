// Gate each startup stage on the actual K01 volumes, modem and multiplexed ports.
#include <android-base/file.h>
#include <android-base/logging.h>
#include <android-base/properties.h>
#include <sys/stat.h>
#include <unistd.h>
#include <string>

using android::base::SetProperty;

static bool mounted(const char* path, const char* record) {
    struct stat root{}, volume{}, file{};
    return !stat("/", &root) && !stat(path, &volume) && root.st_dev != volume.st_dev &&
           !stat(record, &file) && file.st_dev == volume.st_dev;
}

static bool ports_ready() {
    for (const auto* suffix : {"cmd1", "cmd2", "cmd3", "cmd4", "noti"}) {
        for (const auto* prefix : {"/dev/radio/ptty", "/dev/radio/ptty2"}) {
            struct stat st{};
            if (stat((std::string(prefix) + suffix).c_str(), &st) || !S_ISCHR(st.st_mode))
                return false;
        }
    }
    return true;
}

int main() {
    std::string state;
    if (!mounted("/nvdata", "/nvdata/md/NVRAM/NVD_IMEI/MP0B_001") ||
        !mounted("/protect_f", "/protect_f/md") || !mounted("/protect_s", "/protect_s/md") ||
        !android::base::ReadFileToString("/sys/kernel/ccci/md1_postfix", &state) ||
        state.find("1_lwg_n") != 0) {
        LOG(ERROR) << "K01 modem volumes or firmware variant unavailable";
        return 1;
    }
    if (!SetProperty("vendor.k01.nvready", "Ready")) return 1;
    for (int i = 0; i < 900; ++i) {
        if (android::base::ReadFileToString("/sys/kernel/ccci/boot", &state) &&
            state.find("md1:4/0 ") == 0) {
            if (!SetProperty("vendor.k01.md", "ready")) return 1;
            for (int j = 0; j < 300; ++j) {
                if (ports_ready()) return SetProperty("vendor.k01.md", "ports") ? 0 : 1;
                usleep(100000);
            }
            break;
        }
        usleep(100000);
    }
    LOG(ERROR) << "Timed out waiting for K01 modem or mux";
    return 1;
}
