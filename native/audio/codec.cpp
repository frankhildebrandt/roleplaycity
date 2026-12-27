#include "frame.hpp"
#include "modules.hpp"

#include <opus.h>
#include <sol/sol.hpp>

#include <cmath>
#include <memory>
#include <optional>

namespace {
constexpr int maxBytes = 512;

double level(std::string_view pcm) {
    double sum = 0;
    for (double sample : rpc::readFrame(pcm))
        sum += sample * sample;
    return std::sqrt(sum / rpc::frameSamples) / 32768;
}

bool valid(std::string_view frame) {
    return !frame.empty() && frame.size() <= maxBytes &&
           opus_packet_get_nb_samples(reinterpret_cast<const unsigned char*>(frame.data()),
                                      static_cast<int>(frame.size()), rpc::sampleRate) == rpc::frameSamples;
}

class Encoder {
  public:
    Encoder() {
        int error;
        state.reset(opus_encoder_create(rpc::sampleRate, 1, OPUS_APPLICATION_VOIP, &error));
        if (!state) throw std::runtime_error(opus_strerror(error));
        opus_encoder_ctl(state.get(), OPUS_SET_BITRATE(24000));
    }

    std::string encode(std::string_view pcm) {
        const auto samples = rpc::readFrame(pcm);
        std::array<unsigned char, maxBytes> packet{};
        const int size =
            opus_encode(state.get(), samples.data(), samples.size(), packet.data(), packet.size());
        if (size < 0) throw std::runtime_error(opus_strerror(size));
        return {reinterpret_cast<const char*>(packet.data()), static_cast<size_t>(size)};
    }

  private:
    std::unique_ptr<OpusEncoder, decltype(&opus_encoder_destroy)> state{nullptr, opus_encoder_destroy};
};

class Decoder {
  public:
    Decoder() {
        int error;
        state.reset(opus_decoder_create(rpc::sampleRate, 1, &error));
        if (!state) throw std::runtime_error(opus_strerror(error));
    }

    std::optional<std::string> decode(std::string_view packet) {
        if (!valid(packet)) return std::nullopt;
        rpc::Frame pcm;
        const int samples = opus_decode(state.get(), reinterpret_cast<const unsigned char*>(packet.data()),
                                        static_cast<int>(packet.size()), pcm.data(), pcm.size(), 0);
        if (samples != rpc::frameSamples) return std::nullopt;
        return std::string(reinterpret_cast<const char*>(pcm.data()), sizeof(pcm));
    }

  private:
    std::unique_ptr<OpusDecoder, decltype(&opus_decoder_destroy)> state{nullptr, opus_decoder_destroy};
};
} // namespace

void rpc::bindCodec(sol::state& lua) {
    auto opus = lua.create_named_table("opus", "valid", &valid, "samples", frameSamples, "rate", sampleRate);
    opus.set_function("level", &level);
    opus.new_usertype<Encoder>("Encoder", sol::constructors<Encoder()>(), "encode", &Encoder::encode);
    opus.new_usertype<Decoder>("Decoder", sol::constructors<Decoder()>(), "decode", &Decoder::decode);
}
