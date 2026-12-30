#include "portraits.hpp"
#include "recorder.hpp"
#include "screen_pass.hpp"
#include "graphics/geometry.hpp"

#include <cmath>
#include <stdexcept>
#include <string>

namespace rpc::gpu {
namespace {
// Trees change to their picture at this distance, and their bark and leaves have the usual size at this height.
constexpr float distance = 95, size = 10;
constexpr float side = 0.33f * size, top = 0.57f * size, middle = 0.49f * size;
constexpr float elevation[]{0, 30, 90};

template <class T> T checked(T value, const char* operation) {
    if (!value) throw std::runtime_error(std::string("GPU portraits: ") + operation + ": " + SDL_GetError());
    return value;
}

// Look level at the middle of the tree from this place around it. The basis equals the one of a card.
void look(Frame& frame, float azimuth, float above) {
    const Vector3 toward{std::sin(azimuth) * std::cos(above), std::sin(above), std::cos(azimuth) * std::cos(above)};
    const Vector3 right{std::cos(azimuth), 0, -std::sin(azimuth)}, up = Vector3CrossProduct(toward, right);
    frame.origin = frame.eye = Vector3{0, middle, 0} + toward * distance;
    const Matrix view{right.x, right.y, right.z, 0, up.x, up.y, up.z, 0, toward.x, toward.y, toward.z, 0, 0, 0, 0, 1};
    // The nearest depth is one, as in every camera.
    auto projection = MatrixIdentity();
    projection.m0 = 1 / side;
    projection.m5 = 1 / top;
    projection.m10 = 1 / (2 * float(size));
    projection.m14 = 0.5f + distance / (2 * size);
    frame.viewProjection = MatrixToFloatV(MatrixMultiply(view, projection));
}
} // namespace

void Portraits::bake(Recorder& recorder, std::span<const Geometry* const> trees, SDL_GPUTextureFormat depth,
                     Frame frame) {
    SDL_GPUTextureCreateInfo info{};
    info.type = SDL_GPU_TEXTURETYPE_2D_ARRAY;
    info.format = albedoFormat;
    info.usage = SDL_GPU_TEXTUREUSAGE_SAMPLER | SDL_GPU_TEXTUREUSAGE_COLOR_TARGET;
    info.width = width * around;
    info.height = height * elevations;
    info.layer_count_or_depth = Uint32(trees.size());
    info.num_levels = levels;
    pictures.reset(checked(SDL_CreateGPUTexture(device(), &info), "create pictures"));

    const Target target{lightFormat, depth, SDL_GPU_SAMPLECOUNT_1, false, true, true};
    const auto light = screenTexture(info.width, info.height, target.color);
    const auto motion = screenTexture(info.width, info.height, target.motionFormat());
    info.type = SDL_GPU_TEXTURETYPE_2D;
    info.format = depth;
    info.usage = SDL_GPU_TEXTUREUSAGE_DEPTH_STENCIL_TARGET;
    info.layer_count_or_depth = info.num_levels = 1;
    const TextureHandle nearest(checked(SDL_CreateGPUTexture(device(), &info), "create depth"));

    const auto model = MatrixScale(size, size, size);
    for (Uint32 layer = 0; const auto* tree : trees) {
        SDL_GPUColorTargetInfo colors[3]{};
        colors[0].texture = light.get();
        colors[1].texture = motion.get();
        colors[2].texture = pictures.get();
        colors[2].layer_or_depth_plane = layer++;
        colors[2].store_op = SDL_GPU_STOREOP_STORE;
        SDL_GPUDepthStencilTargetInfo z{};
        z.texture = nearest.get();
        z.store_op = z.stencil_store_op = SDL_GPU_STOREOP_DONT_CARE;
        for (auto& color : colors) color.load_op = SDL_GPU_LOADOP_CLEAR;
        z.load_op = SDL_GPU_LOADOP_CLEAR;
        const PassHandle pass(checked(SDL_BeginGPURenderPass(commands(), colors, 3, &z), "begin picture"));
        for (int i = 0; i < around * elevations; ++i) {
            const int column = i % around, row = i / around;
            const SDL_GPUViewport view{float(column * width), float(row * height), float(width), float(height), 0, 1};
            SDL_SetGPUViewport(pass.get(), &view);
            look(frame, float(column) * 2 * PI / around, elevation[row] * DEG2RAD);
            recorder.begin(pass.get(), target, Program::world, frame);
            auto placed = model;
            placed.m12 = -frame.origin.x;
            placed.m13 = -frame.origin.y;
            placed.m14 = -frame.origin.z;
            recorder.geometry(tree->mesh(), placed);
            recorder.geometry(tree->mesh(), placed, Layer::foliage);
        }
    }
    SDL_GenerateMipmapsForGPUTexture(commands(), pictures.get());
}
} // namespace rpc::gpu
