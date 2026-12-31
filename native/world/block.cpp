#include "block.hpp"
#include "digest.hpp"
#include "files.hpp"

#include <zstd.h>

#include <algorithm>
#include <array>
#include <memory>
#include <stdexcept>

namespace rpc::world {
namespace {
constexpr uint32_t magic = 0x31435052, version = 1; // "RPC1"
constexpr std::size_t most = 8;
constexpr std::size_t largest = 64 * 1024 * 1024;
constexpr int level = 3;

struct FreePacker {
    void operator()(ZSTD_CCtx* context) const { ZSTD_freeCCtx(context); }
    void operator()(ZSTD_DCtx* context) const { ZSTD_freeDCtx(context); }
};

Bytes pack(std::span<const std::byte> data) {
    static thread_local const std::unique_ptr<ZSTD_CCtx, FreePacker> context(ZSTD_createCCtx());
    Bytes result(ZSTD_compressBound(data.size()));
    const auto size = ZSTD_compressCCtx(context.get(), result.data(), result.size(), data.data(), data.size(), level);
    if (ZSTD_isError(size)) throw std::runtime_error(ZSTD_getErrorName(size));
    result.resize(size);
    return result;
}

bool unpack(std::span<const std::byte> data, Bytes& result) {
    static thread_local const std::unique_ptr<ZSTD_DCtx, FreePacker> context(ZSTD_createDCtx());
    return ZSTD_decompressDCtx(context.get(), result.data(), result.size(), data.data(), data.size()) == result.size();
}
} // namespace

struct Block::Head {
    uint32_t magic, version;
    uint64_t label;
    std::array<Slot, most> slots;
    uint64_t digest;

    uint64_t sum() const { return world::digest(std::as_bytes(std::span(this, 1)).first(offsetof(Head, digest))); }
};

bool Block::write(const std::filesystem::path& path, uint64_t label, std::span<const Bytes> parts) {
    if (parts.size() > most) throw std::invalid_argument("Too many parts in a world block");
    Head head{magic, version, label, {}, 0};
    Writer body;
    for (std::size_t i = 0; i < parts.size(); ++i) {
        if (parts[i].empty()) continue;
        auto& slot = head.slots[i];
        slot.digest = digest(parts[i]);
        // Two parts can turn out alike, for example far patches without any trees.
        const auto twin = std::find_if(head.slots.begin(), head.slots.begin() + i,
                                       [&](const Slot& other) { return other.digest == slot.digest; });
        if (twin != head.slots.begin() + i) {
            slot = *twin;
            continue;
        }
        const auto packed = pack(parts[i]);
        slot.offset = static_cast<uint32_t>(sizeof(Head) + body.data.size());
        slot.packed = static_cast<uint32_t>(packed.size());
        slot.size = static_cast<uint32_t>(parts[i].size());
        body.raw(packed.data(), packed.size());
    }
    head.digest = head.sum();
    Writer file;
    file.put(head);
    file.raw(body.data.data(), body.data.size());
    return replaceFile(path, file.data);
}

bool Block::readHead(std::FILE* file, Head& head) {
    return std::fread(&head, sizeof(head), 1, file) == 1 && head.magic == magic && head.version == version &&
           head.digest == head.sum();
}

std::optional<uint64_t> Block::label(const std::filesystem::path& path) {
    const auto file = open(path, "rb");
    Head head;
    if (!file || !readHead(file.get(), head)) return std::nullopt;
    return head.label;
}

Block::Result Block::read(const std::filesystem::path& path, uint64_t label, std::size_t part, Bytes& out) {
    const auto file = open(path, "rb");
    if (!file) return Result::absent;
    Head head;
    if (!readHead(file.get(), head)) return Result::damaged;
    if (head.label != label) return Result::absent;
    const auto& slot = head.slots.at(part);
    out.clear();
    if (!slot.digest) return Result::found;
    if (slot.size > largest || slot.packed > largest) return Result::damaged;
    Bytes packed(slot.packed);
    out.resize(slot.size);
    const bool complete = std::fseek(file.get(), static_cast<long>(slot.offset), SEEK_SET) == 0 &&
                          std::fread(packed.data(), 1, packed.size(), file.get()) == packed.size() &&
                          unpack(packed, out) && digest(out) == slot.digest;
    return complete ? Result::found : Result::damaged;
}
} // namespace rpc::world
