#pragma once
#include <algorithm>
#include <array>
#include <cmath>
#include <cstdint>
#include <vector>
#include <string>
#include <stdexcept>

namespace rpc::cloth {
using std::abs;
using std::clamp;
using std::max;
using std::min;
using Index = uint16_t;
using Edge = uint32_t;
inline Edge key(Index a, Index b) {
    return (Edge(min(a, b)) << 16) | max(a, b);
}
struct Vec {
    double x{}, y{}, z{};
    Vec operator+(Vec b) const { return {x + b.x, y + b.y, z + b.z}; }
    Vec operator-(Vec b) const { return {x - b.x, y - b.y, z - b.z}; }
    Vec operator*(double t) const { return {x * t, y * t, z * t}; }
    double dot(Vec b) const { return x * b.x + y * b.y + z * b.z; }
    Vec cross(Vec b) const { return {y * b.z - z * b.y, z * b.x - x * b.z, x * b.y - y * b.x}; }
    double length() const { return std::sqrt(dot(*this)); }
    Vec unit() const { return *this * (1 / max(1e-10, length())); }
};
inline double fade(double a, double b, double x) {
    double t = clamp((x - a) / (b - a), 0., 1.);
    return t * t * (3 - 2 * t);
}
inline double square(double x) {
    return x * x;
}
struct Binding {
    Vec point;
    std::array<Vec, 8> morph{};
    std::array<double, 16> weights{};
    Vec ease;
};
struct Vertex : Binding {
    Vec normal, outer, smooth, rest;
    double sleeve{}, x{}, y{}, back{}, neck{}, arm{}, hem{}, field{}, waistHeight{}, band{};
};
enum Role { Temporary = -3, Legs = -2, Skin = -1, Cloth = 0, Band = 1, Stitch = 2, Waffle = 9 };
struct Corner {
    Index id{};
    double u{}, v{};
};
struct Face {
    Corner c[3];
    int role{};
    Index operator[](int i) const { return c[i].id; }
    Edge edge(int i) const { return key(c[i].id, c[(i + 1) % 3].id); }
};
struct Cut {
    std::string style;
    double drop, front, back, inside, outside, sleeve, ease, binding, hem, cuff, gather;
    bool operator==(const Cut&) const = default;
    bool loose() const { return sleeve > 0 && sleeve < 1 && ease >= 8; }
    bool halter() const { return style.starts_with("halter_"); }
    double thickness() const {
        return halter() ? .001 : style == "gothic" || style == "crochet" ? .002 : .0014;
    }
};
struct Panels {
    std::vector<Vertex> vertices;
    std::vector<Face> faces;
    Index append(const Vertex& v) {
        if (vertices.size() >= 65535) throw std::runtime_error("Too many cloth vertices");
        vertices.push_back(v);
        return Index(vertices.size() - 1);
    }
    void triangle(Index a, Index b, Index c, int role) { faces.push_back({{{a}, {b}, {c}}, role}); }
    void split(std::vector<Edge>& edges, const std::vector<double>& distance);
    void cut(double Vertex::* value, double offset, int outside, int inside = Cloth);
    void seam(double Vertex::* value, double offset, double width, int role = Stitch);
    void normals();
    void refine();
    void tidy();
    void design(const Cut& cut);
    void fit(const Cut& cut);
    void turn(const Cut& cut);
    void cups(bool sculpted);
};
struct Block {
    size_t morphs;
    std::array<unsigned char, 16> bones;
    Vec pelvis, shoulder, elbow, wrist;
    Panels base;
    std::array<std::vector<Binding>, 6> rings;
    explicit Block(int body);
    Panels draft(const Cut&) const;
    void waist(Panels&, int belt) const;
    void trim(Panels&, const Cut&) const;
};
double slipped(const Vertex&);
double blouse(const Vertex&);
double backEase(Vec, double hip);
void notions(Panels&, int body, const Cut&);
} // namespace rpc::cloth
