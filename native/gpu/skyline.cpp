#include "skyline.hpp"
#include "graphics/lamps.hpp"
#include "graphics/strongest.hpp"

#include <stdexcept>
#include <string>
#include <utility>

namespace rpc::gpu {
namespace {
// The structure in shaders/lamp_block.glsl, behind a grid and spots that nobody reads here.
struct Entry {
    Vector3 position;
    float core;
    Vector3 light;
    float edge;
    float place, shade, halo, distant;
};
static_assert(sizeof(Entry) == 48);
constexpr auto head = Uint32(Lamps::head);

// A changed quarter reaches its new light within about a second.
constexpr float pace = 0.04f;
} // namespace

void Skyline::light(std::vector<DistantLamp> lamps) {
    wanted = quartersOf(lamps);
    waiting = std::move(lamps);
    changed = true;
}

void Skyline::publish() {
    approach(quarters, wanted, pace);
    auto* command = commands();
    if (!changed || !command) return;
    changed = false;
    published = int(waiting.size());
    if (waiting.empty()) return;
    std::vector<std::byte> bytes(head + waiting.size() * sizeof(Entry));
    auto* entry = reinterpret_cast<Entry*>(bytes.data() + head);
    for (const auto& lamp : waiting)
        *entry++ = {lamp.position, 0, lamp.light, 0, 0, 0, 1, 1};
    const auto size = Uint32(bytes.size());
    buffer.emplace(size);
    buffer->stage(bytes);
    auto* pass = SDL_BeginGPUCopyPass(command);
    if (!pass) throw std::runtime_error(std::string("GPU skyline: ") + SDL_GetError());
    buffer->copy(pass, size);
    SDL_EndGPUCopyPass(pass);
    waiting.clear();
}

Skyline::Glow Skyline::glow(Vector3 eye) const {
    Glow selected{};
    if (!shown) return selected;
    const auto weight = [&](const Quarter& quarter) {
        return quarter.lamps / (quarter.radius + Vector3Distance(quarter.center, eye));
    };
    for (size_t i = 0; const auto& [share, quarter] : strongest(quarters, limit, weight)) {
        selected[i] = quarter;
        selected[i++].light = quarter.light * share;
    }
    return selected;
}
} // namespace rpc::gpu
