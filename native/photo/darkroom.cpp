#include "darkroom.hpp"
#include "develop.hpp"

#include <sol/sol.hpp>

#include <algorithm>
#include <chrono>
#include <future>
#include <optional>
#include <utility>

namespace rpc::photo::darkroom {
namespace {
constexpr int sampleWidth = 320, sampleHeight = 180;

// Every job works on its own copy, so a new photo can arrive at any time.
struct Negative {
    std::string path;
    Frame small;
    Proof proof;
};
std::optional<Negative> negative;
std::future<Proof> proof;
std::future<Frame> sheet;
std::future<std::string> version;
std::string jpeg, kept;
int samples{};

// Take the result of a finished job. A failed one leaves an empty result.
template <typename T> std::optional<T> take(std::future<T>& job) {
    if (!job.valid() || job.wait_for(std::chrono::seconds(0)) != std::future_status::ready) return {};
    try {
        return job.get();
    } catch (const std::exception&) {
        return T{};
    }
}

Tint tint(const sol::table& values, const char* name, Tint fallback) {
    const sol::optional<sol::table> color = values[name];
    if (!color) return fallback;
    for (int i = 0; i < 3; ++i)
        fallback[i] = color->get<float>(i + 1);
    return fallback;
}

Look readLook(const sol::table& values) {
    Look look;
    const std::pair<const char*, float&> numbers[]{
        {"exposure", look.exposure},   {"mono", look.mono}, {"saturation", look.saturation},
        {"contrast", look.contrast},   {"fade", look.fade}, {"glow", look.glow},
        {"threshold", look.threshold}, {"haze", look.haze}, {"lamp", look.lamp},
        {"shade", look.shade}};
    for (const auto& [name, value] : numbers)
        value = values.get_or(name, value);
    const std::pair<const char*, Tint&> tints[]{
        {"gain", look.gain},     {"gel", look.gel},     {"weights", look.weights}, {"shadows", look.shadows},
        {"lights", look.lights}, {"bloom", look.bloom}, {"air", look.air},         {"sun", look.sun}};
    for (const auto& [name, value] : tints)
        value = tint(values, name, value);
    return look;
}

Recipe readRecipe(const sol::table& values) {
    Recipe recipe;
    if (const sol::optional<sol::table> look = values["look"]) {
        recipe.look = readLook(*look);
        recipe.strength = std::clamp(values.get_or("strength", 1.0f), 0.0f, 1.0f);
    }
    recipe.angle = values.get_or("angle", 0.0f);
    const auto slider = [&](const char* name) { return std::clamp(values.get_or(name, 0.0f), -1.0f, 1.0f); };
    recipe.brightness = slider("brightness");
    recipe.contrast = slider("contrast");
    recipe.warmth = slider("warmth");
    recipe.saturation = slider("saturation");
    return recipe;
}

bool start(const sol::table& values) {
    if (!negative || proof.valid()) return false;
    const auto recipe = readRecipe(values);
    if (recipe.neutral()) {
        jpeg.clear();
        clear(Slot::version);
        return true;
    }
    proof = std::async(std::launch::async, prove, negative->small, recipe);
    return true;
}

// True while the visible picture is older than the last recipe. Uploading stays on the render thread.
bool developing() {
    if (auto result = take(proof)) {
        jpeg.clear();
        if (!result->jpeg.empty() && prepare(Slot::version, result->image)) jpeg = std::move(result->jpeg);
    }
    return proof.valid();
}

bool startSheet(const sol::table& looks) {
    if (!negative || sheet.valid()) return false;
    std::vector<Recipe> recipes;
    for (size_t i = 1; i <= looks.size(); ++i)
        recipes.push_back(readRecipe(looks.get<sol::table>(i)));
    samples = int(recipes.size());
    sheet = std::async(std::launch::async, [small = negative->small, recipes = std::move(recipes)] {
        const auto sample = crop(small, sampleWidth, sampleHeight);
        Frame all{sampleWidth, sampleHeight * int(recipes.size()), {}};
        all.pixels.reserve(size_t(all.width) * all.height * 4);
        for (const auto& recipe : recipes) {
            auto copy = sample;
            develop(copy, recipe, 1);
            for (size_t i = 0; i < copy.pixels.size(); i += 3)
                all.pixels.insert(all.pixels.end(),
                                  {copy.pixels[i], copy.pixels[i + 1], copy.pixels[i + 2], uint8_t{255}});
        }
        return all;
    });
    return true;
}

bool drawSample(int index, float x, float y, float w, float h) {
    if (const auto result = take(sheet); result && !result->pixels.empty()) prepare(Slot::samples, *result);
    if (!prepared(Slot::samples) || index < 1 || index > samples) return false;
    const float edge = 0.5f / sampleHeight;
    draw(Slot::samples, x, y, w, h, (index - 1 + edge) / samples, (index - edge) / samples);
    return true;
}

bool startVersion(const sol::table& values, const std::string& suffix) {
    const auto plain = [](char c) { return (c >= 'a' && c <= 'z') || (c >= '0' && c <= '9') || c == '-'; };
    if (!negative || version.valid() || suffix.empty() || !std::ranges::all_of(suffix, plain)) return false;
    kept.clear();
    version = std::async(std::launch::async, keep, negative->path, readRecipe(values), suffix);
    return true;
}

// Whether the full size is still being written, then the path of the new file. An empty path means failure.
std::pair<bool, std::string> keeping() {
    if (auto result = take(version)) kept = std::move(*result);
    return {version.valid(), kept};
}
} // namespace

void load(std::string path, Frame small, Proof first) {
    negative.emplace(std::move(path), std::move(small), std::move(first));
}

// A version that is still being written belongs to its file and goes on.
void empty() {
    proof = {};
    sheet = {};
    negative.reset();
    jpeg.clear();
    for (const auto slot : {Slot::original, Slot::version, Slot::samples})
        clear(slot);
}

bool review(float x, float y, float w, float h, bool original) {
    if (!negative || negative->proof.jpeg.empty()) return false;
    if (!prepared(Slot::original) && !prepare(Slot::original, negative->proof.image)) return false;
    draw(original || jpeg.empty() ? Slot::original : Slot::version, x, y, w, h);
    return true;
}

// The JPEG of the picture on the screen stays in memory. The upload never reopens a user-editable file.
std::string attachment() {
    if (!negative || proof.valid() || !prepared(Slot::original)) return {};
    return jpeg.empty() ? negative->proof.jpeg : jpeg;
}

void bind(sol::table& archive) {
    archive.set_function("develop", &start);
    archive.set_function("developing", &developing);
    archive.set_function("samples", &startSheet);
    archive.set_function("drawSample", &drawSample);
    archive.set_function("keep", &startVersion);
    archive.set_function("keeping", &keeping);
}
} // namespace rpc::photo::darkroom
