#include "binaural.hpp"
#include "modules.hpp"
#include "tone.hpp"

#include <SDL3/SDL.h>
#include <sol/sol.hpp>

#include <algorithm>
#include <memory>
#include <optional>

#ifdef __APPLE__
const char* microphonePermission(bool request);
#else
static const char* microphonePermission(bool) {
    return "granted";
}
#endif

namespace {
class Stream {
  public:
    explicit Stream(bool recording) : input(recording) {
        if (!SDL_WasInit(SDL_INIT_AUDIO) && !SDL_InitSubSystem(SDL_INIT_AUDIO)) return;
        const auto device = input ? SDL_AUDIO_DEVICE_DEFAULT_RECORDING : SDL_AUDIO_DEVICE_DEFAULT_PLAYBACK;
        const SDL_AudioSpec format{SDL_AUDIO_S16, input ? 1 : 2, rpc::sampleRate};
        stream.reset(SDL_OpenAudioDeviceStream(device, &format, nullptr, nullptr));
        if (stream && !SDL_ResumeAudioStreamDevice(stream.get())) close();
    }

    bool ready() const { return stream != nullptr; }
    void close() { stream.reset(); }
    void pause(bool paused) {
        if (!stream || input) return;
        if (paused)
            SDL_PauseAudioStreamDevice(stream.get());
        else
            SDL_ResumeAudioStreamDevice(stream.get());
    }
    void clear() {
        if (stream) SDL_ClearAudioStream(stream.get());
    }

    std::optional<std::string> read() {
        if (!stream || !input ||
            SDL_GetAudioStreamAvailable(stream.get()) < static_cast<int>(sizeof(rpc::Frame))) {
            return std::nullopt;
        }
        rpc::Frame pcm;
        if (SDL_GetAudioStreamData(stream.get(), pcm.data(), sizeof(pcm)) != static_cast<int>(sizeof(pcm))) {
            return std::nullopt;
        }
        return std::string(reinterpret_cast<const char*>(pcm.data()), sizeof(pcm));
    }

    int queued() const {
        if (!stream || input) return 0;
        return SDL_GetAudioStreamQueued(stream.get()) / static_cast<int>(sizeof(rpc::Frame) * 2);
    }

    bool writeStereo(std::string_view pcm) {
        if (!stream || input || pcm.size() != 2 * sizeof(rpc::Frame)) return false;
        return SDL_PutAudioStreamData(stream.get(), pcm.data(), static_cast<int>(pcm.size()));
    }

    bool write(std::string_view pcm, float left, float right) {
        if (!stream || input) return false;
        const auto mono = rpc::readFrame(pcm);
        std::array<int16_t, rpc::frameSamples * 2> stereo;
        const auto l = std::clamp(left, 0.0f, 1.0f);
        const auto r = std::clamp(right, 0.0f, 1.0f);
        for (size_t i = 0; i < mono.size(); ++i) {
            stereo[2 * i] = static_cast<int16_t>(mono[i] * l);
            stereo[2 * i + 1] = static_cast<int16_t>(mono[i] * r);
        }
        return SDL_PutAudioStreamData(stream.get(), stereo.data(), sizeof(stereo));
    }

  private:
    bool input;
    std::unique_ptr<SDL_AudioStream, decltype(&SDL_DestroyAudioStream)> stream{nullptr,
                                                                               SDL_DestroyAudioStream};
};
} // namespace

void rpc::bindAudio(sol::state& lua) {
    auto audio = lua.create_named_table("audio", "error", &SDL_GetError, "driver", &SDL_GetCurrentAudioDriver,
                                        "permission", &microphonePermission);
    audio.new_usertype<Stream>("Stream", sol::no_constructor, "ready", &Stream::ready, "read", &Stream::read,
                               "write", &Stream::write, "writeStereo", &Stream::writeStereo, "clear",
                               &Stream::clear, "close", &Stream::close, "queued", &Stream::queued, "pause",
                               &Stream::pause);
    audio.new_usertype<Binaural>("Binaural", sol::no_constructor, "render", &Binaural::render);
    audio.new_usertype<Tone>("Tone", sol::no_constructor, "render", &Tone::render);
    audio.set_function("binaural", &Binaural::open);
    audio.set_function("tone", [] { return std::make_unique<Tone>(); });
    audio.set_function("microphone", [] { return std::make_unique<Stream>(true); });
    audio.set_function("speaker", [] { return std::make_unique<Stream>(false); });
}
