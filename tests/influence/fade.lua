local Catalog = require("games.linden.influence.catalog")
local Influence = require("games.linden.influence")
local vision = require("games.linden.influence.vision")
local step = 1 / 30

local function play(actor, time, seconds, visit)
    for _ = 1, seconds / step do
        time = time + step
        Influence.advance(actor, time)
        visit(actor.influence and actor.influence.weight or 0, time)
    end
    return time
end

-- An effect never jumps, neither at its start and end nor when another one takes over or it comes back.
local actor, last = {state = {}}, 0
local function smooth(weight)
    assert(weight >= 0 and weight <= 1 and math.abs(weight - last) < 0.02, "The effect jumped")
    last = weight
end
local time = play(actor, 5, 1, smooth)
assert(actor.influence == false)
actor.state.influence = 1
time = play(actor, time, Influence.rise + 1, smooth)
assert(last == 1)
actor.state.influence = 5
time = play(actor, time, 2, smooth)
assert(actor.influence.kind == Catalog[1])
time = play(actor, time, 2 + Influence.rise + 1, smooth)
assert(actor.influence.kind == Catalog[5] and last == 1)
actor.state.influence = nil
time = play(actor, time, 5, smooth)
actor.state.influence = 5
time = play(actor, time, 1, smooth)
actor.state.influence = nil
play(actor, time, Influence.fall + 1, smooth)
assert(actor.influence == false and last == 0)
local stranger = {state = {influence = 2}}
Influence.advance(stranger, 9)
assert(stranger.influence.weight == 1, "Someone met in the middle of the effect must show it at once")

-- Nothing is sent to the renderer for a sober player. Calm sight has no motion, and brightness never pulses.
local sent = 0
local renderer = {trance = function(self, picture) sent, self.picture = sent + 1, picture end}
vision(renderer, {influence = false}, 1, {})
assert(sent == 0)
local fixed = {"rim", "mist", "saturation", "red", "green", "blue", "zoom", "fringe", "ripple"}
for _, kind in ipairs(Catalog) do
    local viewer, first, roll = {influence = {kind = kind, weight = 1}}, nil, nil
    for i = 0, 60 * 30 do
        vision(renderer, viewer, 40 + i / 60, {calm = false})
        local now = {}
        for k, v in pairs(renderer.picture) do now[k] = v end
        first = first or now
        for _, name in ipairs(fixed) do assert(now[name] == first[name], name .. " pulses") end
        assert(math.abs(now.roll - (roll or now.roll)) < 0.0012, "The picture tilts too fast")
        assert(now.double >= 0 and math.abs(now.roll) <= kind.sight.roll)
        roll = now.roll
        vision(renderer, viewer, 40 + i / 60, {calm = true})
        local calm = renderer.picture
        assert(calm.roll == 0 and calm.double == 0 and calm.ripple == 0 and calm.fringe == 0 and calm.zoom == 1)
    end
end
