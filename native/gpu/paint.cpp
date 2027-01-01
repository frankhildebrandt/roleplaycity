#include "paint.hpp"
#include "graphics/color.hpp"

#include <raymath.h>

#include <algorithm>
#include <cmath>

namespace rpc::gpu {
namespace {
Ink point(Vector2 p, Color tint) {
    return {{p.x, p.y, 0}, {}, tint};
}

Vector2 direction(float degrees) {
    return {std::cos(degrees * DEG2RAD), std::sin(degrees * DEG2RAD)};
}
} // namespace

// Compose local translations in the parent's logical pixel space.
void Painter::push(float x, float y, float scale) {
    const auto parent = stack.back();
    stack.push_back({parent.x + x * parent.scale, parent.y + y * parent.scale, parent.scale * scale});
}

void Painter::pop() {
    if (stack.size() > 1) stack.pop_back();
}

void Painter::screen(std::span<Ink> vertices, Atlas atlas) const {
    if (vertices.empty()) return;
    if (stack.size() > 1) {
        const auto t = stack.back();
        for (auto& vertex : vertices) {
            auto& p = vertex.position;
            p.x = t.x + p.x * t.scale;
            p.y = t.y + p.y * t.scale;
        }
    }
    paint(vertices, atlas, false, false);
}

// Lit letters throw light on the wall and the street.
void Painter::shine(std::span<const Ink> vertices, Vector3 center, float scale, float yaw, float glow) const {
    BoundingBox box{vertices.front().position, vertices.front().position};
    for (const auto& vertex : vertices)
        box = {Vector3Min(box.min, vertex.position), Vector3Max(box.max, vertex.position)};
    const auto size = (box.max - box.min) * scale;
    for (const auto& neon : neonLetters(center, size.x, size.y, yaw, vertices.front().color, glow))
        NeonLight::letters().push_back(neon);
}

// Subtract the eye before adding glyph offsets. All letters share a single physical sign plane.
// Glow is the light that lit letters add after dusk, as a multiple of their colour.
void Painter::sign(std::span<Ink> vertices, Atlas atlas, Vector3 center, float scale, float yaw,
                   float glow) const {
    if (vertices.empty()) return;
    if (glow > 0 && signEye) shine(vertices, center, scale, yaw, glow);
    const auto origin = center - (signEye ? *signEye : eye());
    const float dx = scale * std::cos(yaw), dz = -scale * std::sin(yaw);
    for (auto& vertex : vertices) {
        auto& p = vertex.position;
        p = {origin.x + p.x * dx, origin.y - p.y * scale, origin.z + p.x * dz};
    }
    paint(vertices, atlas, true, testDepth, 1 + glow * dusk);
}

void Painter::line3d(float x, float y, float z, float bx, float by, float bz, uint32_t rgb) const {
    const auto camera = eye();
    stroke(Vector3{x, y, z} - camera, Vector3{bx, by, bz} - camera, color(rgb), testDepth);
}

void Painter::quad(Vector2 a, Vector2 b, Vector2 c, Vector2 d, Color tint) {
    const auto first = point(a, tint), third = point(c, tint);
    shape.insert(shape.end(), {first, point(b, tint), third, first, third, point(d, tint)});
}

// A fan covers solid sectors and interpolates the glow from its center to a transparent rim.
void Painter::sector(Vector2 center, Vector2 radii, float from, float to, int segments, Color inner,
                     Color outer) {
    const auto middle = point(center, inner);
    const float step = (to - from) / segments;
    auto previous = point(center + direction(from) * radii, outer);
    for (int i = 1; i <= segments; ++i) {
        const auto next = point(center + direction(from + i * step) * radii, outer);
        shape.insert(shape.end(), {middle, next, previous});
        previous = next;
    }
}

void Painter::rect(float x, float y, float w, float h, float radius, uint32_t rgb) {
    if (w <= 0 || h <= 0) return;
    shape.clear();
    const auto tint = color(rgb);
    const float right = x + w, bottom = y + h;
    if (radius <= 0) {
        quad({x, y}, {x, bottom}, {right, bottom}, {right, y}, tint);
    } else {
        const float r = std::min(radius, std::min(w, h) / 2);
        const float x1 = x + r, x2 = right - r, y1 = y + r, y2 = bottom - r;
        if (x2 > x1) quad({x1, y}, {x1, bottom}, {x2, bottom}, {x2, y}, tint);
        if (y2 > y1) {
            quad({x, y1}, {x, y2}, {x1, y2}, {x1, y1}, tint);
            quad({x2, y1}, {x2, y2}, {right, y2}, {right, y1}, tint);
        }
        sector({x1, y1}, {r, r}, 180, 270, 8, tint, tint);
        sector({x2, y1}, {r, r}, 270, 360, 8, tint, tint);
        sector({x2, y2}, {r, r}, 0, 90, 8, tint, tint);
        sector({x1, y2}, {r, r}, 90, 180, 8, tint, tint);
    }
    screen(shape);
}

void Painter::circle(float x, float y, float radius, uint32_t rgb) {
    if (radius <= 0) radius = 0.1f;
    shape.clear();
    const auto tint = color(rgb);
    sector({x, y}, {radius, radius}, 0, 360, 36, tint, tint);
    screen(shape);
}

void Painter::glow(float x, float y, float rx, float ry, uint32_t rgb) {
    if (rx <= 0 || ry <= 0) return;
    shape.clear();
    const auto inner = color(rgb);
    sector({x, y}, {rx, ry}, 0, 360, 36, inner, {inner.r, inner.g, inner.b, 0});
    screen(shape);
}

void Painter::line(float x, float y, float bx, float by, float width, uint32_t rgb) {
    const Vector2 a{x, y}, b{bx, by};
    const float length = Vector2Distance(a, b);
    if (length <= 0 || width <= 0) return;
    shape.clear();
    const auto offset = Vector2{y - by, bx - x} * (width / (2 * length));
    quad(a - offset, a + offset, b + offset, b - offset, color(rgb));
    screen(shape);
}

void Painter::triangle(float x, float y, float bx, float by, float cx, float cy, uint32_t rgb) {
    const auto tint = color(rgb);
    Vector2 b{bx, by}, c{cx, cy};
    if ((bx - x) * (cy - y) > (by - y) * (cx - x)) std::swap(b, c);
    shape = {point({x, y}, tint), point(b, tint), point(c, tint)};
    screen(shape);
}

void Painter::arc(float x, float y, float radius, float width, float from, float to, uint32_t rgb) {
    if (from == to || width == 0) return;
    if (to < from) std::swap(from, to);
    float inner = radius - width;
    if (radius < inner) std::swap(radius, inner);
    if (radius <= 0) radius = 0.1f;
    const Vector2 center{x, y};
    const auto tint = color(rgb);
    shape.clear();
    if (inner <= 0) {
        sector(center, {radius, radius}, from, to, 32, tint, tint);
    } else {
        const float step = (to - from) / 32;
        auto previous = direction(from);
        for (int i = 1; i <= 32; ++i) {
            const auto next = direction(from + i * step);
            quad(center + previous * radius, center + previous * inner, center + next * inner,
                 center + next * radius, tint);
            previous = next;
        }
    }
    screen(shape);
}
} // namespace rpc::gpu
