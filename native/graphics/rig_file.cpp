#include "glb.hpp"

#include <utility>
#ifdef _WIN32
#include <windows.h>
#else
#include <fcntl.h>
#include <sys/mman.h>
#include <sys/stat.h>
#include <unistd.h>
#endif

namespace rpc {
namespace {
// A rig can hold dozens of outfits. Keep the binary buffer file-backed so unused pages stay reclaimable.
void* mapRig(const char* path, cgltf_size& size) {
#ifdef _WIN32
    HANDLE file = CreateFileA(path, GENERIC_READ, FILE_SHARE_READ | FILE_SHARE_DELETE, nullptr, OPEN_EXISTING,
                              FILE_ATTRIBUTE_NORMAL, nullptr);
    if (file == INVALID_HANDLE_VALUE) return nullptr;
    LARGE_INTEGER length{};
    HANDLE mapping = nullptr;
    if (GetFileSizeEx(file, &length) && length.QuadPart > 0 && std::in_range<cgltf_size>(length.QuadPart)) {
        size = static_cast<cgltf_size>(length.QuadPart);
        mapping = CreateFileMappingW(file, nullptr, PAGE_READONLY, 0, 0, nullptr);
    }
    CloseHandle(file);
    if (!mapping) return nullptr;
    void* bytes = MapViewOfFile(mapping, FILE_MAP_READ, 0, 0, 0);
    CloseHandle(mapping);
    return bytes;
#else
    const int file = open(path, O_RDONLY | O_CLOEXEC);
    if (file < 0) return nullptr;
    struct stat status{};
    void* bytes = MAP_FAILED;
    if (fstat(file, &status) == 0 && S_ISREG(status.st_mode) && status.st_size > 0 &&
        std::in_range<cgltf_size>(status.st_size)) {
        size = static_cast<cgltf_size>(status.st_size);
        bytes = mmap(nullptr, size, PROT_READ, MAP_PRIVATE, file, 0);
    }
    close(file);
    return bytes == MAP_FAILED ? nullptr : bytes;
#endif
}

void release(const cgltf_memory_options*, const cgltf_file_options*, void* bytes, cgltf_size size) {
    if (!bytes) return;
#ifdef _WIN32
    (void)size;
    UnmapViewOfFile(bytes);
#else
    munmap(bytes, size);
#endif
}
} // namespace

Glb loadRig(const std::string& path) {
    cgltf_file_options file{};
    file.read = [](const cgltf_memory_options*, const cgltf_file_options*, const char* name, cgltf_size* size,
                   void** data) {
        *data = mapRig(name, *size);
        return *data ? cgltf_result_success : cgltf_result_io_error;
    };
    file.release = release;
    return loadGlb(path, file);
}
} // namespace rpc
