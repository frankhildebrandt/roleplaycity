local Plan = require("games.linden.walkways.plan")
local Frame = require("games.linden.scenery.coast.frame")
local Materials = require("games.linden.scenery.materials")
local Kit = require("games.linden.scenery.buildings.kit")
local Fittings = {}
local iron, cream, tile = 0x263e42, 0xf0e3c2, Materials.roof + 0xad4f34

-- A brass sprat on a spindle above the ridge.
local function vane(k)
    local brass = 0xd59b48
    k:tube(0, 1.04, 0, 0, 1.82, 0, 0.036, 0.029, 6, iron)
    k:tube(-0.49, 1.32, 0, 0.49, 1.32, 0, 0.018, 0.018, 5, brass)
    k:tube(0.42, 1.32, 0, 0.61, 1.32, 0, 0.072, 0, 4, brass)
    for s = -1, 1, 2 do
        local v = s*0.034
        k:tri(-0.38, 1.59, v, 0.05, 1.59-s*0.15, v, 0.41, 1.59, v, brass)
        k:tri(-0.38, 1.59, v, 0.41, 1.59, v, 0.05, 1.59+s*0.15, v, brass)
        k:tri(-0.27, 1.59, v, -0.55, 1.59+s*0.18, v, -0.55, 1.59-s*0.18, v, brass)
        k:box(0.23, 1.63, v, 0.046, 0.046, 0.02, iron)
    end
end

-- A small shelter on the seaward span. The high tie beam keeps the sightline to the quay.
function Fittings.shelter(k, p, x, y, z, w, h, d)
    local roof = Kit.new(k.g, {x = k.b.x, y = y - h/2 + 0.295, z = k.b.z + z, facing = 1}, k.detail)
    roof:gable(0, 0, w, d, 0, 1.05, p.frame, tile)
    roof:box(0, 1.05, 0, 0.15, 0.10, d + 0.06, tile)
    if k.detail < 2 then
        vane(Kit.new(k.g, {x = roof.b.x, y = roof.b.y, z = roof.b.z - d/2 + 0.28, facing = 1}, k.detail))
        roof:box(0, -0.20, 0, w + 0.01, 0.036, d + 0.01, Materials.planks + 0xb78256)
        for i = -3, 3 do
            roof:box(0, -0.245, (d-0.18)*i/6, w-0.04, 0.078, 0.11, p.frame)
        end
    end
    for s = -1, 1, 2 do
        roof:box(0, -0.17, s*(d/2 - 0.36), w - 0.38, 0.23, 0.15, p.paint)
        roof:box(s*(w/2 - 0.04), -0.055, 0, 0.12, 0.19, d + 0.09, cream)
        if k.detail <= 1 then
            for endZ = -1, 1, 2 do
                local edge = endZ*(d/2 + 0.024)
                roof:tube(0, 1.06, edge, s*w/2, -0.024, edge, 0.09, 0.09, 4, cream)
                local v = endZ*(d/2 - 0.36)
                roof:tube(s*(w/2 - 0.34), -0.83, v, s*(w/2 - 1), -0.1, v, 0.09, 0.09, 4, p.paint)
            end
        end
    end
    if k.detail > 0 then return end
    for endZ = -1, 1, 2 do
        local v = endZ*(d/2 + 0.03)
        roof:box(0, 0.42, v, 0.11, 1.02, 0.11, cream)
        for i = -4, 4 do
            local top = 0.94 - math.abs(i)*0.18
            roof:box(i*0.35, top/2, v, 0.32, top, 0.044, p.paint)
        end
        roof:box(0, 0.43, v + endZ*0.06, 0.35, 0.35, 0.04, cream, math.pi/4)
    end
end

function Fittings.board(k, p, x, y, z, w, h, d)
    k:box(x, y, z, w, h, d, p.trim)
    if k.detail > 1 then return end
    k:box(x, y, z - 0.073, w - 0.058, h - 0.057, 0.04, p.frame)
    k:box(x, y + 0.303, z, w + 0.07, 0.073, 0.22, p.cap)
    for s = -1, 1, 2 do
        k:box(x + s*0.80, y + 0.38, z, 0.165, 0.046, 0.165, p.frame)
        if k.detail == 0 then
            for t = -1, 1, 2 do
                k:box(x + s*0.90, y + t*0.18, z - 0.096, 0.032, 0.032, 0.018, cream)
            end
        end
    end
end

-- The two harbours share a casting for their shielded work lamps.
local function lamp(k, p, x, y, z)
    k:box(x, y - 0.75, z, 0.077, 1.50, 0.077, p.frame)
    k:tube(x, y, z, x, y + 0.18, z - 0.27, 0.048, 0.042, 6, p.frame)
    k:tube(x, y + 0.18, z - 0.27, x, y + 0.15, z - 0.52, 0.042, 0.042, 6, p.frame)
    k:tube(x, y - 0.035, z - 0.52, x, y + 0.16, z - 0.52, 0.23, 0.072, 10, p.paint)
    k:tube(x, y - 0.16, z - 0.52, x, y - 0.04, z - 0.52, 0.09, 0.12, 8, 0x18ffdd9c)
end

function Fittings.lamps(site, draw)
    draw(-site.half, site.height + 2.40, 0)
    draw(-site.half, 2.38, -site.length)
    for i = 1, 3, 2 do draw(0, site.height - 0.49, Plan.pier(site, i), true) end
    if site.timber then draw(0, site.height + 2.57, -1.5*site.bay, true)
    else draw(-site.half, site.height + 2.40, -site.deck/2) end
end

function Fittings.outfit(k, p, site)
    local h = site.height
    if k.detail > 1 then return end
    Fittings.lamps(site, function(x, y, z, pendant)
        if not pendant then return lamp(k, p, x, y, z) end
        k:box(x, y, z, 0.42, 0.084, 0.23, iron)
        k:box(x, y - 0.07, z, 0.34, 0.075, 0.18, 0x18ffdd9c)
    end)
    if site.timber then
        local buoy = Frame.new(k.g, {x = 0, z = 0}, {x = k.b.x, y = h, z = k.b.z, yaw = 0}, k.detail)
        buoy:lifeRing(-1.04, 0.61, 0.15)
    end
    if k.detail > 0 then return end
    for i = 0, 4 do
        local v = Plan.pier(site, i)
        for s = -1, 1, 2 do
            local x = s*(site.half - 0.14)
            if i > 0 then k:tube(x, h - 1.04, v, x, h - 0.24, v + 0.91, 0.095, 0.095, 4, p.frame) end
            if i < 4 then k:tube(x, h - 1.04, v, x, h - 0.24, v - 0.91, 0.095, 0.095, 4, p.frame) end
            if not p.timber then
                k:box(x, 0.71, v, 0.24, 0.56, 0.24, p.mark)
                k:box(x, 0.71, v, 0.245, 0.15, 0.245, iron)
            end
        end
    end
end

return Fittings
