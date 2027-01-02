local Acts = require("games.linden.activities")
local State = require("games.linden.state")
local Look = require("games.linden.character.look")
local Emotes = require("games.linden.character.animation.emotes")
local Performance = require("games.linden.character.animation.performance")
local Poles = require("games.linden.poles")

-- Seconds a figure dances on over a whole countdown of the state.
local function period(id)
    return Emotes[id].period or 2
end

-- The first gesture travels as the legacy wave without an extra posture field. Hold each network
-- snapshot for several display frames, including one missing packet during the descent. Whoever runs cannot hold a gesture.
local function snapshots(id, rate)
    local player = {x = Poles[1].x + 0.5, z = Poles[1].z, speed = Emotes[id].held and 5 or 0, state = {look = Look.encode(Look.neutral()), mode = 1}}
    assert(Acts.play(player, id == 1 and "wave" or "emote:" .. id))
    local act, state = Performance.new()
    local frames, scale = math.floor(rate * period(id) + 0.5), 2 / period(id)
    for frame = 0, frames do
        if frame > 0 then Acts.tick(player, 1 / rate) end
        if frame % (rate / 15) == 0 and frame ~= 5 * rate / 3 then
            state = assert(State.decode(State.encode(player.state)))
            if frame < frames then
                assert((state.emote or 1) == id)
                assert(math.abs(state.wave + scale * frame / rate - 2) <= 0.00051)
            end
        end
        act:update(state, nil, nil, frame == 0 and 1 or 1 / rate, 1)
        if frame < frames then
            local elapsed = frame / rate + (Emotes[id].sustain and period(id) or 0)
            assert(act.emote == Emotes[id] and math.abs(act.time - elapsed) < 0.001 * math.max(1, period(id) / 2))
        end
        if not Emotes[id].sustain and frame == rate * 9 / 5 then
            local join = Performance.new()
            join:update({wave = 0.20, emote = id}, nil, nil, 1, 1)
            assert(math.abs(join.weight - act.weight) < 1e-5 and math.abs(join.pitch - act.pitch) < 1e-5)
        end
    end
    if Emotes[id].sustain then
        assert(act.weight == 1 and act.time > period(id) - 0.01)
        assert(Acts.play(player, "dance:stop"))
        for _ = 1, rate do act:update(player.state, nil, nil, 1 / rate, 1) end
    end
    assert(act.weight == 0 and act.fade == 0 and act.still == 0)
end

-- Extending a loop preserves the beat. Playing it again after expiry starts a new gesture.
local function repeatGesture(id)
    local act, state = Performance.new(), {wave = 0.75, emote = id}
    act:update(state, nil, nil, 1, 1)
    state.wave = 2
    act:update(state, nil, nil, 1 / 60, 1)
    if id == 1 or id == 9 or Emotes[id].sustain then
        assert(act.time > 0.5 and act.weight == 1 and act.fade == 0)
    else
        assert(act.time == 0 and act.fade > 0.95)
    end
    state.wave = 0
    for _ = 1, 36 do act:update(state, nil, nil, 1 / 60, 1) end
    assert(act.weight == 0 and act.fade == 0)
    state.wave = 2
    act:update(state, nil, nil, 1 / 60, 1)
    assert(act.time == 0 and act.weight == 0 and act.fade == 0)
end

-- Raised hands stay up as long as the person stands there and come down in one go.
local function hold(id, rate)
    local player = {speed = 0, state = {look = Look.encode(Look.neutral()), mode = 1}}
    assert(Acts.play(player, "emote:" .. id))
    local act, highest = Performance.new(), 0
    for frame = 1, 8 * rate do
        if frame == 6 * rate then player.speed = 5 end
        Acts.tick(player, 1 / rate)
        act:update(player.state, nil, nil, 1 / rate, 1)
        if frame > 2 * rate and frame < 6 * rate then assert(act.weight == 1 and player.state.emote == id, frame) end
        highest = math.max(highest, act.weight)
    end
    assert(highest == 1 and act.weight == 0 and not player.state.emote)
end

for id, emote in ipairs(Emotes) do
    if emote.held then for _, rate in ipairs({30, 60, 120}) do hold(id, rate) end end
end

-- Nobody starts a link between two dances on its own, see tests/dancing.lua.
for id, emote in ipairs(Emotes) do
    if not emote.once then
        for _, rate in ipairs({30, 60, 120}) do snapshots(id, rate) end
        repeatGesture(id)
    end
end
