local Loft = require("games.linden.vehicles.custom.loft")
local carbon, rubber = 0x3d171e24, 0x1b1f22
local Spoiler = {}

-- Sections run from the metal in front of the edge over the top and back below it, as shares backwards and upwards.
-- They start under the metal, so the part grows out of it on any deck. Strips marked true are rubber.
local lip = {{-0.07,-0.03}, {-0.035,0.004}, {0,0.030}, {0.012,0.034}, {0.014,0.029}, {0.004,0}, {-0.012,-0.03}}
local duck = {{-0.24,-0.05}, {-0.15,-0.004}, {-0.08,0.032}, {-0.02,0.074}, {0.016,0.098}, {0.034,0.118,true},
              {0.047,0.114,true}, {0.040,0.088,true}, {0.03,0.066}, {0.014,0.01}, {-0.012,-0.04}}
local roof = {{-0.16,-0.03}, {-0.07,0.006}, {0.04,0.014}, {0.13,0.008}, {0.20,0.006}, {0.232,0.016}, {0.236,0.006},
              {0.19,-0.020}, {0.09,-0.042}, {0.012,-0.07}, {-0.03,-0.07}}

-- Distant cars only need both ends of the curve.
local function curve(mount, level)
    local edge = mount.edge
    return Loft.frames(level == 2 and {edge[1], edge[#edge]} or edge, -1)
end

-- Towards the corners the part gets lower and shorter and sinks into the metal.
local function grown(g, mount, level, section, scale, fade, tint)
    Loft.sweep(g, curve(mount, level), -1, function(frame)
        local size, rows = scale*(1 - fade*frame.share^4), {}
        for i, p in ipairs(section) do rows[i] = {size*p[1], p[2] > 0 and size*p[2] or p[2], p[3] and rubber or tint} end
        return rows
    end)
end

-- On a hatchback the wing carries on the line of the roof. Its cheeks run down beside the window.
function Spoiler.visor(g, mount, level, tint)
    Loft.sweep(g, curve(mount, level), -1, function(frame)
        local outer, rows = frame.share^6, {}
        for i, p in ipairs(roof) do
            local out, up = p[1], p[2]
            if out > 0.05 then out = out - 0.035*outer end
            if i > 7 then up = up - outer*(0.105 - 0.05*(i-8)/3) end
            rows[i] = {out, up - 0.012*outer, i > 7 and carbon or tint}
        end
        return rows
    end)
end

function Spoiler.lip(g, mount, level)
    grown(g, mount, level, lip, 1, 0.45, carbon)
end

-- It kicks up less at the end of a roof than on a boot. A strip of rubber guards its edge.
function Spoiler.duck(g, mount, level, tint, hatch)
    grown(g, mount, level, duck, hatch and 0.7 or 1, 0.55, tint)
end

return Spoiler
