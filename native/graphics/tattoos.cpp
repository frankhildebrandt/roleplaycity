#include "tattoos.hpp"
#include "color.hpp"
#include "tattoos_data.hpp"

#include <raymath.h>

namespace rpc {
namespace {
using namespace tattoos;
constexpr std::string_view alphabet = "0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz-_";
constexpr std::array<uint32_t, 8> colors{
    0x18202d, 0x101116, 0x186769, 0x174584, 0x92273c, 0x4d505d, 0x614086, 0x884a32,
};

struct Design {
    int region, motif, dye, size, angle, x, y;
};

// Validate the full saved value before touching the skin or loading the atlas.
bool decode(std::string_view code, std::array<Design, regionCount>& designs) {
    std::array<bool, regionCount> used{};
    for (size_t i = 0; i < code.size(); i += 7) {
        auto value = [&](int field) { return static_cast<int>(alphabet.find(code[i + field])); };
        Design design{value(0) - 1, value(1) - 1, value(2) - 1, value(3), value(4), value(5), value(6)};
        const auto [region, motif, dye, size, angle, x, y] = design;
        if (region < 0 || region >= regionCount || used[region] || motif < 0 || motif >= motifCount ||
            dye < 0 || dye >= int(colors.size()) || size < 1 || size > 9 || angle < 0 || angle > 23 ||
            x < 0 || x > 16 || y < 0 || y > 16)
            return false;
        used[region] = true;
        designs[i / 7] = design;
    }
    return true;
}

// Thin pigment retains the original texture. Scale pigment brightness with darker skin.
void blend(uint8_t* pixel, Color dye, float mask) {
    if (mask <= 0) return;
    const float weight = mask * (0.88f / 255);
    const float light = std::min(1.0f, (pixel[0] + 2 * pixel[1] + pixel[2]) / 640.0f);
    auto channel = [&](int i, int ink) {
        return static_cast<uint8_t>(pixel[i] + weight * (light * ink - pixel[i]) + 0.5f);
    };
    pixel[0] = channel(0, dye.r);
    pixel[1] = channel(1, dye.g);
    pixel[2] = channel(2, dye.b);
}

struct Vertex {
    Vector2 skin, ink;
};

// Use the same half-open scanlines on both sides of each edge so a texel receives ink exactly once.
void triangle(Image& image, const Flash& flash, int motif, Color dye, Vertex a, Vertex b, Vertex c) {
    if (std::min({a.ink.x, b.ink.x, c.ink.x}) >= cell || std::max({a.ink.x, b.ink.x, c.ink.x}) < 0 ||
        std::min({a.ink.y, b.ink.y, c.ink.y}) >= cell || std::max({a.ink.y, b.ink.y, c.ink.y}) < 0)
        return;
    if (a.skin.y > b.skin.y) std::swap(a, b);
    if (b.skin.y > c.skin.y) std::swap(b, c);
    if (a.skin.y > b.skin.y) std::swap(a, b);
    const auto u = b.skin - a.skin, v = c.skin - a.skin;
    const float det = u.x * v.y - u.y * v.x;
    if (det == 0) return;
    const auto du = b.ink - a.ink, dv = c.ink - a.ink;
    const auto dx = (du * v.y - dv * u.y) / det;
    const auto dy = (dv * u.x - du * v.x) / det;
    const auto mask = flash.select(motif, std::max(Vector2LengthSqr(dx), Vector2LengthSqr(dy)));
    const int stride = image.format == PIXELFORMAT_UNCOMPRESSED_R8G8B8 ? 3 : 4;
    for (int y = int(std::ceil(a.skin.y)); y < c.skin.y; ++y) {
        auto edge = [y](Vector2 p, Vector2 q) { return p.x + (q.x - p.x) * ((y - p.y) / (q.y - p.y)); };
        const auto p = edge(a.skin, c.skin);
        const auto q = y < b.skin.y ? edge(a.skin, b.skin) : edge(b.skin, c.skin);
        const int left = int(std::ceil(std::min(p, q))), right = int(std::ceil(std::max(p, q)));
        auto pos = a.ink + dx * (left - a.skin.x) + dy * (y - a.skin.y);
        auto* pixel = static_cast<uint8_t*>(image.data) + (size_t(y) * image.width + left) * stride;
        for (int x = left; x < right; ++x, pixel += stride, pos += dx)
            blend(pixel, dye, mask.sample(pos));
    }
}

// Undo the user's translation, clockwise rotation and scale when sampling the artwork.
void paint(Image& image, const Flash& flash, const Region& region, Design design,
           std::vector<Vertex>& vertices) {
    const float angle = design.angle * (PI / 12);
    const float scale = cell / (8192.0f * (1 + (design.size - 5) * 0.125f));
    const float cosine = std::cos(angle) * scale, sine = std::sin(angle) * scale;
    const float shiftX = (design.x - 8) * region.travelX / 8.0f;
    const float shiftY = (design.y - 8) * region.travelY / 8.0f;
    vertices.clear();
    vertices.reserve(region.vertices.size());
    for (const auto& corner : region.vertices) {
        const float x = corner.x - shiftX, y = corner.y - shiftY;
        const Vector2 skin{corner.u * (image.width / 65536.0f) - 0.5f,
                           corner.v * (image.height / 65536.0f) - 0.5f};
        const Vector2 ink{cell / 2 + cosine * x + sine * y, cell / 2 + cosine * y - sine * x};
        vertices.push_back({skin, ink});
    }
    const auto dye = color(colors[design.dye]);
    for (const auto& [a, b, c] : region.triangles)
        triangle(image, flash, design.motif, dye, vertices[a], vertices[b], vertices[c]);
}
} // namespace

void applyTattoos(Image& image, int body, std::string_view code) {
    if (code.empty() || code.size() % 7 || code.size() > 7 * regionCount || body < 1 || body > 2 ||
        !image.data || image.width <= 0 || image.height <= 0 ||
        (image.format != PIXELFORMAT_UNCOMPRESSED_R8G8B8 &&
         image.format != PIXELFORMAT_UNCOMPRESSED_R8G8B8A8))
        return;
    std::array<Design, regionCount> designs;
    if (!decode(code, designs)) return;
    static const auto regions = loadRegions();
    static const Flash flash;
    std::vector<Vertex> vertices;
    for (size_t i = 0; i < code.size() / 7; ++i) {
        const auto design = designs[i];
        paint(image, flash, regions[body - 1][design.region], design, vertices);
    }
}
} // namespace rpc
