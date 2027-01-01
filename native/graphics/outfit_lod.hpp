#pragma once
#include "body_lod.hpp"
#include <future>
#include <utility>

namespace rpc {
using BodyLod = std::shared_future<std::vector<unsigned short>>;

// Submit only fitted geometry. The worker never accesses the rig, Lua or the GPU.
BodyLod outfitLod(std::vector<float> positions, std::vector<float> normals,
                  std::vector<unsigned short> indices, std::vector<float> secondary, std::vector<float> drape,
                  std::vector<float> joints, std::vector<float> weights);

// Outfits being simplified and outfits still waiting.
std::pair<int, int> outfitLodLoad();
} // namespace rpc
