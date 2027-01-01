local Hub = require("games.linden.vehicles.custom.hub")
local Spokes = require("games.linden.vehicles.custom.spokes")
local lacquer = 0x3d000000
local chrome, steel, carbon = lacquer+0xe9e8e2, lacquer+0x7d8c93, lacquer+0x23323c
local Pressed = {}

-- The face of a steel rim rises from the bolts to a ring and falls back to the well.
local function bowl(tip)
    return function(r)
        local low, from, to = 0.15, 0.2, 0.36
        if r > to then low, from, to = 0.11, tip, to end
        local t = math.max(0, math.min(1, (r-from)/(to-from)))
        return low + (0.25-low)*t*t*(3-2*t)
    end
end

-- A rim of pressed steel with a hole in each sector. "cover" adds the middle with its bolts.
function Pressed.rim(hole, cover)
    hole.inner = hole.inner or 0.36
    return function(w, a, i, count)
        local depth = bowl(w.tip)
        Spokes.sector(w, a, count, hole, depth, w.paint)
        if i > 1 then return end
        local edge = hole.inner
        w:turn(24, {{depth(edge),edge+0.001}, {depth(0.28),0.28,w.paint}, {depth(0.2),0.2,w.paint}, {depth(0.2),0,w.paint}})
        cover(w)
    end
end

function Pressed.bolted(w)
    w:nuts(5, 0.15, 0.025, 0.15, 0.028, steel)
    w:turn(16, {{0.14,0.1}, {0.205,0.088,carbon}, {0.216,0.06,carbon}, {0.216,0,carbon}})
end

function Pressed.domed(w)
    w:turn(28, {{0.20,0.40}, {0.245,0.39,chrome}, {0.262,0.33,chrome}, {0.266,0.28,w.paint}, {0.285,0.16,chrome}, {0.292,0,chrome}})
end

function Pressed.flanged(w)
    Hub.flange(w, 0.155, 0.33, w.paint, carbon)
end

return Pressed
