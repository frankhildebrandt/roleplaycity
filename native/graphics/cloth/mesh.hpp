#pragma once
#include "panels.hpp"
#include "../glb.hpp"
#include <list>
#include <filesystem>
#include <string_view>
namespace rpc::cloth {
// Owned arrays with a non-owning cgltf view for the existing SkinMesh upload and fitting code.
class Mesh {
    friend class Disk;
    explicit Mesh(std::string label) : name(std::move(label)) {}
    std::vector<Index> indices;
    std::array<std::vector<float>, 16> streams;
    std::array<cgltf_buffer_view, 17> views{};
    std::array<cgltf_accessor, 17> accessors{};
    std::array<cgltf_attribute, 16> attributes{};
    std::array<cgltf_morph_target, 9> targets{};
    std::array<std::string, 9> names{"build-decr", "fitness-decr", "build-incr", "fitness-incr", "backEase",
                                     "bustSmall", "bustLarge", "bustFull", "bustLift"};
    std::array<char*, 9> labels{};
    std::string name, detail = "_DETAIL";
    cgltf_primitive primitive{};
    void bind(bool skin);
    void vertex(const Vertex&, Corner, int, const Block&, bool skin);

  public:
    cgltf_mesh mesh{};
    Mesh(const Panels&, const Block&, const std::string&, bool skin);
    Mesh(const Mesh&) = delete;
    size_t bytes() const;
};
struct Pattern {
    int version, body, id;
    Cut cut;
    bool operator==(const Pattern&) const = default;
};
using Result = std::shared_ptr<const Mesh>;
class Disk {
    std::filesystem::path root;

  public:
    explicit Disk(std::filesystem::path path) : root(std::move(path)) {}
    Result load(const Pattern&, const std::string&) const;
    void save(const Pattern&, const std::string&, const Mesh&) const;
};
class Cache {
    struct Entry {
        Pattern pattern;
        std::string name;
        Result result;
    };
    Disk disk;
    std::list<Entry> entries;
    std::array<std::unique_ptr<Block>, 2> blocks;
    int version = 0;
    Pattern current{};
    Panels draft;

  public:
    explicit Cache(std::filesystem::path path = {}) : disk(std::move(path)) {}
    void warm();
    Result get(const Pattern&, const std::string&);
    const cgltf_mesh& part(const Pattern& pattern, const std::string& name) {
        return get(pattern, name)->mesh;
    }
    size_t bytes() const;
    size_t size() const { return entries.size(); }
    size_t builds = 0;
};
} // namespace rpc::cloth
