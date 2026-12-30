#include "panels.hpp"

namespace rpc::cloth {
// Bisect only mutually longest edges. Propagate requests towards larger neighbours before splitting.
void Panels::refine() {

    auto longest = [&](const Face& f) {
        std::pair<long, Edge> best{-1, 0};
        for (int i = 0; i < 3; i++) {
            const double span = (vertices[f[i]].point - vertices[f[(i + 1) % 3]].point).length();
            best = max(best, std::pair{std::lround(span * 1e7), f.edge(i)});
        }
        return best.second;
    };
    std::vector<size_t> work;
    std::vector<bool> wanted(faces.size());
    for (size_t row = 0; row < faces.size(); ++row) {
        auto& f = faces[row];
        double near = min({abs(vertices[f[0]].field), abs(vertices[f[1]].field), abs(vertices[f[2]].field)});
        double limit = square(max(.016, near / 600));
        for (int i = 0; i < 3; i++) {
            auto side = vertices[f[i]].point - vertices[f[(i + 1) % 3]].point;
            if (side.dot(side) > limit) {
                wanted[row] = true;
                work.push_back(row);
                break;
            }
        }
    }
    if (work.empty()) return;
    std::vector<int> head(vertices.size(), -1), next(3 * faces.size());
    for (size_t i = 0; i < faces.size(); i++)
        for (int j = 0; j < 3; j++) {
            auto& first = head[faces[i][j]];
            next[3 * i + j] = first;
            first = int(3 * i + j);
        }
    std::vector<Edge> edges;
    for (size_t n = 0; n < work.size(); ++n) {
        auto i = work[n];
        auto e = longest(faces[i]);
        for (int k = head[e >> 16]; k >= 0; k = next[k]) {
            size_t other = k / 3;
            if (other == i) continue;
            auto& f = faces[other];
            if (f.edge(k % 3) != e && f.edge((k + 2) % 3) != e) continue;
            if (longest(f) == e)
                edges.push_back(e);
            else if (!wanted[other]) {
                wanted[other] = true;
                work.push_back(other);
            }
            break;
        }
    }
    split(edges, {});
}

// Remove isolated fans at a torn neckline, retaining the largest connected patch.
void Panels::tidy() {
    for (;;) {
        std::vector<std::vector<size_t>> around(vertices.size());
        for (size_t i = 0; i < faces.size(); ++i)
            if (faces[i].role >= 0)
                for (auto c : faces[i].c)
                    around[c.id].push_back(i);
        bool changed = false;
        for (size_t i = 0; i < around.size(); ++i) {
            auto& rows = around[i];
            if (rows.size() < 2) continue;
            std::vector<size_t> keep;
            while (!rows.empty()) {
                std::vector<size_t> fan{rows.back()};
                rows.pop_back();
                for (size_t j = 0; j < fan.size(); ++j)
                    for (auto c : faces[fan[j]].c)
                        if (c.id != i)
                            std::erase_if(rows, [&](size_t k) {
                                for (auto d : faces[k].c)
                                    if (d.id == c.id) {
                                        fan.push_back(k);
                                        return true;
                                    }
                                return false;
                            });
                if (fan.size() > keep.size()) fan.swap(keep);
                for (auto row : fan) {
                    faces[row].role = Skin;
                    changed = true;
                }
            }
        }
        if (!changed) return;
    }
}
} // namespace rpc::cloth
