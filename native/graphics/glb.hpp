#pragma once

#include <external/cgltf.h>

#include <memory>
#include <stdexcept>
#include <string>
#include <vector>

namespace rpc {
using Glb = std::unique_ptr<cgltf_data, decltype(&cgltf_free)>;

// All runtime geometry lives in one self-contained binary glTF buffer.
inline Glb loadGlb(const std::string& path) {
    cgltf_options options{};
    cgltf_data* parsed = nullptr;
    if (cgltf_parse_file(&options, path.c_str(), &parsed) != cgltf_result_success)
        throw std::runtime_error("Could not read " + path);
    Glb data{parsed, cgltf_free};
    if (data->file_type != cgltf_file_type_glb || data->buffers_count != 1 || data->buffers[0].uri ||
        cgltf_load_buffers(&options, data.get(), path.c_str()) != cgltf_result_success ||
        cgltf_validate(data.get()) != cgltf_result_success)
        throw std::runtime_error("Expected a single embedded GLB in " + path);
    return data;
}

inline std::vector<float> unpack(const cgltf_accessor* data, size_t count, cgltf_type shape) {
    if (!data || data->count != count || data->type != shape)
        throw std::runtime_error("Invalid mesh attribute");
    std::vector<float> result(count * cgltf_num_components(shape));
    if (cgltf_accessor_unpack_floats(data, result.data(), result.size()) != result.size())
        throw std::runtime_error("Unreadable mesh attribute");
    return result;
}
} // namespace rpc
