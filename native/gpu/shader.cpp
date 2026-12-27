#include "shader.hpp"
#include "display.hpp"

#include <SDL3/SDL_error.h>
#include <SDL3/SDL_iostream.h>

#include <fstream>
#include <memory>
#include <sstream>
#include <stdexcept>
#include <string>

namespace rpc::gpu {
namespace {
constexpr auto indexPath = "shaders/gpu/bindings.txt";

struct Checksum {
    Uint32 seed;
    Uint32 expected;
};

// The compiler checks the entry point, stage and bindings. The CRC ties that exact record to its code.
Checksum readBindings(const std::string& name, SDL_GPUShaderCreateInfo& info) {
    std::ifstream file(indexPath);
    std::string line;
    if (!std::getline(file, line) || line != "RPC_GPU 1")
        throw std::runtime_error(name + ": missing or unsupported " + indexPath);

    const auto prefix = name + " ";
    while (std::getline(file, line)) {
        if (!line.starts_with(prefix)) continue;
        std::istringstream row(line);
        std::string label, extra;
        row >> label >> info.num_samplers >> info.num_storage_textures >> info.num_storage_buffers >>
            info.num_uniform_buffers;
        const auto length = row.tellg();
        Uint32 spirv, metal;
        if (!(row >> spirv >> metal) || row >> extra || info.num_samplers > 16 ||
            info.num_storage_textures > 8 || info.num_storage_buffers > 8 || info.num_uniform_buffers > 4)
            throw std::runtime_error(name + ": invalid shader bindings in " + indexPath);
        return {SDL_crc32(0, line.data(), static_cast<size_t>(length)),
                info.format == SDL_GPU_SHADERFORMAT_SPIRV ? spirv : metal};
    }
    throw std::runtime_error(name + ": shader not listed in " + indexPath);
}
} // namespace

SDL_GPUShader* loadShader(const char* name) {
    const std::string filename = name ? name : "";
    SDL_GPUShaderCreateInfo info{};
    if (filename.ends_with(".vs"))
        info.stage = SDL_GPU_SHADERSTAGE_VERTEX;
    else if (filename.ends_with(".fs"))
        info.stage = SDL_GPU_SHADERSTAGE_FRAGMENT;
    else
        throw std::runtime_error("Expected a .vs or .fs shader name, got '" + filename + "'");

    auto* gpu = device();
    if (!gpu) throw std::runtime_error(filename + ": GPU device not initialized");
    const auto formats = SDL_GetGPUShaderFormats(gpu);
    const bool spirv = formats & SDL_GPU_SHADERFORMAT_SPIRV;
    if (!spirv && !(formats & SDL_GPU_SHADERFORMAT_MSL))
        throw std::runtime_error(filename + ": GPU driver supports neither SPIR-V nor MSL");
    info.format = spirv ? SDL_GPU_SHADERFORMAT_SPIRV : SDL_GPU_SHADERFORMAT_MSL;
    info.entrypoint = spirv ? "main" : "rpc_main";
    const auto checksum = readBindings(filename, info);
    const auto path = "shaders/gpu/" + filename + (spirv ? ".spv" : ".metal");
    std::unique_ptr<void, decltype(&SDL_free)> code(SDL_LoadFile(path.c_str(), &info.code_size), SDL_free);
    if (!code) throw std::runtime_error(path + ": " + SDL_GetError());
    info.code = static_cast<const Uint8*>(code.get());
    if (!info.code_size || SDL_crc32(checksum.seed, info.code, info.code_size) != checksum.expected)
        throw std::runtime_error(path + ": stale or corrupt shader, rebuild together with " + indexPath);

    SDL_ClearError();
    if (auto* shader = SDL_CreateGPUShader(gpu, &info)) return shader;
    const char* error = SDL_GetError();
    throw std::runtime_error(path + " (" + SDL_GetGPUDeviceDriver(gpu) + ", " + info.entrypoint + "): " +
                             (*error ? error : "SDL_CreateGPUShader failed, see the GPU compiler log"));
}
} // namespace rpc::gpu
