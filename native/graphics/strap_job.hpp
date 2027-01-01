#pragma once
#include "strap_bed.hpp"
#include "worker.hpp"
#include <chrono>

namespace rpc {
// Lays one pair of straps onto a finished bed without holding up the frame. The first fitting of the mesh starts the
// work, a second one picks up the result.
class StrapJob {
    using Points = std::pair<std::vector<float>, std::vector<float>>;
    std::shared_future<Points> result;

  public:
    bool started() const { return result.valid(); }
    bool ready() const { return started() && result.wait_for(std::chrono::seconds(0)) == std::future_status::ready; }
    const Points& points() const { return result.get(); }

    void start(std::shared_ptr<const StrapBed> bed, Points points, Points neutral, std::vector<float> uv) {
        static Worker<Points> worker;
        result = worker.submit(Worker<Points>::Task([bed = std::move(bed), points = std::move(points),
                                                     neutral = std::move(neutral), uv = std::move(uv)]() mutable {
            bed->settle(points.first, points.second, neutral.first, neutral.second, uv);
            return std::move(points);
        }));
    }
};
} // namespace rpc
