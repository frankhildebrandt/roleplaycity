#pragma once

#include <array>
#include <vector>

#ifndef RPC_GPU
#include <raylib.h>
#endif

namespace rpc {
inline constexpr int noiseSide = 512;
using NoisePixel = std::array<unsigned char, 4>;
std::vector<NoisePixel> noisePixels();

#ifndef RPC_GPU
// A tiling texture with four kinds of noise for clouds, waves and the broad stains of the ground.
class Noise {
  public:
    Noise();
    Noise(const Noise&) = delete;
    Noise& operator=(const Noise&) = delete;
    ~Noise() { UnloadTexture(map); }
    unsigned int id() const { return map.id; }

  private:
    Texture2D map;
};
#endif
} // namespace rpc
