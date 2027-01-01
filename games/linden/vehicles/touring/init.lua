local Panels = require("games.linden.vehicles.touring.panels")
local body = require("games.linden.vehicles.touring.body")
local cabin = require("games.linden.vehicles.touring.cabin")
local interior = require("games.linden.vehicles.touring.interior")
local trim = require("games.linden.vehicles.touring.trim")
local lamps = require("games.linden.vehicles.touring.lamps")
local distant = require("games.linden.vehicles.touring.distant")

-- Keep the plate, lens, door and roof mounts on the same planes as the sheet metal.
local function model(s)
    s.frontZ, s.rearZ = -s.halfLength+0.035, s.halfLength-0.035
    s.lightZ, s.tailZ = s.frontZ-0.016, s.rearZ+0.016
    s.indicators = {
        {(s.lightX+s.width)/2+0.02, s.lightY-0.009, s.lightZ-0.003, s.width-s.lightX-0.176, 0.034},
        {(s.tailX+s.width)/2-0.0485, s.tailY-0.052, s.tailZ+0.003, s.width-s.tailX-0.185, 0.028},
    }
    s.signs = {{0, s.lightY, s.frontZ-0.013, 0.085}, {0, s.tailY, s.rearZ+0.012, 0.085}}
    s.third = s.estate and {s.roofY-0.107, s.hatch+0.063, 0.41, 0.022}
        or s.sport and {s.roofY-0.113, s.hatch+0.163, 0.417, 0.025}
        or {s.waist+0.042, s.screen-0.078, 0.41, 0.022}
    s.cowl, s.sill = s.seatZ-0.95, s.seatY+0.942
    s.arch, s.ridge = s.radius+0.086, 2*s.radius+0.116
    s.footwell = s.axle-s.radius-0.045
    s.floorY = s.seatY+0.1945
    s.stripeX, s.stripeY, s.stripeZ = s.width, s.radius+0.206, 0
    s.stripeLength = 2*(s.axle-s.arch-0.045)

    function s.build(g, level, paint, accent)
        local p = Panels.new(g, s, level, paint, accent)
        if level == 2 then return distant(p) end
        body(p)
        cabin(p)
        interior(p)
        trim.build(p)
        lamps(p)
    end

    function s.decal(g, level, color)
        if level < 2 then trim.stripe(Panels.new(g, s, level), color) end
    end

    return s
end

return {
    compact = model({
        name = "Reetwerft Luv S", category = "Kleinwagen", sport = true, smooth = 34,
        paint = 0xff5d29, accent = 0x222e39, upholstery = 0x4e5e68,
        halfWidth = 1.02, halfLength = 1.96, height = 1.55, width = 0.87,
        axle = 1.24, track = 0.754, radius = 0.32,
        seatX = -0.39, seatY = -0.025, seatZ = 0.185,
        plateY = 0.426, lightX = 0.566, lightY = 0.612, tailX = 0.578, tailY = 0.748,
        screen = 1.676, waist = 1.035, pillar = 0.492, quarter = 1.254,
        roofY = 1.536, roofZ = 0.438, header = -0.251, hatch = 1.237,
    }),
    sedan = model({
        name = "Sielwerk Vesper", category = "Limousine", smooth = 38,
        paint = 0x36538c, accent = 0xd6c6a9, upholstery = 0xa56646,
        halfWidth = 1.08, halfLength = 2.39, height = 1.54, width = 0.923,
        axle = 1.435, track = 0.803, radius = 0.347,
        seatX = -0.425, seatY = -0.035, seatZ = 0.015,
        plateY = 0.445, lightX = 0.631, lightY = 0.657, tailX = 0.614, tailY = 0.757,
        screen = 1.762, waist = 0.991, pillar = 0.288, quarter = 1.32,
        roofY = 1.528, roofZ = 0.262, header = -0.365, hatch = 1.028,
    }),
    wagon = model({
        name = "Sielwerk Förde", category = "Kombi", estate = true, smooth = 26,
        paint = 0x35867a, accent = 0xd8d4c0, upholstery = 0x847664,
        halfWidth = 1.10, halfLength = 2.49, height = 1.70, width = 0.948,
        axle = 1.48, track = 0.824, radius = 0.36,
        seatX = -0.435, seatY = 0.045, seatZ = -0.014,
        plateY = 0.485, lightX = 0.639, lightY = 0.679, tailX = 0.667, tailY = 0.795,
        screen = 2.259, waist = 1.058, pillar = 0.25, quarter = 1.937,
        roofY = 1.624, roofZ = 0.57, header = -0.423, hatch = 2.029,
    }),
}
