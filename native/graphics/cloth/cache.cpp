#include "mesh.hpp"
namespace rpc::cloth {
namespace {
int waistband(const std::string& name) {
    constexpr std::string_view belts[] = {"_waistJeans", "_waistDenim", "_waistSuit", "_waistWork",
                                          "_waistShorts"};
    for (int i = 0; i < 5; i++)
        if (name.ends_with(belts[i])) return i + 1;
    return 0;
}
size_t storage(const Panels& p) {
    return p.vertices.capacity() * sizeof(Vertex) + p.faces.capacity() * sizeof(Face);
}
} // namespace
// Keep only the last working pattern. Completed neutral parts can be reused across figures and poses.
Result Cache::get(const Pattern& pattern, const std::string& name) {
    if (version != 0 && pattern.version != version) {
        entries.clear();
        blocks = {};
        current = {};
    }
    version = pattern.version;
    for (auto it = entries.begin(); it != entries.end(); ++it)
        if (it->pattern == pattern && it->name == name) {
            entries.splice(entries.begin(), entries, it);
            return entries.front().result;
        }
    if (auto cached = disk.load(pattern, name)) {
        entries.emplace_front(pattern, name, cached);
        if (entries.size() > 8) entries.pop_back();
        return cached;
    }
    auto& block = blocks.at(pattern.body - 1);
    if (!block) block = std::make_unique<Block>(pattern.body);
    if (current != pattern) {
        draft = block->draft(pattern.cut);
        current = pattern;
        ++builds;
    }
    auto piece = draft;
    bool skin = name.starts_with("topTrim");
    if (skin || name.starts_with("topCups")) {
        block->trim(piece, pattern.cut);
        if (skin) {
            // Carry the abdominal skin up to the halter band so its edge stays behind the seam.
            if (pattern.body == 2 && pattern.cut.style == "halter_v") {
                for (auto& v : piece.vertices)
                    v.field = max(v.y + 206, abs(v.x) - 190);
                piece.cut(&Vertex::field, 0, Skin);
            }
            if (int belt = waistband(name)) block->waist(piece, belt);
        } else {
            piece.cups(pattern.body == 2);
        }
    } else {
        piece.turn(pattern.cut);
        notions(piece, pattern.body, pattern.cut);
    }
    auto result = std::make_shared<Mesh>(piece, *block, name, skin);
    disk.save(pattern, name, *result);
    entries.emplace_front(pattern, name, result);
    if (entries.size() > 8) entries.pop_back();
    return entries.front().result;
}
void Cache::warm() {
    for (int body : {1, 2})
        if (!blocks[body - 1]) blocks[body - 1] = std::make_unique<Block>(body);
}
size_t Cache::bytes() const {
    size_t n = storage(draft);
    for (auto& b : blocks)
        if (b) {
            n += storage(b->base);
            for (auto& ring : b->rings)
                n += ring.capacity() * sizeof(Binding);
        }
    for (auto& entry : entries)
        n += entry.result->bytes();
    return n;
}
} // namespace rpc::cloth
