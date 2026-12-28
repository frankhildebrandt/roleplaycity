#pragma once

#include "delta.hpp"

#include <array>
#include <stdexcept>
#include <tuple>
#include <vector>

namespace rpc {
// Immutable once built. A slot list identifies exactly which poses belong to one observer's view.
class Audience {
    struct Person {
        double x, z;
        char slot;
        sync::Pose pose;
    };
    std::array<unsigned char, 256> index{};
    std::vector<Person> people;

    const sync::Pose& pose(unsigned char id) const { return people.at(index[id] - 1).pose; }

  public:
    void add(int slot, double x, double z, int mmX, int mmZ, int yaw, int speed,
             std::string name, std::string extra, std::string full) {
        if (slot < 1 || slot > 255 || index[slot] || extra.size() > 255)
            throw std::invalid_argument("Invalid audience row");
        people.push_back({x, z, static_cast<char>(slot),
                          {mmX, mmZ, yaw, speed, std::move(name), std::move(extra), std::move(full)}});
        index[slot] = static_cast<unsigned char>(people.size());
    }

    // Test the same unrounded positions as the spatial index used for voice and gameplay.
    std::string at(double x, double z, double radius) const {
        std::string slots;
        slots.reserve(people.size());
        for (const auto& person : people) {
            const double dx = person.x - x, dz = person.z - z;
            if (dx * dx + dz * dz <= radius * radius) slots.push_back(person.slot);
        }
        return slots;
    }

    std::tuple<std::string, std::string> encode(std::string_view current, const Audience* base,
                                               std::string_view previous) const {
        std::array<bool, 256> remaining{};
        for (unsigned char slot : previous) remaining[slot] = true;
        std::string rows;
        sync::Delta changes;
        for (unsigned char slot : current) {
            const auto& row = pose(slot);
            if (!base || !remaining[slot] || !changes.append(slot, row, base->pose(slot))) {
                if (!rows.empty()) rows.push_back('\n');
                rows += row.full;
            }
            remaining[slot] = false;
        }
        for (unsigned char slot : previous) {
            if (!remaining[slot]) continue;
            if (!rows.empty()) rows.push_back('\n');
            rows += "R " + std::to_string(slot);
        }
        return {std::move(rows), changes.finish()};
    }
};
} // namespace rpc
