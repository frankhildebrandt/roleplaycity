#include "ink_canvas.hpp"
#include "ink_art.hpp"
#include "ink_patch.hpp"

namespace rpc {
namespace {
using namespace tattoos;

struct Layer {
    int motif, dye, body, face;
    float size, angle, u, v;

    bool decode(std::string_view code) {
        constexpr std::string_view alphabet =
            "0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz-_";
        int n[14];
        for (int i = 0; i < 14; ++i) {
            auto digit = alphabet.find(code[i]);
            if (digit == alphabet.npos) return false;
            n[i] = int(digit);
        }
        auto pair = [&](int i) { return n[i] * 64 + n[i + 1]; };
        motif = n[0];
        dye = n[1];
        body = n[6];
        face = n[7] * 4096 + pair(8);
        size = pair(2) * 0.001f;
        angle = pair(4) * DEG2RAD;
        u = pair(10) / 4095.0f;
        v = pair(12) / 4095.0f;
        return dye >= 1 && dye <= 10 && pair(2) >= 12 && pair(2) <= 350 && pair(4) < 360 &&
               (body == 1 || body == 2) && face < triangleCount(body) && pair(10) + pair(12) <= 4095;
    }
};

struct Vertex {
    Vector2 skin, design;
};

// Use half-open scanlines on shared edges, including across UV islands.
void raster(InkCanvas& canvas, const Layer& layer, Vertex a, Vertex b, Vertex c) {
    if (a.skin.y > b.skin.y) std::swap(a, b);
    if (b.skin.y > c.skin.y) std::swap(b, c);
    if (a.skin.y > b.skin.y) std::swap(a, b);
    const auto u = b.skin - a.skin, v = c.skin - a.skin;
    const float det = u.x * v.y - u.y * v.x;
    if (std::abs(det) < 1e-8f) return;
    const auto du = b.design - a.design, dv = c.design - a.design;
    const auto dx = (du * v.y - dv * u.y) / det, dy = (dv * u.x - du * v.x) / det;
    const float footprint = std::max(Vector2LengthSqr(dx), Vector2LengthSqr(dy)) * cell * cell;
    const int lod = std::min(7, int(0.5f * std::log2(std::max(1.0f, footprint))));
    static const Artwork sheet;
    for (int y = std::max(0, int(std::ceil(a.skin.y))); y < c.skin.y && y < canvas.side; ++y) {
        auto edge = [y](Vector2 p, Vector2 q) { return p.x + (q.x - p.x) * ((y - p.y) / (q.y - p.y)); };
        const float p = edge(a.skin, c.skin);
        const float q = y < b.skin.y ? edge(a.skin, b.skin) : edge(b.skin, c.skin);
        const int left = std::max(0, int(std::ceil(std::min(p, q))));
        const int right = std::min(canvas.side, int(std::ceil(std::max(p, q))));
        auto sample = a.design + dx * (left - a.skin.x) + dy * (y - a.skin.y);
        for (int x = left; x < right; ++x, sample += dx) {
            const auto ink = sheet.sample(layer.motif, layer.dye, sample, lod);
            if (ink.a) canvas.blend(x, y, ink);
        }
    }
}

// Unfold the skin in the local orientation stored with the design.
void paint(InkCanvas& canvas, const Layer& layer) {
    const auto& map = surface(layer.body);
    const auto [i, j, k] = map.faces[layer.face].corners;
    const auto &a = map.points[i], &b = map.points[j], &c = map.points[k];
    const auto origin = a.position * (1 - layer.u - layer.v) + b.position * layer.u + c.position * layer.v;
    const auto n =
        Vector3Normalize(a.normal * (1 - layer.u - layer.v) + b.normal * layer.u + c.normal * layer.v);
    const Vector3 up = std::abs(n.y) < 0.96f ? Vector3{0, 1, 0} : Vector3{0, 0, 1};
    const auto right = Vector3Normalize(Vector3CrossProduct(up, n));
    const auto down = Vector3CrossProduct(right, n);
    const auto axis = right * std::cos(layer.angle) + down * std::sin(layer.angle);
    const float half = layer.size * 0.5f;
    thread_local Patch patch;
    for (int id : patch.unfold(map, layer.face, {origin, n, axis}, layer.size)) {
        const auto& face = map.faces[id];
        const auto flat = patch.coordinates(map, face);
        const auto [p, q, r] = flat;
        if (std::min({p.x, q.x, r.x}) > half || std::max({p.x, q.x, r.x}) < -half ||
            std::min({p.y, q.y, r.y}) > half || std::max({p.y, q.y, r.y}) < -half)
            continue;
        auto vertex = [&](int i) {
            const auto uv = map.points[face.corners[i]].uv;
            return Vertex{uv * float(canvas.side) - Vector2{0.5f, 0.5f},
                          flat[i] * (1.0f / layer.size) + Vector2{0.5f, 0.5f}};
        };
        canvas.include(id < map.starts[1] ? 1 : id < map.starts[4] ? 2 : id < map.starts[6] ? 4 : 6);
        raster(canvas, layer, vertex(0), vertex(1), vertex(2));
    }
}

Color over(Color ink, Color p) {
    const int remain = 255 - ink.a;
    auto mix = [remain](int a, int b) { return uint8_t(a + (b * remain + 127) / 255); };
    return {mix(ink.r, p.r), mix(ink.g, p.g), mix(ink.b, p.b), mix(ink.a, p.a)};
}
} // namespace

bool InkCanvas::append(const std::string& page) {
    if (page.empty() || page.size() % 14 || page.size() > 24 * 14) return false;
    std::array<Layer, 24> layers;
    const std::string_view data(page);
    for (size_t i = 0; i < page.size() / 14; ++i)
        if (!layers[i].decode(data.substr(i * 14, 14))) return false;
    for (size_t i = 0; i < page.size() / 14; ++i)
        paint(*this, layers[i]);
    return true;
}

void InkCanvas::blend(int x, int y, Color ink) {
    auto& tile = tiles[(y / edge) * (side / edge) + x / edge];
    if (!tile) tile = std::make_unique<Tile>();
    auto& p = (*tile)[y % edge * edge + x % edge];
    p = over(ink, p);
}

// Transfer only touched tiles to the existing surface. Preserve its alpha and underlying skin tone.
void InkCanvas::compose(Image image, const InkCanvas* draft) const {
    if (image.width != side || image.height != side || !image.data ||
        (image.format != PIXELFORMAT_UNCOMPRESSED_R8G8B8 &&
         image.format != PIXELFORMAT_UNCOMPRESSED_R8G8B8A8))
        throw std::runtime_error("Unexpected tattoo texture size or format");
    const int stride = image.format == PIXELFORMAT_UNCOMPRESSED_R8G8B8 ? 3 : 4;
    for (size_t t = 0; t < tiles.size(); ++t) {
        const Tile* top = draft && draft != this ? draft->tiles[t].get() : nullptr;
        if (!tiles[t] && !top) continue;
        const int first = int(t / (side / edge)) * edge * side + int(t % (side / edge)) * edge;
        for (int y = 0; y < edge; ++y) {
            auto* pixel = static_cast<unsigned char*>(image.data) + (first + y * side) * stride;
            for (int x = 0; x < edge; ++x, pixel += stride) {
                const int index = y * edge + x;
                Color ink = tiles[t] ? (*tiles[t])[index] : Color{};
                if (top) ink = over((*top)[index], ink);
                if (!ink.a) continue;
                const int light = std::clamp(pixel[0] + 2 * pixel[1] + pixel[2], 360, 640);
                auto apply = [&](int i, int colour) {
                    pixel[i] = uint8_t((pixel[i] * (255 - ink.a) + colour * light * 255 / 640 + 127) / 255);
                };
                apply(0, ink.r);
                apply(1, ink.g);
                apply(2, ink.b);
            }
        }
    }
}
} // namespace rpc
