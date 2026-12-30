local Zones = require("games.linden.vehicles.damage.zones")
local Crush = {}

-- The dents one zone leaves at a share of its full depth: where they sit, how far they reach and the way they push.
-- An off-centre blow is harder on one corner. The bonnet buckles up while the nose folds in.
local shapes = {
    [Zones.front] = function(s, a, side)
        local w, l, h = s.halfWidth, s.halfLength, math.min(s.height, 2)
        return {side * 0.45 * w, 0.42 * h, -l, 1.5 * w, 0.62 * h, 0.55 + 0.6 * a, 0.04 * side * a, -0.05 * a, 0.52 * a},
            {side * 0.15 * w, 0.6 * h, -0.72 * l, 0.95 * w, 0.24 * h, 0.55, 0, 0.17 * a, 0.03 * a}
    end,
    [Zones.rear] = function(s, a, side)
        local w, l, h = s.halfWidth, s.halfLength, math.min(s.height, 2)
        return {side * 0.45 * w, 0.44 * h, l, 1.5 * w, 0.62 * h, 0.5 + 0.55 * a, 0.03 * side * a, 0.03 * a, -0.46 * a},
            {side * 0.15 * w, 0.6 * h, 0.78 * l, 0.95 * w, 0.24 * h, 0.5, 0, 0.12 * a, 0}
    end,
    [Zones.left] = function(s, a, side)
        return {-s.halfWidth, 0.42 * math.min(s.height, 2), side * 0.18 * s.halfLength, 0.55, 0.75, 1.15, 0.3 * a, -0.02 * a, 0}
    end,
    [Zones.right] = function(s, a, side)
        return {s.halfWidth, 0.42 * math.min(s.height, 2), side * 0.18 * s.halfLength, 0.55, 0.75, 1.15, -0.3 * a, -0.02 * a, 0}
    end,
    [Zones.roof] = function(s, a, side)
        return {side * 0.4 * s.halfWidth, s.height, 0.05 * s.halfLength, 1.3 * s.halfWidth, 0.42 * s.height, 0.62 * s.halfLength,
                -0.05 * side * a, -0.27 * a, 0.05 * a}
    end,
}

-- Five steps per zone are enough to see and spare a new mesh for every scratch.
function Crush.stage(dents)
    local key = 0
    for i, zone in ipairs(Zones.all) do key = key + math.ceil(Zones.read(dents, zone) / 3) * 8^(i-1) end
    return key
end

-- Fold a finished body, or a loose part on one side of it. Every car has its own weaker side.
function Crush.apply(g, spec, dents, id, only)
    local side = (id or 1) % 2 == 0 and 1 or -1
    for _, zone in ipairs(Zones.all) do
        local steps = math.ceil(Zones.read(dents, zone) / 3)
        if steps > 0 and (not only or only == zone) then
            for _, dent in ipairs({shapes[zone](spec, steps / 5, side)}) do g:crumple(unpack(dent)) end
        end
    end
end

return Crush
