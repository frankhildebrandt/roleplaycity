local Acts = require("games.linden.activities")
local State = require("games.linden.state")
local Look = require("games.linden.character.look")
local Emotes = require("games.linden.character.animation.emotes")
local Performance = require("games.linden.character.animation.performance")

-- The first gesture travels as the legacy wave without an extra posture field. Hold each network
-- snapshot for several display frames, including one missing packet during the descent.
local function snapshots(id, rate)
    local player = {state = {look = Look.encode(Look.neutral()), mode = 1}}
    assert(Acts.play(player, id == 1 and "wave" or "emote:" .. id))
    local act, state = Performance.new()
    for frame = 0, rate * 2 do
        if frame > 0 then Acts.tick(player, 1 / rate) end
        if frame % (rate / 15) == 0 and frame ~= rate * 5 / 3 then
            state = assert(State.decode(State.encode(player.state)))
            if frame < 2 * rate then
                assert((state.emote or 1) == id)
                assert(math.abs(state.wave + frame / rate - 2) <= 0.00051)
            end
        end
        act:update(state, nil, nil, frame == 0 and 1 or 1 / rate, 1)
        if frame < 2 * rate then
            local elapsed = frame / rate + (Emotes[id].sustain and 2 or 0)
            assert(act.emote == Emotes[id] and math.abs(act.time - elapsed) < 0.001)
        end
        if frame == rate * 9 / 5 then
            local join = Performance.new()
            join:update({wave = 0.20, emote = id}, nil, nil, 1, 1)
            assert(math.abs(join.weight - act.weight) < 1e-5 and math.abs(join.pitch - act.pitch) < 1e-5)
        end
    end
    if Emotes[id].sustain then
        assert(act.weight == 1 and state.wave == 2 and act.time > 1.99)
        assert(Acts.play(player, "emote:" .. id))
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
    if id == 1 or id == 9 or id == 13 then
        assert(act.time > 1.25 and act.weight == 1 and act.fade == 0)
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

for id in ipairs(Emotes) do
    for _, rate in ipairs({30, 60, 120}) do snapshots(id, rate) end
    repeatGesture(id)
end
