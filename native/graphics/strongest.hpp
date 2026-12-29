#pragma once

#include <algorithm>
#include <functional>
#include <iterator>
#include <utility>
#include <vector>

namespace rpc {
// The items that count most for a view, each with the share of it to show. One that is about to lose its place has
// faded out before another one takes it.
template <class Items, class Weight>
auto strongest(const Items& items, size_t limit, Weight weight) {
    std::vector<std::pair<float, typename Items::mapped_type>> ranked;
    ranked.reserve(items.size());
    for (const auto& [key, item] : items)
        ranked.emplace_back(weight(item), item);
    std::ranges::sort(ranked, std::greater{}, [](const auto& entry) { return entry.first; });
    const float least = ranked.size() > limit ? ranked[limit].first : 0;
    ranked.resize(std::min(ranked.size(), limit));
    for (auto& [share, item] : ranked)
        share = share > 0 ? 1 - least / share : 0;
    return ranked;
}
} // namespace rpc
