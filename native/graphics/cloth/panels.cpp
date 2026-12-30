#include "panels.hpp"
#include <unordered_map>
#include <bit>
namespace rpc::cloth {
// All fields are continuous samples. Interpolate the complete rig and each guide at the same crossing.
static Vertex between(Vertex a, Vertex b, double t) {
    static_assert(sizeof(Vertex) == (3 + 12 + 16 + 3 + 12 + 10) * sizeof(double));
    using Samples = std::array<double, sizeof(Vertex) / sizeof(double)>;
    auto x = std::bit_cast<Samples>(a), y = std::bit_cast<Samples>(b);
    for (size_t i = 0; i < x.size(); ++i)
        x[i] += t * (y[i] - x[i]);
    return std::bit_cast<Vertex>(x);
}

// Split both sides of each welded edge, retaining independent texture corners.
void Panels::split(std::vector<Edge>& edges, const std::vector<double>& d) {
    if (edges.empty()) return;
    std::sort(edges.begin(), edges.end());
    edges.erase(std::unique(edges.begin(), edges.end()), edges.end());
    std::unordered_map<Edge, Index> fresh;
    fresh.reserve(edges.size());
    auto fraction = [&](Index a, Index b) { return d.empty() ? .5 : d[a] / (d[a] - d[b]); };
    std::vector<bool> marked;
    if (d.empty()) marked.resize(vertices.size());
    for (auto e : edges) {
        Index a = e >> 16, b = e & 65535;
        if (d.empty()) marked[a] = marked[b] = true;
        fresh.emplace(e, append(between(vertices[a], vertices[b], fraction(a, b))));
    }
    auto join = [&](Corner a, Corner b) {
        double t = fraction(a.id, b.id);
        return Corner{fresh.at(key(a.id, b.id)), a.u + t * (b.u - a.u), a.v + t * (b.v - a.v)};
    };
    std::vector<Face> add;
    add.reserve(4 * edges.size());
    size_t kept = 0;
    for (auto& f : faces) {
        bool hit[3]{};
        for (int i = 0; i < 3; i++)
            if (d.empty() ? marked[f[i]] : d[f[i]] * d[f[(i + 1) % 3]] < 0)
                hit[i] = fresh.contains(f.edge(i));
        if (!hit[0] && !hit[1] && !hit[2]) {
            faces[kept++] = f;
            continue;
        }
        int i = 0;
        while (i < 3 && (!hit[i] || hit[(i + 1) % 3]))
            ++i;
        if (i == 3) throw std::runtime_error("Ambiguous panel split");
        auto a = f.c[i], b = f.c[(i + 1) % 3], c = f.c[(i + 2) % 3], ab = join(a, b);
        if (hit[(i + 2) % 3]) {
            auto ca = join(a, c);
            add.push_back({{a, ab, ca}, f.role});
            add.push_back({{ab, b, c}, f.role});
            add.push_back({{ab, c, ca}, f.role});
        } else {
            add.push_back({{a, ab, c}, f.role});
            add.push_back({{ab, b, c}, f.role});
        }
    }
    faces.resize(kept);
    faces.insert(faces.end(), add.begin(), add.end());
}

void Panels::cut(double Vertex::* value, double offset, int outside, int inside) {
    std::vector<double> d;
    d.reserve(vertices.size());
    for (auto& v : vertices) {
        double x = v.*value - offset;
        d.push_back(abs(x) < .35 ? 0 : x);
    }
    std::vector<Edge> edges;
    for (auto& f : faces)
        if (f.role == inside)
            for (int i = 0; i < 3; i++)
                if (d[f[i]] * d[f[(i + 1) % 3]] < 0) edges.push_back(f.edge(i));
    split(edges, d);
    d.resize(vertices.size());
    for (auto& f : faces)
        if (f.role == inside && d[f[0]] + d[f[1]] + d[f[2]] < 0) f.role = outside;
}
void Panels::seam(double Vertex::* value, double offset, double width, int role) {
    cut(value, offset + width / 2, Temporary);
    cut(value, offset - width / 2, Cloth, Temporary);
    for (auto& f : faces)
        if (f.role == Temporary) f.role = role;
}
void Panels::normals() {
    for (auto& v : vertices)
        v.smooth = {};
    std::vector<Vec> normals;
    normals.reserve(faces.size());
    for (auto& f : faces) {
        auto a = vertices[f[0]].outer;
        auto n = (vertices[f[1]].outer - a).cross(vertices[f[2]].outer - a);
        normals.push_back(n);
    }
    for (int corner = 0; corner < 3; corner++)
        for (size_t i = 0; i < faces.size(); i++) {
            auto& v = vertices[faces[i][corner]];
            v.smooth = v.smooth + normals[i];
        }
    for (auto& v : vertices)
        v.smooth = v.smooth.length() < 1e-10 ? Vec{0, 1, 0} : v.smooth.unit();
}
} // namespace rpc::cloth
