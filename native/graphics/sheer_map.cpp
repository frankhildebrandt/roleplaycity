#include "sheer_map.hpp"

#include <algorithm>
#include <cmath>
#include <stdexcept>

namespace rpc {
namespace {
// Metres covered by each view. shaders/sheer.glsl repeats these values.
constexpr float span = 0.89f, bottom = 0.58f, nearest = -0.10f, reach = 0.35f;
constexpr float texels = SheerMap::side / span;

unsigned char byte(float value) { return static_cast<unsigned char>(std::lround(255 * std::clamp(value, 0.0f, 1.0f))); }
float edge(Vector3 a, Vector3 b, float x, float y) { return (b.x - a.x) * (y - a.y) - (b.y - a.y) * (x - a.x); }
} // namespace

SheerMap::SheerMap() {
    for (auto& view : views)
        view.resize(side * side);
}

void SheerMap::add(const Silhouette& layer, unsigned int color, bool cloth, bool front) {
    const Vector3 dye{(color >> 16 & 255) / 255.0f, (color >> 8 & 255) / 255.0f, (color & 255) / 255.0f};
    for (std::size_t i = 0; i + 2 < layer.indices.size(); i += 3) {
        for (int view = 0; view < (front ? 1 : 2); ++view) {
            Vector3 corners[3];
            float relief[3];
            for (int k = 0; k < 3; ++k) {
                const int v = layer.indices[i + k];
                const float* p = &layer.positions[3 * v];
                corners[k] = {(p[0] + span / 2) * texels, (p[1] - bottom) * texels, view ? p[2] : -p[2]};
                relief[k] = !cloth || layer.relief.empty() ? 0 : layer.relief[v];
            }
            draw(corners, relief, dye, cloth, view);
        }
    }
}

// The outermost surface of each view wins, like in a depth buffer. Cloth beats skin that lies as high.
void SheerMap::draw(const Vector3 (&p)[3], const float (&relief)[3], Vector3 color, bool cloth, int view) {
    const float area = edge(p[0], p[1], p[2].x, p[2].y);
    if (std::abs(area) < 1e-6f) return;
    const auto [left, right] = std::minmax({p[0].x, p[1].x, p[2].x});
    const auto [low, high] = std::minmax({p[0].y, p[1].y, p[2].y});
    for (int y = std::max(0, int(low)); y <= std::min(side - 1, int(high)); ++y) {
        for (int x = std::max(0, int(left)); x <= std::min(side - 1, int(right)); ++x) {
            const float u = edge(p[1], p[2], x + 0.5f, y + 0.5f) / area, v = edge(p[2], p[0], x + 0.5f, y + 0.5f) / area;
            const float w = 1 - u - v;
            if (std::min({u, v, w}) < -1e-4f) continue;
            const float depth = (u * p[0].z + v * p[1].z + w * p[2].z - nearest) / reach;
            auto& texel = views[view][y * side + x];
            const float rank = depth + (cloth ? 0.05f : 0.0f);
            if (rank <= texel.rank) continue;
            texel = {depth, cloth ? 1.0f : 0.0f, u * relief[0] + v * relief[1] + w * relief[2], color, rank};
        }
    }
}

// A loose garment is wider than the body. Continue the nearest texel beyond the outline.
void SheerMap::spread(int view) {
    auto& now = views[view];
    for (int step : {16, 8, 4, 2, 1}) {
        const auto last = now;
        for (int y = 0; y < side; ++y) {
            for (int x = 0; x < side; ++x) {
                if (last[y * side + x].depth >= 0) continue;
                for (int n = 1; n <= step && now[y * side + x].depth < 0; ++n)
                    for (const auto [dx, dy] : {std::pair{n, 0}, {-n, 0}, {0, n}, {0, -n}}) {
                        const int a = x + dx, b = y + dy;
                        if (a < 0 || b < 0 || a >= side || b >= side || last[b * side + a].depth < 0) continue;
                        now[y * side + x] = last[b * side + a];
                        break;
                    }
            }
        }
    }
}

// Cloth bridges an edge below it instead of folding sharply around it.
void SheerMap::soften(int view) {
    auto& now = views[view];
    for (int pass = 0; pass < 2; ++pass) {
        const auto last = now;
        const int stride = pass % 2 ? side : 1;
        for (int i = side; i < side * (side - 1); ++i) {
            if (i % side == 0 || i % side == side - 1) continue;
            const auto &a = last[i - stride], &b = last[i], &c = last[i + stride];
            now[i].coverage = 0.25f * a.coverage + 0.5f * b.coverage + 0.25f * c.coverage;
            now[i].relief = 0.25f * a.relief + 0.5f * b.relief + 0.25f * c.relief;
            now[i].depth = 0.25f * a.depth + 0.5f * b.depth + 0.25f * c.depth;
            now[i].color = {0.25f * a.color.x + 0.5f * b.color.x + 0.25f * c.color.x,
                            0.25f * a.color.y + 0.5f * b.color.y + 0.25f * c.color.y,
                            0.25f * a.color.z + 0.5f * b.color.z + 0.25f * c.color.z};
        }
    }
}

Image SheerMap::image() {
    Image image = GenImageColor(2 * side, 2 * side, BLANK);
    if (!IsImageValid(image)) throw std::runtime_error("Could not allocate sheer map");
    auto* pixels = static_cast<Color*>(image.data);
    for (int view : {0, 1}) {
        spread(view);
        soften(view);
        for (int y = 0; y < side; ++y) {
            for (int x = 0; x < side; ++x) {
                const auto& t = views[view][y * side + x];
                const int at = y * 2 * side + view * side + x;
                pixels[at] = {byte(t.coverage), byte(t.relief), byte(t.depth), byte(t.depth < 0 ? 0 : 1)};
                pixels[at + 2 * side * side] = {byte(t.color.x), byte(t.color.y), byte(t.color.z), 255};
            }
        }
    }
    return image;
}
} // namespace rpc
