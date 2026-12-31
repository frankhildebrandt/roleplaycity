#pragma once

#include <string>
#include <vector>

// Names in a file, one in each line.
namespace rpc::world::lines {
inline std::string join(const std::vector<std::string>& names) {
    std::string text;
    for (const auto& name : names) text += name + '\n';
    return text;
}

inline std::vector<std::string> split(const std::string& text) {
    std::vector<std::string> names;
    for (std::size_t from = 0, to; (to = text.find('\n', from)) != std::string::npos; from = to + 1)
        names.push_back(text.substr(from, to - from));
    return names;
}
} // namespace rpc::world::lines
