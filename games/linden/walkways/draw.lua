local Plan = require("games.linden.walkways.plan")
local structure = require("games.linden.walkways.structure")
local Kit = require("games.linden.scenery.buildings.kit")
local Materials = require("games.linden.scenery.materials")
local sheet = require("games.linden.scenery.traces.paint").sheet
local Edges = require("games.linden.walkways.edges")
local Rail = require("games.linden.walkways.railing")
local Fittings = require("games.linden.walkways.fittings")
local Gear = require("games.linden.walkways.gear")
local Draw = {}
local boards = Materials.palette(Materials.planks, {0xa47c55, 0xab8259, 0xa78461, 0x997756})
local concrete = Materials.concrete + 0x918b7f
local damp = Materials.concrete + 0x66685b
local timber = {
    timber = true, frame = Materials.planks + 0x593e32, trim = 0xe9dcba, paint = 0x28655c,
    cap = Materials.planks + 0xb47844, mark = 0xd95337, floor = boards[2], ladder = 0x375d59,
}
local steel = {
    frame = 0x273c47, trim = 0x456372, paint = 0xad5036, cap = 0xe5a731,
    mark = 0xf1ba45, floor = Materials.concrete + 0x798684, ladder = 0x526d7a,
}

-- Leave the sheltered boards intact. On the exposed run the neighbours and bearer hide three faces.
local function plank(k, x, y, z, w, d, i, count, bay)
    local color = boards[1 + (i*37 + math.floor(i/3))%4]
    local sheltered = math.abs(z + 1.5*bay) <= bay/2 + 0.36
    if sheltered or i == 1 or i == count then
        k:box(x, y - 0.03, z, w, 0.06, d, color)
    else
        sheet(k, x, y, z, w, d, color)
        for side = -1, 1, 2 do k:panel(x + side*w/2, y - 0.03, z, d, 0.06, color, true) end
    end
    if not sheltered then Edges.grain(k, x, y + 0.002, z - d/2 + 0.007, w, i) end
end

-- Dark joints part the sawn planks or the bolted steel floor panels.
local function platform(k, p, x, y, z, w, h, d, bay)
    if k.detail > 0 then return k:box(x, y, z, w, h, d, p.floor) end
    local count = math.ceil(d/(p.timber and 0.225 or 1.26))
    local span, top = d/count, y + h/2
    k:box(x, y - 0.03, z, w, h - 0.06, d, p.frame)
    for i = 1, count do
        local v = z - d/2 + (i - 0.5)*span
        if p.timber then
            plank(k, x, top, v, w, span, i, count, bay)
        else
            k:box(x, top - 0.03, v, w, 0.06, span, p.floor)
            for s = -1, 1, 2 do
                sheet(k, x + s*(w/2 - 0.19), top + 0.0045, v, 0.056, span - 0.06, p.mark)
            end
        end
        if i > 1 then k:joint(x, top + 0.002, v - span/2, w, 0.01, 0.7) end
    end
    for s = -1, 1, 2 do
        k:box(s*w/2, y - 0.055, z, 0.072, h, d, p.frame)
        k:box(s*w/2, y - 0.16, z, 0.14, 0.036, d, p.trim)
    end
end

local function tread(k, p, x, y, z, w, h, d)
    k:box(x, y, z, w, h - 0.004, d - 0.004, p.frame)
    if k.detail > 1 then return end
    k:box(x, y + h/2 - 0.027, z, w, 0.054, d - 0.01, p.floor)
    Edges.nosing(k, p, x, y + h/2 - 0.015, z - d/2 + 0.015, w, math.floor(-z/Plan.tread))
end

-- Neighbouring faces meet at the same damp line on each corner.
local function dampHeight(x, z)
    return 0.075 + math.floor(x*9 + z*5)%7 * 0.017
end

local function dampFace(k, low, x1, z1, x2, z2)
    local high = low + dampHeight(x2, z2)
    k:tri(x1, low, z1, x2, low, z2, x2, high, z2, damp)
    k:tri(x1, low, z1, x2, high, z2, x1, low + dampHeight(x1, z1), z1, damp)
end

-- Rising damp follows the four faces of each concrete foot, below the steel guards.
local function footing(k, _, x, y, z, w, h, d)
    k:box(x, y, z, w, h, d, concrete)
    if k.detail > 0 then return end
    local low = y - h/2
    local left, right = x - w/2 - 0.002, x + w/2 + 0.002
    local back, front = z - d/2 - 0.002, z + d/2 + 0.002
    dampFace(k, low, left, front, right, front)
    dampFace(k, low, right, front, right, back)
    dampFace(k, low, right, back, left, back)
    dampFace(k, low, left, back, left, front)
end

-- Both exits meet inset paving, with the older brick edging only at the fishing harbour.
local function apron(k, site, z, depth)
    local half = site.half + 0.46
    k:box(0, -0.039, z, 2*half, 0.098, depth, concrete)
    if k.detail > 0 then return end
    for side = -1, 1, 2 do
        k:box(side*(half - 0.12), 0.007, z, 0.22, 0.023, depth, site.timber and 0x925141 or 0x656963)
    end
end

function Draw.tile(g, cell, detail)
    local site = cell.walkway
    if not site then return end
    local p = site.timber and timber or steel
    local k = Kit.new(g, {x = site.x - cell.x, y = 0, z = site.z - cell.z, facing = site.facing}, detail)
    local surfaces = {pier = p.frame, post = p.paint, beam = p.frame, stake = p.paint, sill = p.mark}
    local build = {base = footing, step = tread, rail = Rail.side,
        ["end"] = Rail.endGuard, board = Fittings.board, roof = Fittings.shelter,
        net = Gear.net, pipes = Gear.pipes, riser = Gear.riser}
    structure(site, function(kind, x, y, z, w, h, d, rise, side)
        if kind == "deck" or kind == "landing" then return platform(k, p, x, y, z, w, h, d, site.bay) end
        if kind == "ladder" then return Rail.ladder(k, p, site) end
        if kind == "stile" then return Rail.stile(k, p, x, z, w, h, d) end
        if kind == "grip" then return k:tube(x, y, z - d/2, x, y, z + d/2, 0.029, 0.029, 8, p.mark) end
        local part = build[kind]
        if part then return part(k, p, x, y, z, w, h, d, rise, side) end
        k:box(x, y, z, w, h, d, surfaces[kind])
    end)
    Fittings.outfit(k, p, site)
    apron(k, site, -site.length - 1.22, 3.28)
    apron(k, site, 0.85, 3.45)
end

function Draw.label(fonts, cell)
    local site = cell.walkway
    if not site then return end
    local board = site.board
    local x, z = Plan.point(site, board.x, board.z - 0.102)
    fonts.bold:sign(site.sign, x, board.y, z, site.timber and 0.202 or 0.243, site.yaw + math.pi, 0xffe6b3, 0.032)
end

function Draw.lights(renderer, cell, power)
    local site = cell.walkway
    if not site or power <= 0 then return end
    Fittings.lamps(site, function(u, y, v, pendant)
        local x, z = Plan.point(site, u, pendant and v or v - 0.52)
        renderer:light(x, y - 0.20, z, pendant and 4.5 or 6.4, 0xffbf78, (pendant and 0.67 or 1.05)*power, true)
    end)
end

return Draw
