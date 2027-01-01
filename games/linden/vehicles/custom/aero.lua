local Kit = require("games.linden.vehicles.custom.kit")
local Spoiler = require("games.linden.vehicles.custom.spoiler")
local Tailpipe = require("games.linden.vehicles.custom.tailpipe")
local Wing = require("games.linden.vehicles.custom.wing")
local flare = require("games.linden.vehicles.custom.flare")
local mounts = require("games.linden.vehicles.custom.mounts")
local Aero = {}

-- The edge of a hatchback lies as high as its roof.
local function spoiler(g, spec, mount, choice, level, tint)
    local hatch = mount.edge[1][2] > 0.8*spec.height
    if choice == 1 then return Spoiler.lip(g, mount, level) end
    if choice == 2 then return Spoiler.duck(g, mount, level, tint, hatch) end
    if choice == 3 then return (hatch and Spoiler.visor or Wing.bow)(g, mount, level, tint) end
    Wing.race(g, mount, level, tint, hatch, choice == 5)
end

local function flares(g, spec, mount, level, tint)
    local sill
    for _, p in ipairs(mount.skirt) do sill = sill or p.gap and p[2] end
    flare(g, mount.arch[1], -spec.axle, spec.radius, sill, level, tint)
    flare(g, mount.arch[2], spec.axle, spec.radius, sill, level, tint)
end

-- Add the visible parts of the workshop to a finished body. Distant cars only keep their spoiler.
function Aero.build(g, spec, kind, level, fit, tint)
    local mount = mounts[kind]
    if not mount or fit.spoiler + fit.kit + fit.exhaust == 0 then return end
    local first = g:triangles()
    if fit.spoiler > 0 then spoiler(g, spec, mount, fit.spoiler, level, tint) end
    if level < 2 then
        if fit.kit > 0 then Kit.build(g, mount, fit.kit, level, tint) end
        if fit.kit == 2 then flares(g, spec, mount, level, tint) end
        if fit.exhaust > 0 and level == 0 then Tailpipe.build(g, mount, fit.exhaust) end
    end
    if g:triangles() > first then g:smooth(36, first) end
end

return Aero
