#include "mixer.hpp"
#include "modules.hpp"

#include <SDL3/SDL.h>
#include <sol/sol.hpp>

#include <memory>
#include <mutex>

namespace {
class Effects {
  public:
    // Only the game loads the sound bank, before playback begins.
    int load(const std::string& path) {
        if (stream) return 0;
        SDL_AudioSpec spec{};
        Uint8* bytes = nullptr;
        Uint32 size = 0;
        if (!SDL_LoadWAV(path.c_str(), &spec, &bytes, &size)) return 0;
        std::unique_ptr<Uint8, decltype(&SDL_free)> owner(bytes, SDL_free);
        if (spec.format != SDL_AUDIO_S16 || spec.channels != 1 || spec.freq != rpc::Mixer::sourceRate ||
            size % sizeof(int16_t)) return 0;
        return mixer.add({reinterpret_cast<const int16_t*>(bytes), size / sizeof(int16_t)});
    }

    bool start() {
        if (stream) return true;
        if (!SDL_WasInit(SDL_INIT_AUDIO) && !SDL_InitSubSystem(SDL_INIT_AUDIO)) return false;
        const SDL_AudioSpec spec{SDL_AUDIO_S16, 2, rpc::sampleRate};
        stream.reset(SDL_OpenAudioDeviceStream(SDL_AUDIO_DEVICE_DEFAULT_PLAYBACK, &spec, supply, this));
        if (stream && !SDL_ResumeAudioStreamDevice(stream.get())) close();
        return stream != nullptr;
    }

    void close() {
        stream.reset();
        mixer.clear();
    }

    bool play(int clip, float gain, float pan, float pitch) {
        std::scoped_lock lock(mutex);
        return mixer.play(clip, gain, pan, pitch);
    }

    bool loop(int slot, int clip, float gain, float pan, float pitch) {
        std::scoped_lock lock(mutex);
        return mixer.loop(slot, clip, gain, pan, pitch);
    }

    void clear() {
        std::scoped_lock lock(mutex);
        mixer.clear();
    }

    // Render the same stereo PCM offline for replay and headless tests.
    std::string render(int frames) {
        if (stream || frames < 1 || frames > rpc::sampleRate) return {};
        std::vector<int16_t> pcm(frames * 2);
        mixer.mix(pcm);
        return {reinterpret_cast<const char*>(pcm.data()), pcm.size() * sizeof(int16_t)};
    }

  private:
    // SDL requests additional bytes from its audio thread. It never waits on the render loop.
    static void SDLCALL supply(void* userdata, SDL_AudioStream* stream, int bytes, int) {
        auto& self = *static_cast<Effects*>(userdata);
        std::array<int16_t, rpc::frameSamples * 2> pcm;
        constexpr int stride = 2 * sizeof(int16_t);
        while (bytes > 0) {
            int frames = std::min((bytes - 1) / stride + 1, rpc::frameSamples);
            {
                std::scoped_lock lock(self.mutex);
                self.mixer.mix(std::span(pcm.data(), frames * 2));
            }
            if (!SDL_PutAudioStreamData(stream, pcm.data(), frames * stride)) return;
            bytes -= frames * stride;
        }
    }

    rpc::Mixer mixer;
    std::mutex mutex;
    std::unique_ptr<SDL_AudioStream, decltype(&SDL_DestroyAudioStream)> stream{nullptr,
                                                                             SDL_DestroyAudioStream};
};
} // namespace

void rpc::bindEffects(sol::state& lua) {
    sol::table audio = lua["audio"];
    audio.new_usertype<Effects>("Effects", sol::no_constructor, "load", &Effects::load, "start",
                                &Effects::start, "play", &Effects::play, "loop", &Effects::loop,
                                "clear", &Effects::clear, "close", &Effects::close, "render", &Effects::render);
    audio.set_function("effects", [] { return std::make_unique<Effects>(); });
}
