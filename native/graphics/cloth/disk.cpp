#include "mesh.hpp"
#include <fstream>
#include <chrono>
#include <cstring>

namespace rpc::cloth {
namespace {
namespace fs = std::filesystem;
using Bytes = std::vector<char>;
constexpr size_t limit = 4 * 1024 * 1024;

// Fixed slots replace obsolete cuts instead of accumulating files on every revision.
fs::path slot(const fs::path& root, const Pattern& p, const std::string& name) {
    if (root.empty() || p.id < 270 || p.id > 279 || p.body < 1 || p.body > 2) return {};
    const auto number = std::to_string(p.id);
    bool valid = name == "top" + number || (p.id == 278 && name == "topCups278");
    for (auto suffix : {"", "_waistJeans", "_waistDenim", "_waistSuit", "_waistWork", "_waistShorts"})
        valid |= name == "topTrim" + number + suffix;
    return valid ? root / (std::to_string(p.body) + "-" + name + ".mesh") : fs::path{};
}
template <class T> void append(Bytes& data, const T* values, size_t count) {
    if (!count) return;
    const auto* begin = reinterpret_cast<const char*>(values);
    data.insert(data.end(), begin, begin + count * sizeof(T));
}
Bytes header(const Pattern& p, const std::string& name) {
    const auto& c = p.cut;
    const std::string tag = "RPCM3/" + std::to_string(p.version) + "/" + std::to_string(p.body) + "/" + name +
                            "/" + c.style + "/";
    Bytes data(tag.begin(), tag.end());
    const double values[] = {c.drop, c.front,   c.back, c.inside, c.outside, c.sleeve,
                             c.ease, c.binding, c.hem,  c.cuff,   c.gather};
    append(data, values, std::size(values));
    return data;
}
uint32_t checksum(const Bytes& data) {
    uint32_t sum = 2166136261u;
    for (unsigned char b : data)
        sum = (sum ^ b) * 16777619u;
    return sum;
}
} // namespace
Result Disk::load(const Pattern& p, const std::string& name) const {
    const auto path = slot(root, p, name);
    if (path.empty()) return {};
    std::ifstream in(path, std::ios::binary | std::ios::ate);
    const auto length = in.tellg();
    if (length < 4 || length > static_cast<std::streamoff>(limit)) return {};
    Bytes data(size_t(length) - 4);
    uint32_t sum;
    in.seekg(0);
    if (!in.read(data.data(), data.size()) || !in.read(reinterpret_cast<char*>(&sum), 4) ||
        checksum(data) != sum)
        return {};
    auto expected = header(p, name);
    if (data.size() < expected.size() || !std::equal(expected.begin(), expected.end(), data.begin()))
        return {};
    size_t cursor = expected.size();
    auto read = [&]<class T>(std::vector<T>& out, size_t maximum) {
        if (data.size() - cursor < 4) return false;
        uint32_t count;
        std::memcpy(&count, data.data() + cursor, 4);
        cursor += 4;
        if (count > maximum || count > (data.size() - cursor) / sizeof(T)) return false;
        out.resize(count);
        if (count) std::memcpy(out.data(), data.data() + cursor, count * sizeof(T));
        cursor += count * sizeof(T);
        return true;
    };
    std::shared_ptr<Mesh> m(new Mesh(name));
    if (!read(m->indices, 3000000) || m->indices.empty() || m->indices.size() % 3) return {};
    const bool skin = name.starts_with("topTrim");
    const size_t widths[] = {3, 3, 2, 4, 4, 2, skin ? 3u : 0u};
    const size_t end = 7 + (p.body == 2 ? 8 : 4) + skin;
    size_t n = 0;
    for (size_t i = 0; i < m->streams.size(); ++i) {
        auto& stream = m->streams[i];
        const size_t width = i < 7 ? widths[i] : i < end ? 3 : 0;
        if (!read(stream, 65535 * width)) return {};
        if (i == 0) n = stream.size() / 3;
        if (skin && i >= 12 && stream.empty()) continue;
        if (!n || stream.size() != n * width) return {};
        for (float x : stream)
            if (!std::isfinite(x)) return {};
    }
    if (cursor != data.size() || *std::max_element(m->indices.begin(), m->indices.end()) >= n) return {};
    m->bind(skin);
    return m;
}
void Disk::save(const Pattern& p, const std::string& name, const Mesh& mesh) const {
    const auto path = slot(root, p, name);
    if (path.empty()) return;
    std::error_code ec;
    fs::create_directories(root, ec);
    if (ec) return;
    auto data = header(p, name);
    auto write = [&](auto& stream) {
        uint32_t count = stream.size();
        append(data, &count, 1);
        append(data, stream.data(), count);
    };
    write(mesh.indices);
    for (auto& stream : mesh.streams)
        write(stream);
    const auto sum = checksum(data);
    append(data, &sum, 1);
    if (data.size() > limit) return;
    auto temp = path;
    temp += "." + std::to_string(std::chrono::steady_clock::now().time_since_epoch().count()) + ".tmp";
    std::ofstream out(temp, std::ios::binary);
    out.write(data.data(), data.size());
    out.close();
    if (out) fs::rename(temp, path, ec);
    if (!out || ec) fs::remove(temp, ec);
}
} // namespace rpc::cloth
