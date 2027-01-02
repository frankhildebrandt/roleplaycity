local plaque = require("games.linden.vehicles.makers.plaque")
-- Who built each model, in garage order. Cycles carry no sign of a car maker.
local Makers = {
    "lindenkai", "reetwerft", "sielwerk", "sielwerk", "kliffwerk", "riffwerft", "sielwerk", "boddengut", "duenensprung",
    "sielwerk", "reetwerft", [16] = "kliffwerk", [17] = "boddengut",
    [18] = "tordalk", [19] = "tordalk", [20] = "tordalk",
}

-- Put the sign on the body at each of the places in "signs": x, y, z, half its width and how far it leans back.
function Makers.fit(g, kind, spec)
    for _, place in ipairs(spec.signs or {}) do
        local x, y, z, size, lean = unpack(place)
        local out, c, s = z < 0 and -1 or 1, math.cos(lean or 0), math.sin(lean or 0)
        local function point(p)
            return x + out*p[1], y + c*p[2] + s*p[3], z + out*(c*p[3] - s*p[2])
        end
        plaque(Makers[kind], size, function(a, b, d, colour)
            local ax, ay, az = point(a)
            local bx, by, bz = point(b)
            local dx, dy, dz = point(d)
            g:triangle(ax,ay,az, bx,by,bz, dx,dy,dz, colour)
        end)
    end
end

-- Put the sign on the middle of a factory wheel, "x" tyre radii out from its centre.
function Makers.cap(w, kind, x, size)
    local function point(p) return {x+p[3], p[2], -p[1]} end
    plaque(Makers[kind], size, function(a, b, c, colour) w:triangle(point(a), point(b), point(c), colour) end)
end

return Makers
