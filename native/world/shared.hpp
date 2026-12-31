#pragma once

#include "part.hpp"

#include <cstdint>

// Models that many meshes share. Plants go by a key, all other models by the digest of their content. Each is a part of
// its own and may use further models.
namespace rpc::world::shared {
// While baking, remember a plant. Its geometry must hold nothing else.
void keep(int key, const Journal* journal);
// The same for a model as it is now. Returns its digest.
uint64_t keep(Geometry& source);
uint64_t plant(int key);
const Part& part(uint64_t digest);

// This thread's own copy of a model.
void provide(uint64_t digest, const Part& part);
bool provided(uint64_t digest);
const Geometry& model(uint64_t digest);
} // namespace rpc::world::shared
