#pragma once
#include <enet/enet.h>

#include <chrono>
#include <condition_variable>
#include <mutex>
#include <thread>

namespace rpc {
// Keeps the way through launcher and gateway open while the client thread is busy loading. The launcher ends a game it
// has heard nothing for after 45 seconds, and only datagrams from the server count. The gateway therefore returns a
// single byte to its sender. ENet drops anything that short on both ends.
class Beacon {
    std::mutex mutex;
    std::condition_variable signal;
    bool done{};
    std::thread thread;

  public:
    Beacon(ENetSocket socket, ENetAddress target)
        : thread([this, socket, target] {
              char byte{};
              ENetBuffer buffer{};
              buffer.data = &byte;
              buffer.dataLength = sizeof byte;
              std::unique_lock lock(mutex);
              do
                  enet_socket_send(socket, &target, &buffer, 1);
              while (!signal.wait_for(lock, std::chrono::seconds(5), [this] { return done; }));
          }) {}
    ~Beacon() {
        {
            std::lock_guard lock(mutex);
            done = true;
        }
        signal.notify_one();
        thread.join();
    }
};
} // namespace rpc
