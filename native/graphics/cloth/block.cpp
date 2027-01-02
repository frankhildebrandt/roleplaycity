#include "panels.hpp"
#include <fstream>
#include <cstring>
#include <bit>
namespace rpc::cloth {
namespace {
struct Reader {
    std::vector<char> data;
    size_t cursor = 0;
    size_t morphs;
    explicit Reader(const std::string& name, int body) {
        static_assert(std::endian::native == std::endian::little);
        const auto path = "assets/characters/" + name + (body == 1 ? "-male.bin" : "-female.bin");
        std::ifstream file(path, std::ios::binary | std::ios::ate);
        auto size = file.tellg();
        if (size <= 0 || size > 4 * 1024 * 1024) throw std::runtime_error("Invalid tailoring file " + path);
        data.resize(size);
        file.seekg(0);
        if (!file.read(data.data(), size)) throw std::runtime_error("Cannot read " + path);
        morphs = body == 2 ? 8 : 4;
        if (read<std::array<char, 4>>() != std::array{'R', 'P', 'C', body == 2 ? '2' : '1'})
            throw std::runtime_error("Unknown tailoring block");
    }
    template <class T> T read() {
        T t;
        if (data.size() - cursor < sizeof t) throw std::runtime_error("Truncated tailoring file");
        std::memcpy(&t, data.data() + cursor, sizeof t);
        cursor += sizeof t;
        return t;
    }
    uint32_t count(size_t expected = 0) {
        auto n = read<uint32_t>();
        if (!n || n > 150000 || (expected && n != expected))
            throw std::runtime_error("Invalid tailoring block length");
        return n;
    }
    template <class T> Vec vector() { return {read<T>(), read<T>(), read<T>()}; }
    template <class T> void binding(Binding& v, bool upper = false, bool waist = false) {
        v.point = vector<T>();
        for (size_t i = 0; i < (waist ? 4 : morphs); ++i)
            v.morph[i] = vector<T>();
        if (upper)
            v.ease = vector<T>();
        else
            for (auto& w : v.weights)
                w = read<T>();
    }
    void faces(Panels& p, bool trim = false) {
        auto n = count();
        auto start = p.faces.size();
        p.faces.resize(start + n);
        for (size_t i = start; i < p.faces.size(); ++i) {
            for (auto& c : p.faces[i].c) {
                c.id = read<Index>();
                if (c.id >= p.vertices.size()) throw std::runtime_error("Invalid tailoring index");
            }
            if (trim) p.faces[i].role = read<Index>();
        }
        if (trim) return;
        count(n);
        for (auto& f : p.faces)
            for (auto& c : f.c) {
                c.u = read<double>();
                c.v = read<double>();
            }
    }
};
} // namespace
Block::Block(int body) {
    Reader r("block", body);
    morphs = r.morphs;
    r.count(bones.size());
    bones = r.read<decltype(bones)>();
    r.count(4);
    pelvis = r.vector<double>();
    shoulder = r.vector<double>();
    elbow = r.vector<double>();
    wrist = r.vector<double>();
    base.vertices.resize(r.count());
    for (auto& v : base.vertices) {
        r.binding<double>(v);
        v.normal = r.vector<double>();
        v.smooth = r.vector<double>();
        v.sleeve = r.read<double>();
    }
    r.faces(base);
    for (auto& ring : rings) {
        ring.resize(r.count());
        for (auto& row : ring)
            r.binding<double>(row, &ring == &rings[0], true);
        std::sort(ring.begin(), ring.end(), [&](auto& a, auto& b) {
            return atan2(a.point.x, a.point.z - pelvis.z) < atan2(b.point.x, b.point.z - pelvis.z);
        });
    }
}
void notions(Panels& p, int body, const Cut& cut) {
    if (cut.style == "crew" || cut.style == "raglan") return;
    Reader r("notions-" + cut.style, body);
    Panels trim;
    trim.vertices.resize(r.count());
    for (auto& v : trim.vertices) {
        if (body == 2) r.binding<double>(v);
        else r.binding<float>(v);
        v.outer = v.point;
        v.smooth = body == 2 ? r.vector<double>() : r.vector<float>();
    }
    r.faces(trim, true);
    auto start = p.vertices.size();
    for (auto& v : trim.vertices)
        p.append(v);
    for (auto& f : trim.faces)
        p.triangle(start + f[0], start + f[1], start + f[2], f.role);
}
} // namespace rpc::cloth
