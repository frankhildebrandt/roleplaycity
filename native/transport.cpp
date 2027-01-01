#include "modules.hpp"
#include "sync/audience.hpp"

#include <enet/enet.h>
#include <sol/sol.hpp>

#include <memory>
#include <optional>
#include <stdexcept>
#include <string>
#include <tuple>

namespace {
constexpr int channels = 3;
// Cold scenery uploads can hold the client thread through several ENet retries.
// Movement expires independently after 15 simulation ticks.
constexpr enet_uint32 retryMinimumMs = 8000;
constexpr enet_uint32 retryMaximumMs = 12000;
constexpr size_t maxPacketBytes = 16 * 1024;
using Event = std::tuple<std::string, int, int, std::string>;
// Bytes and datagrams sent, the same received, then round trip and its mean deviation in milliseconds.
using Traffic = std::tuple<uint32_t, uint32_t, uint32_t, uint32_t, std::optional<uint32_t>, std::optional<uint32_t>>;

class Transport {
  public:
    Transport(const std::string& ip, uint16_t port, size_t capacity, bool listen) {
        ENetAddress address{};
        address.port = port;
        if (enet_address_set_host_ip(&address, ip.c_str()) != 0) {
            throw std::invalid_argument("Expected an IPv4 address");
        }
        host.reset(enet_host_create(listen ? &address : nullptr, capacity, channels, 0, 0));
        if (!host) {
            throw std::runtime_error("Cannot open UDP endpoint on " + ip + ":" + std::to_string(port));
        }
        host->maximumPacketSize = maxPacketBytes;
        host->maximumWaitingData = 256 * 1024;
        if (!listen && !enet_host_connect(host.get(), &address, channels, 0)) {
            throw std::runtime_error("ENet connection failed");
        }
    }

    Event poll(uint32_t timeout) {
        ENetEvent event{};
        const int result = enet_host_service(host.get(), &event, timeout);
        if (result < 0) {
            throw std::runtime_error("ENet service failed");
        }
        if (result == 0) return {};
        const int id = static_cast<int>(event.peer - host->peers) + 1;
        switch (event.type) {
        case ENET_EVENT_TYPE_CONNECT:
            enet_peer_timeout(event.peer, 16, retryMinimumMs, retryMaximumMs);
            return {"connect", id, 0, ""};
        case ENET_EVENT_TYPE_DISCONNECT:
            return {"disconnect", id, 0, ""};
        case ENET_EVENT_TYPE_RECEIVE: {
            std::unique_ptr<ENetPacket, decltype(&enet_packet_destroy)> packet(event.packet,
                                                                               enet_packet_destroy);
            return {"data", id, event.channelID,
                    std::string(reinterpret_cast<const char*>(packet->data), packet->dataLength)};
        }
        default:
            return {};
        }
    }

    bool send(int id, int channel, bool reliable, std::string_view bytes) {
        auto* peer = connected(id);
        if (!peer || channel < 0 || channel >= channels || bytes.empty() || bytes.size() > maxPacketBytes) {
            return false;
        }
        auto* packet =
            enet_packet_create(bytes.data(), bytes.size(), reliable ? ENET_PACKET_FLAG_RELIABLE : 0);
        if (!packet) return false;
        if (enet_peer_send(peer, static_cast<enet_uint8>(channel), packet) != 0) {
            enet_packet_destroy(packet);
            return false;
        }
        return true;
    }

    void disconnect(int id) {
        if (auto* peer = connected(id)) enet_peer_disconnect_now(peer, 0);
    }

    void flush() { enet_host_flush(host.get()); }
    uint16_t port() const {
        ENetAddress local{};
        if (enet_socket_get_address(host->socket, &local) != 0) return 0;
        return local.port;
    }

    // Expose only the endpoint used to correlate the local gateway's admission record.
    std::optional<uint16_t> loopbackPort(int id) const {
        const auto* peer = connected(id);
        if (!peer || ENET_NET_TO_HOST_32(peer->address.host) != 0x7f000001) return std::nullopt;
        return peer->address.port;
    }

    // The totals cover the whole host and wrap at 32 bits. The round trip is missing until the first acknowledgement.
    Traffic traffic(int id) const {
        const auto* peer = connected(id);
        const bool measured = peer && peer->lastReceiveTime != 0;
        return {host->totalSentData,
                host->totalSentPackets,
                host->totalReceivedData,
                host->totalReceivedPackets,
                measured ? std::optional(peer->roundTripTime) : std::nullopt,
                measured ? std::optional(peer->roundTripTimeVariance) : std::nullopt};
    }

  private:
    ENetPeer* connected(int id) const {
        if (id < 1 || static_cast<size_t>(id) > host->peerCount) return nullptr;
        auto* peer = &host->peers[id - 1];
        return peer->state == ENET_PEER_STATE_CONNECTED ? peer : nullptr;
    }
    std::unique_ptr<ENetHost, decltype(&enet_host_destroy)> host{nullptr, enet_host_destroy};
};
} // namespace

void rpc::bindTransport(sol::state& lua) {
    auto net = lua.create_named_table("net");
    net.new_usertype<Audience>("Audience", sol::constructors<Audience()>(), "add", &Audience::add,
                                "at", &Audience::at, "encode", &Audience::encode);
    net.new_usertype<Transport>("Host", sol::no_constructor, "send", &Transport::send, "poll",
                                &Transport::poll, "flush", &Transport::flush, "disconnect",
                                &Transport::disconnect, "port", &Transport::port, "loopbackPort",
                                &Transport::loopbackPort, "traffic", &Transport::traffic);
    net.set_function("listen", [](const std::string& ip, uint16_t port, int capacity) {
        return std::make_unique<Transport>(ip, port, capacity, true);
    });
    net.set_function("connect", [](const std::string& ip, uint16_t port) {
        return std::make_unique<Transport>(ip, port, 1, false);
    });
}
