local Hem = require("games.linden.character.skirt_motion")
local abs = math.abs

-- Compare the same walk, pivot and sudden stop at different update rates.
local function cycle(cut, hz)
    local pose = {root = {shift = {}}, frame = {}, gait = {}, seated = 0}
    local hem, batch = Hem.new(7, cut), {writes = 0}
    function batch:drape(index, side, trail, twist)
        assert(index == 7 and abs(side) < 0.15 and abs(trail) < 0.15 and abs(twist) < 0.6)
        self.side, self.trail, self.twist, self.writes = side, trail, twist, self.writes + 1
    end
    local tick = 0
    local function step(frames, speed, turn)
        for _ = 1, frames do
            tick = tick + 1
            pose.time, pose.root.shift.turn = tick / hz, turn / hz
            pose.gait.move, pose.frame.phase = speed > 0 and 1 or 0, 2 * math.pi * pose.time
            hem:update(batch, pose, speed)
            local writes = batch.writes
            hem:update(batch, pose, speed)
            assert(batch.writes == writes)
        end
    end
    step(hz, 0, 0)
    assert(batch.writes == 0)
    step(hz, 1.55, 0)
    local walk = batch.side
    step(hz, 7.6, 3)
    local twist = batch.twist
    assert(walk < 0 and twist < 0 and batch.trail > 0)
    step(hz / 10, 0, 0)
    local stop = batch.trail
    assert(stop < 0 and batch.twist < 0)
    step(hz, 0, 0)
    assert(abs(batch.trail) < abs(stop) * 0.01 and abs(batch.twist) < abs(twist) * 0.01)
    step(hz, 0, 0)
    assert(batch.side == 0 and batch.trail == 0 and batch.twist == 0)
    step(hz / 2, 0, -20)
    assert(batch.twist > 0)
    tick = tick + hz
    step(1, 0, 0)
    assert(batch.twist == 0)
    step(hz / 2, 1.55, 1)
    pose.seated = 1
    step(1, 0, 0)
    assert(batch.side == 0 and batch.trail == 0 and batch.twist == 0)
    return {walk, twist, stop}
end

for cut = 2, 21 do
    local slow, fast = cycle(cut, 30), cycle(cut, 120)
    for i = 1, #slow do assert(abs(slow[i] - fast[i]) < 0.009) end
end
assert(abs(cycle(7, 60)[1]) > abs(cycle(12, 60)[1]))
assert(abs(cycle(12, 60)[1]) > abs(cycle(10, 60)[1]))
