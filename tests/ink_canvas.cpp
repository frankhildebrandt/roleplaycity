// Offline compositor checks against both shipped studio meshes.
#include "graphics/ink_canvas.hpp"
#include "graphics/ink_gutter.hpp"
#include "graphics/ink_loader.hpp"
#include "graphics/ink_mesh.hpp"
#include <algorithm>
#include <chrono>
#include <cstdio>
#include <cstring>
#include <stdexcept>

namespace {
using rpc::InkCanvas;
using Clock = std::chrono::steady_clock;
constexpr int side = InkCanvas::side;
using Pixels = std::vector<Color>;
constexpr Color white{255, 255, 255, 73};

void check(bool ok, const char* message) {
    if (!ok) throw std::runtime_error(message);
}

Pixels render(const InkCanvas& layers, const InkCanvas* draft = nullptr) {
    Pixels pixels(side * side, white);
    layers.compose({pixels.data(), side, side, 1, PIXELFORMAT_UNCOMPRESSED_R8G8B8A8}, draft);
    return pixels;
}

bool equal(const Pixels& a, const Pixels& b) {
    return std::memcmp(a.data(), b.data(), a.size() * sizeof(Color)) == 0;
}

// The studio back design crosses the shoulder cut and the vertical UV seam.
void shoulder() {
    InkCanvas canvas;
    check(canvas.append("aX8I002AQELLLL"), "missing shoulder design");
    const auto pixels = render(canvas);
    const auto& gutter = rpc::tattoos::Gutter::get(2);
    int covered = 0;
    for (int id = 0; id < rpc::tattoos::triangleCount(2); ++id) {
        for (int pixel : gutter.pixels(id)) {
            if (pixels[pixel].r < 100) ++covered;
        }
    }
    std::printf("Back design covers %d guard pixels\n", covered);
    check(covered > 100, "unpainted seams under linear filtering");
}

void placement(const std::string& iris) {
    InkCanvas base, draft;
    check(base.append(iris) && base.touches(2), "missing contour");
    const auto full = render(base);
    size_t teal = 0, pigment = 0;
    for (auto c : full) {
        check(c.a == white.a, "alpha changed");
        if (c.r < 230) ++pigment;
        if (c.g > c.r + 50 && c.b > c.r + 50) ++teal;
    }
    check(teal > 20 && pigment > 500, "missing polychrome iris");
    auto mono = iris;
    mono[1] = 'A';
    check(draft.append(mono), "invalid monochrome");
    for (auto c : render(draft))
        check(c.r == c.g && c.g == c.b, "monochrome hue");
    auto preview = render(base, &draft);
    check(!equal(preview, full), "overlap ignored");
    check(!base.append(mono + "!" + mono.substr(1)) && !base.append(std::string(350, '0')), "invalid batch");
    check(equal(render(base), full), "partial page modified skin");
    check(base.append(mono) && equal(render(base), preview), "draft differs from append");
    InkCanvas stacked;
    check(stacked.append(iris + mono) && equal(render(stacked), preview), "batch composition differs");
    // The studio paints each pending stencil once and only restacks them in a new order.
    InkCanvas first, second, layered, swapped, reversed;
    check(first.append(iris) && second.append(mono), "missing stencils");
    layered.stack(first);
    layered.stack(second);
    check(equal(render(layered), preview) && layered.touches(2), "stacked stencils differ from append");
    swapped.stack(second);
    swapped.stack(first);
    check(reversed.append(mono + iris) && equal(render(swapped), render(reversed)), "wrong stencil order");
    check(!equal(render(swapped), preview), "stencil order ignored");
    check(equal(render(first), full), "stacking changed a stencil");
}

// The last old face must keep its address. New addresses belong only to the hidden seam patch.
void boundary(int body) {
    const auto& map = rpc::tattoos::surface(body);
    const int first = body == 1 ? 51366 : 51854;
    const int total = body == 1 ? 52882 : 53416;
    check(map.starts[6] == first && map.starts[7] == total, "old journal moved");
    auto code = [&](int face) {
        const std::string alphabet = "0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz-_";
        std::string result = "u91f001AL71-mU";
        result[6] = alphabet[body];
        for (int i = 9; i >= 7; --i, face >>= 6) result[i] = alphabet[face & 63];
        return result;
    };
    InkCanvas seam;
    check(!seam.append(code(total)), "off-by-one journal address");
    check(seam.append(code(first)) && seam.touches(2) && seam.touches(4), "missing waistband projection");
    check(seam.append(code(total - 1)) && seam.append(code(first - 1)), "boundary face rejected");
    for (int id = first; id < total; id += 11) {
        const auto [a, b, c] = map.faces[id].corners;
        const auto p = map.points[a].uv, q = map.points[b].uv, r = map.points[c].uv;
        auto [face, u, v] = map.anchor(rpc::tattoos::surfaces, {(p.x+q.x+r.x)/3, (p.y+q.y+r.y)/3});
        check(face == id && std::abs(u - 1365) <= 1 && std::abs(v - 1365) <= 1, "wrong waist chart");
    }
}

// A later occupant must never inherit pixels or pending work from a former occupant.
void background(const std::string& page, const Pixels& expected) {
    rpc::InkLoader loader;
    for (int i = 0; i < 80; ++i) loader.append(19, page);
    loader.cancel(19);
    check(!loader.take(19), "cancelled painter delivered a result");
    for (int i = 0; i < 8; ++i) loader.append(19, page);
    loader.append(2, "m91-0l1AS2eG38");
    const auto deadline = Clock::now() + std::chrono::seconds(10);
    auto take = [&](int id) {
        while (Clock::now() < deadline) {
            if (auto result = loader.take(id)) return result;
            std::this_thread::sleep_for(std::chrono::milliseconds(1));
        }
        throw std::runtime_error("background painter timed out");
    };
    check(equal(render(*take(19)), expected), "paint worker changed pixels");
    check(take(2)->touches(2) && !loader.take(2), "result mixed across slots");
}

// Replay the same 128 saved layers for each of eight edits, then reuse the painted prefix.
void benchmark() {
    std::string page;
    for (int i = 0; i < 16; ++i) {
        std::string code = "m91f002A7hJL5z";
        code[5] = "0123456789ABCDEF"[i];
        page += code;
    }
    auto load = [&](InkCanvas& canvas) {
        for (int i = 0; i < 8; ++i)
            check(canvas.append(page), "load page");
    };
    InkCanvas fixed;
    load(fixed);
    background(page, render(fixed));
    auto trial = [&](bool cache) {
        const auto start = Clock::now();
        Pixels result;
        for (int i = 0; i < 8; ++i) {
            InkCanvas replay, draft;
            if (!cache) load(replay);
            check(draft.append(page.substr(i * 14, 14)), "draft");
            result = render(cache ? fixed : replay, &draft);
        }
        const double ms = std::chrono::duration<double, std::milli>(Clock::now() - start).count();
        std::printf("128 layers, 8 edits, %s: %.2f ms\n", cache ? "cached" : "replayed", ms);
        return result;
    };
    auto baseline = trial(false);
    check(equal(baseline, trial(true)), "replay differs from cache");
}
} // namespace

int main() {
    SetTraceLogLevel(LOG_WARNING);
    placement("m91-0l1AS2eG38");
    placement("m91-0l2AeAAbKH");
    shoulder();
    boundary(1);
    boundary(2);
    benchmark();
    std::puts("PASS overlap, colour, monochrome, alpha, atomicity, both contours, draft and cache");
}
