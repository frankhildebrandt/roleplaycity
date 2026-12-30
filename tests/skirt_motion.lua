local Hem = require("games.linden.character.skirt_motion")
local limits = require("games.linden.character.look").limits
local abs = math.abs

-- Compare the same walk, pivot and sudden stop at different update rates.
local function cycle(slot, cut, hz, border)
    local pose = {root = {shift = {}}, frame = {}, gait = {}, seated = 0}
    local hem, batch = Hem.new(7, slot, cut, border), {writes = 0}
    function batch:drape(index, side, trail, twist)
        if index == border then
            assert(self.side == side and self.trail == trail and self.twist == twist)
            self.border = (self.border or 0) + 1
            return
        end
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
    assert(batch.border == (border and batch.writes))
    return {walk, twist, stop}
end

-- Skirts, dresses and the swim dress with its separate border share the same springs.
for slot, range in pairs({skirt = {2, limits.skirt}, dress = {2, limits.dress}, swim = {11, 11}}) do
    for cut = range[1], range[2] do
        local border = slot == "swim" and 8 or nil
        local slow, fast = cycle(slot, cut, 30, border), cycle(slot, cut, 120, border)
        for i = 1, #slow do assert(abs(slow[i] - fast[i]) < 0.009) end
    end
end
local function sway(slot, cut) return abs(cycle(slot, cut, 60)[1]) end
assert(sway("skirt", 22) > 2 * sway("skirt", 23))
assert(sway("skirt", 22) > sway("skirt", 24) and sway("skirt", 24) > sway("skirt", 23))
assert(sway("skirt", 7) > sway("skirt", 12) and sway("skirt", 12) > sway("skirt", 10))
assert(sway("dress", 15) > sway("dress", 3) and sway("dress", 15) == sway("skirt", 7))

-- A sideways or backwards step must pull loose fabric opposite the travel, then carry it past rest.
local function strafe(hz, x, z, skirt)
    local hem = Hem.new(skirt and 7, skirt and "skirt", 10, nil, {2, 4})
    local pose = {root = {shift = {turn = 0}}, frame = {phase = 0}, gait = {move = 0}, seated = 0}
    local batch = {}
    function batch:drape(index, side, trail)
        self[index] = side * x + trail * z
    end
    for frame = 0, hz + hz / 10 do
        local speed = frame <= hz and 3.25 or 0
        local step = speed / hz
        local shift = pose.root.shift
        shift.travel, shift.x, shift.z = step, x * step, z * step
        pose.time = frame / hz
        hem:update(batch, pose, speed)
        assert(batch[2] == batch[4])
        if frame == hz then
            assert(batch[2] < -0.015)
            if skirt then assert(math.abs(batch[7] - batch[2] * 0.35) < 1e-8) end
        end
    end
    assert(batch[2] > 0.04)
    return batch[2]
end

for _, axis in ipairs({{1, 0}, {-1, 0}, {0, 1}, {0.6, -0.8}}) do
    local slow = strafe(30, axis[1], axis[2])
    assert(abs(slow - strafe(120, axis[1], axis[2], true)) < 0.001)
end
