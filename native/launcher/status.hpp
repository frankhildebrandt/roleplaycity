#pragma once

#include <string>
#include <string_view>

namespace launcher {
enum class Phase { login, auth, download, ready, playing, error, exit };

struct Status {
    Phase phase = Phase::auth;
    float progress = 0;
    std::string message = "Verbindung wird vorbereitet …";
    bool read(std::string_view line);
    const char* action() const;
};

class Channel {
  public:
    bool poll(Status& status);
    static bool send(std::string_view command);

  private:
    std::string pending;
};
} // namespace launcher
