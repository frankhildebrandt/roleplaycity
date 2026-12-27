#pragma once

#include <raylib.h>

namespace rpc {
// Release decoded pixels even if painting or uploading the texture fails.
struct MeshImage {
    explicit MeshImage(Image image) : image(image) {}
    MeshImage(const MeshImage&) = delete;
    MeshImage& operator=(const MeshImage&) = delete;
    ~MeshImage() { UnloadImage(image); }
    Image image;
};
} // namespace rpc
