local Protocol = require("engine.protocol")
local Crowd = require("tests.sync.crowd")
local elapsed = clock.now

-- Measure server encoding for all seats. In the boundary case each client also has a different delay.
local function probe(group)
    local sim = Crowd.new(group)
    local samples, sent, bytes = {}, 0, 0
    local function collect(data)
        sent, bytes = sent + 1, bytes + #data
        assert(#data <= 1200, "Oversized state packet")
    end
    collectgarbage("collect")
    collectgarbage("collect")
    local initial = collectgarbage("count")
    local total = 0
    local interval = Protocol.interval or 3
    for tick = 0, 659, interval do
        Crowd.step(sim, tick)
        local begin = elapsed()
        local rows = Protocol.rows(sim)
        for _, p in ipairs(sim.players) do
            local lag = group == "edge" and 2 + p.id % 4 or 2
            local ref = tick - lag * interval
            if ref >= 0 then p.snapshots:ack(Protocol.receipt and ref or "A " .. ref) end
            p.snapshots:encode(sim, p, rows, collect)
        end
        local cost = (elapsed() - begin) * 1000
        if tick < 60 then
            bytes, sent = 0, 0
        else
            samples[#samples + 1] = cost
            total = total + cost
        end
    end
    table.sort(samples)
    collectgarbage("collect")
    local heap = (collectgarbage("count") - initial) / 1024
    local n = #samples
    assert(bytes > 0 and sent > 0 and sim.count == 128)
    print(("fanout %s players=%d ticks=%d step=%d sent=%d bytes=%d per_sec=%.2f " ..
           "mean=%.3f p95=%.3f max=%.3f lua_mib=%.2f"):format(
        group, sim.count, n, interval, sent, bytes, total / 10, total / n,
        samples[math.ceil(0.95 * n)], samples[n], heap))
end

for _, group in ipairs({"idle", "spread", "mixed", "dense", "edge"}) do probe(group) end
