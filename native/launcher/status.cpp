#include "status.hpp"

#include <array>
#include <cmath>
#include <sstream>

namespace launcher {
bool Status::read(std::string_view line) {
    constexpr std::array names{"login", "auth", "download", "ready", "playing", "error", "exit"};
    if (line.ends_with('\r')) line.remove_suffix(1);
    if (line.find('\0') != line.npos) return false;
    const auto first = line.find('\t');
    if (first == line.npos) return false;
    const auto last = line.find('\t', first + 1);
    if (last == line.npos || line.find_first_of("\t\r\n", last + 1) != line.npos) return false;

    const auto field = line.substr(first + 1, last - first - 1);
    if (field.find_first_not_of("0123456789.") != field.npos) return false;
    std::istringstream input{std::string(field)};
    input.imbue(std::locale::classic());
    float percent = 0;
    if (!(input >> percent) || !input.eof() || !std::isfinite(percent) || percent > 100) return false;
    for (size_t i = 0; i < names.size(); ++i) {
        if (names[i] == line.substr(0, first)) {
            phase = static_cast<Phase>(i);
            progress = percent / 100;
            message = line.substr(last + 1);
            return true;
        }
    }
    return false;
}

const char* Status::action() const {
    switch (phase) {
    case Phase::login:
        return "login";
    case Phase::ready:
        return "play";
    case Phase::error:
        return "retry";
    default:
        return nullptr;
    }
}
} // namespace launcher
