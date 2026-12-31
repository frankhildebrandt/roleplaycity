#include "labels.hpp"

#include <system_error>
#include <utility>

namespace rpc::world {
void Labels::look(bool writable) {
    if (std::exchange(first, false)) release.open(shipped);
    if (own || own.open(local, writable) || !writable || !release) return;
    std::error_code error;
    std::filesystem::remove(local, error);
}

uint64_t Labels::of(uint32_t block) {
    const auto known = own.label(block);
    return known ? known : release.label(block);
}

bool Labels::learn(uint32_t block, uint64_t label) {
    if (of(block) == label) return true;
    return (own || own.create(local, release.sources(), release.size())) && own.label(block, label);
}
} // namespace rpc::world
