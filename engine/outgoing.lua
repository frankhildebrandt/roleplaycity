local Bounds = require("engine.bounds")
local Delta = require("engine.delta")
local Corrections = require("engine.corrections")
-- The last check before a person goes out to everybody in sight. One bad value would otherwise cost all of them the
-- whole snapshot and after five seconds the connection.
local Outgoing = {}
local round = Delta.quantize

local function tell(p, field, value)
    Corrections.tell(p, "player " .. p.id, field, value)
end

local function clamp(value, low, high)
    return math.max(low, math.min(high, value))
end

-- Mend the person instead of the copy, since the surroundings, the doors and the profile depend on the same values.
local function mend(p, edge)
    local last = p.sent
    for _, key in ipairs({"x", "z"}) do
        local value = p[key]
        if not (math.abs(round(value)) <= edge) then
            tell(p, key, value)
            p[key] = Bounds.finite(value) and clamp(value, -edge / 1000, edge / 1000) or last[key] or 0
        end
    end
    if not (math.abs(round(p.yaw)) <= Bounds.yaw) then
        tell(p, "yaw", p.yaw)
        p.yaw = Bounds.finite(p.yaw) and Bounds.heading(p.yaw) or 0
    end
    local speed = round(p.speed)
    if not (speed >= 0 and speed <= Bounds.speed) then
        tell(p, "speed", p.speed)
        p.speed = Bounds.finite(p.speed) and clamp(p.speed, 0, Bounds.speed / 1000) or 0
    end
end

-- Encode the state and read it back whenever it has changed. A refused one goes out without its bad fields.
local function encode(p, game)
    local sent = p.sent
    local intact, extra = pcall(game.state.encode, p.state)
    if intact and extra == sent.extra then return extra end
    local valid, state = false, nil
    if intact then valid, state = Bounds.read(game, extra, sent.state) end
    if not valid then
        extra = game.state.mend(p.state, sent.state, function(field, value) tell(p, field, value) end)
        valid, state = Bounds.read(game, extra, sent.state)
        assert(valid, "No valid state left")
    end
    sent.extra, sent.state = extra, state
    return extra
end

-- The fields of a row in a snapshot: the state, the place, the heading and the speed.
function Outgoing.row(p, game)
    local sent = p.sent
    if not sent then
        sent = {}
        p.sent = sent
    end
    local extra = game.state and encode(p, game) or "-"
    local edge = Bounds.edge(game.layout)
    local x, z, yaw, speed = round(p.x), round(p.z), round(p.yaw), round(p.speed)
    if not Bounds.pose(x, z, yaw, speed, edge) then
        mend(p, edge)
        x, z, yaw, speed = round(p.x), round(p.z), round(p.yaw), round(p.speed)
    end
    sent.x, sent.z = p.x, p.z
    return extra, x, z, yaw, speed
end

return Outgoing
