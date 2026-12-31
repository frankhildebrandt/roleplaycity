#include "ink_canvas.hpp"
#include "ink_art.hpp"
#include "ink_gutter.hpp"
#include "ink_patch.hpp"
#include "ink_wrap.hpp"

namespace rpc {
namespace {
using namespace tattoos;

// Half-open triangle spans and exclusive gutter texels cover each address once per layer.
// Scale all premultiplied channels together before compositing with earlier layers.
struct Brush {
    InkCanvas& canvas;
    const Map& map;
    const Layer& layer;
    const Artwork& art;
    float top = 0, bottom = 1;
    const Gutter& gutter = Gutter::get(layer.body);

    Color pigment(Vector2 point, int lod) const {
        if (point.y < top || point.y >= bottom) return {};
        const auto ink = art.sample(layer.dye, point, lod);
        if (!ink.a || layer.strength == 100) return ink;
        auto scale = [&](int value) { return uint8_t((value * layer.strength + 50) / 100); };
        return {scale(ink.r), scale(ink.g), scale(ink.b), scale(ink.a)};
    }

    void draw(int id, const std::array<Vector2, 3>& design) const {
        const SkinTriangle triangle(map, id);
        const auto& [a, b, c] = triangle;
        canvas.include(id < map.starts[1] ? 1 : id < map.starts[4] ? 2 : id < map.starts[6] ? 4 : 6);
        const auto u = b.skin - a.skin, v = c.skin - a.skin;
        const float det = u.x * v.y - u.y * v.x;
        if (std::abs(det) < 1e-8f) return;
        const auto origin = design[a.corner];
        const auto du = design[b.corner] - origin, dv = design[c.corner] - origin;
        const auto dx = (du * v.y - dv * u.y) / det, dy = (dv * u.x - du * v.x) / det;
        const int lod = art.lod(dx, dy);
        auto paint = [&](int x, int y, Vector2 coord) {
            const auto ink = pigment(coord, lod);
            if (ink.a) canvas.blend(x, y, ink);
        };
        auto at = [&](int x, int y) { return origin + dx * (x - a.skin.x) + dy * (y - a.skin.y); };
        triangle.scan([&](int y, int left, int right) {
            auto sample = at(left, y);
            for (int x = left; x < right; ++x, sample += dx)
                paint(x, y, sample);
        });
        for (int pixel : gutter.pixels(id)) {
            const int x = pixel % canvas.side, y = pixel / canvas.side;
            paint(x, y, at(x, y));
        }
    }
};

// A full turn always spans an integer number of complete designs. The angle moves the
// centre around the body without tilting one end away from the other.
bool band(InkCanvas& canvas, const Map& map, const Layer& layer) {
    for (const auto& chart : bandCharts(layer.body)) {
        const auto* anchor = chart.find(layer.face);
        if (!anchor) continue;
        const auto [a, b, c] = anchor->uv;
        const auto center = a * (1 - layer.u - layer.v) + b * layer.u + c * layer.v;
        if (center.y < chart.top || center.y > chart.bottom) continue;
        const float width = layer.size * (float(bandWidth) / cell);
        const float repeats = std::max(1.0f, std::round(chart.circumference(center.y) / width));
        const float origin = center.x + layer.angle / (2 * PI);
        auto height = [&](float y) { return (y - center.y) / layer.size + 0.5f; };
        const Brush brush{canvas,
                          map,
                          layer,
                          Artwork::get(layer.motif, true),
                          std::max(0.0f, height(chart.top)),
                          std::min(1.0f, height(chart.bottom))};
        for (const auto& face : chart.faces) {
            auto uv = face.uv;
            for (auto& p : uv)
                p = {(p.x - origin) * repeats + 0.5f, height(p.y)};
            if (std::min({uv[0].y, uv[1].y, uv[2].y}) > brush.bottom ||
                std::max({uv[0].y, uv[1].y, uv[2].y}) < brush.top)
                continue;
            brush.draw(face.id, uv);
        }
        return true;
    }
    return false;
}

// Unfold the skin in the local orientation stored with the design.
void paint(InkCanvas& canvas, const Layer& layer) {
    const auto& map = surface(layer.body);
    if (layer.wrap && band(canvas, map, layer)) return;
    const Brush brush{canvas, map, layer, Artwork::get(layer.motif, false)};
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
        auto flat = patch.coordinates(map, face);
        const auto [p, q, r] = flat;
        if (std::min({p.x, q.x, r.x}) > half || std::max({p.x, q.x, r.x}) < -half ||
            std::min({p.y, q.y, r.y}) > half || std::max({p.y, q.y, r.y}) < -half)
            continue;
        for (auto& point : flat)
            point = point * (1.0f / layer.size) + Vector2{0.5f, 0.5f};
        brush.draw(id, flat);
    }
}

Color over(Color ink, Color p) {
    const int remain = 255 - ink.a;
    auto mix = [remain](int a, int b) { return uint8_t(a + (b * remain + 127) / 255); };
    return {mix(ink.r, p.r), mix(ink.g, p.g), mix(ink.b, p.b), mix(ink.a, p.a)};
}
} // namespace

bool InkCanvas::append(const std::string& page) {
    if (page.empty() || page.size() % layerBytes || page.size() > 24 * layerBytes) return false;
    std::array<Layer, 24> layers;
    const std::string_view data(page);
    for (size_t i = 0; i < page.size() / layerBytes; ++i)
        if (!layers[i].decode(data.substr(i * layerBytes, layerBytes))) return false;
    for (size_t i = 0; i < page.size() / layerBytes; ++i)
        paint(*this, layers[i]);
    return true;
}

void InkCanvas::blend(int x, int y, Color ink) {
    auto& tile = tiles[(y / edge) * (side / edge) + x / edge];
    if (!tile) tile = std::make_unique<Tile>();
    auto& p = (*tile)[y % edge * edge + x % edge];
    p = over(ink, p);
}

void InkCanvas::stack(const InkCanvas& top) {
    parts |= top.parts;
    for (size_t t = 0; t < tiles.size(); ++t) {
        if (!top.tiles[t]) continue;
        if (!tiles[t]) {
            tiles[t] = std::make_unique<Tile>(*top.tiles[t]);
            continue;
        }
        for (size_t i = 0; i < tiles[t]->size(); ++i) {
            const auto ink = (*top.tiles[t])[i];
            if (ink.a) (*tiles[t])[i] = over(ink, (*tiles[t])[i]);
        }
    }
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
