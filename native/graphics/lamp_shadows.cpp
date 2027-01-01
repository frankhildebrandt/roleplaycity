#include "lamp_shadows.hpp"

#include <algorithm>

namespace {
// Keep in step with shaders/lamp_shadow.glsl. A row and a column of the atlas hold twelve lamps each.
// The near plane skips the lamp's own shade, which would darken the ceiling above it.
constexpr int side = 12, layers = rpc::LampShadows::faces + 2;
constexpr float farClip = 32;
constexpr double maxAge = 8;
constexpr float fade = 1.0f / 24;

bool same(Vector3 a, Vector3 b) {
    return Vector3DistanceSqr(a, b) < 0.0001f;
}
} // namespace

namespace rpc {
#ifdef RPC_GPU
LampShadows::LampShadows() : atlas(side * coarse, layers), places(side * side) {}
LampShadows::~LampShadows() = default;
#else
LampShadows::LampShadows() : places(side * side) {
    glGenTextures(1, &texture);
    glActiveTexture(GL_TEXTURE0 + lampShadowUnit);
    glBindTexture(GL_TEXTURE_2D_ARRAY, texture);
    glTexImage3D(GL_TEXTURE_2D_ARRAY, 0, GL_DEPTH_COMPONENT16, side * size, side * size, faces, 0,
                 GL_DEPTH_COMPONENT, GL_UNSIGNED_SHORT, nullptr);
    const auto parameter = [](GLenum name, GLint value) { glTexParameteri(GL_TEXTURE_2D_ARRAY, name, value); };
    parameter(GL_TEXTURE_MAX_LEVEL, 0);
    parameter(GL_TEXTURE_MIN_FILTER, GL_LINEAR);
    parameter(GL_TEXTURE_MAG_FILTER, GL_LINEAR);
    parameter(GL_TEXTURE_WRAP_S, GL_CLAMP_TO_EDGE);
    parameter(GL_TEXTURE_WRAP_T, GL_CLAMP_TO_EDGE);
    parameter(GL_TEXTURE_COMPARE_MODE, GL_COMPARE_REF_TO_TEXTURE);
    parameter(GL_TEXTURE_COMPARE_FUNC, GL_LEQUAL);
    glActiveTexture(GL_TEXTURE0);
    glGenFramebuffers(faces, targets.data());
    for (int i = 0; i < faces; ++i) {
        rlEnableFramebuffer(targets[i]);
        glFramebufferTextureLayer(GL_FRAMEBUFFER, GL_DEPTH_ATTACHMENT, texture, 0, i);
        glDrawBuffer(GL_NONE);
        glReadBuffer(GL_NONE);
        if (glCheckFramebufferStatus(GL_FRAMEBUFFER) != GL_FRAMEBUFFER_COMPLETE)
            throw std::runtime_error("Lamp shadow framebuffer not available");
    }
    rlDisableFramebuffer();
}

LampShadows::~LampShadows() {
    glDeleteFramebuffers(faces, targets.data());
    glDeleteTextures(1, &texture);
}
#endif

void LampShadows::enable(bool value, int texels) {
#ifndef RPC_GPU
    texels = size;
#endif
    if (value == enabled && texels == size) return;
#ifdef RPC_GPU
    if (texels != size) atlas = gpu::LampAtlas(side * texels, layers);
#endif
    size = texels;
    enabled = value;
    ++switched;
    places.assign(places.size(), {});
}

void LampShadows::assign(const std::vector<Vector3>& nearest) {
    if (!enabled) return;
    const size_t count = std::min(nearest.size(), places.size());
    std::vector<Vector3> fresh;
    std::vector<bool> kept(places.size());
    for (size_t i = 0; i < count; ++i) {
        if (const auto known = find(nearest[i])) kept[*known] = true;
        else fresh.push_back(nearest[i]);
    }
    auto next = fresh.begin();
    for (size_t i = 0; i < places.size(); ++i) {
        if (kept[i]) continue;
        places[i] = {};
        if (next != fresh.end()) places[i] = {*next++, 0, -1, true};
    }
}

std::optional<int> LampShadows::find(Vector3 lamp) const {
    const auto it = std::find_if(places.begin(), places.end(),
                                 [&](const Place& place) { return place.taken && same(place.lamp, lamp); });
    if (it == places.end()) return std::nullopt;
    return static_cast<int>(it - places.begin());
}

void LampShadows::advance() {
    for (auto& place : places)
        if (place.drawn >= 0) place.strength = std::min(1.0f, place.strength + fade);
}

int LampShadows::waiting() const {
    return static_cast<int>(
        std::ranges::count_if(places, [](const Place& place) { return place.taken && place.drawn < 0; }));
}

std::optional<int> LampShadows::stale(double now) const {
    std::optional<int> oldest;
    for (size_t i = 0; i < places.size(); ++i) {
        const auto& place = places[i];
        if (!place.taken) continue;
        if (place.drawn < 0) return static_cast<int>(i);
        if (now - place.drawn > maxAge && (!oldest || place.drawn < places[*oldest].drawn))
            oldest = static_cast<int>(i);
    }
    return oldest;
}

#ifdef RPC_GPU
SDL_GPURenderPass* LampShadows::beginSpot(int place) const {
    const int part = side * size / Spots::side;
    return atlas.begin(Spots::layer, {place % Spots::side * part, place / Spots::side * part, part, part});
}

void LampShadows::aimMover(SDL_GPURenderPass* pass, int row, int face) const {
    const int part = side * size / faces;
    atlas.aim(pass, {face * part, row * part, part, part});
}

SDL_GPURenderPass* LampShadows::begin(int place, int face) const {
    return atlas.begin(face, {place % side * size, place / side * size, size, size});
}
#else
void LampShadows::begin(int place, int face) const {
    const int x = place % side * size, y = place / side * size;
    rlDrawRenderBatchActive();
    rlEnableDepthTest();
    rlEnableFramebuffer(targets[face]);
    rlViewport(x, y, size, size);
    rlEnableScissorTest();
    rlScissor(x, y, size, size);
    glClear(GL_DEPTH_BUFFER_BIT);
}
#endif

void LampShadows::finish(int place, double now) {
    places[place].drawn = now;
#ifndef RPC_GPU
    rlDisableScissorTest();
    rlDisableDepthTest();
    EndTextureMode();
#endif
}

// Look along one axis. The order of the other two keeps the winding, so back faces stay hidden.
Matrix LampShadows::clip(int face) {
    const int axis = face / 2;
    const float sign = face % 2 ? -1.0f : 1.0f;
    const float slope = (farClip + nearClip) / (farClip - nearClip);
    float rows[4][4]{};
    rows[0][(axis + 1) % 3] = -sign;
    rows[1][(axis + 2) % 3] = 1;
    rows[2][axis] = sign * slope;
    rows[2][3] = -2 * farClip * nearClip / (farClip - nearClip);
    rows[3][axis] = sign;
    return {rows[0][0], rows[0][1], rows[0][2], rows[0][3], rows[1][0], rows[1][1], rows[1][2], rows[1][3],
            rows[2][0], rows[2][1], rows[2][2], rows[2][3], rows[3][0], rows[3][1], rows[3][2], rows[3][3]};
}
} // namespace rpc
