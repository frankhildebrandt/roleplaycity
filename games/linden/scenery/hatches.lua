-- The night hatches of the pharmacies: a small counter in the facade. By day a shutter covers it, at night it is rolled
-- up and the lit opening with its drawer shows.
local Frame = require("games.linden.scenery.traces.kit")
local Night = require("games.linden.doors.night")
local Hatches = {}
Hatches.__index = Hatches
local styles = {
    glass = {case = 0x5b3413, slat = 0x7c9f93, metal = 0xb98a3c, stone = 0xd9cfb8, room = 0x01ffdca6, wide = 0.75, lip = 0.04},
    plum = {case = 0x472443, slat = 0x6b4766, metal = 0xf5cb45, stone = 0xe8e2d8, room = 0x01ffe3c0, skirt = true, lip = 0},
}
local low, high, half, deep, reach = 1.0, 1.72, 0.43, 0.22, 70

-- A crescent needs no lettering: this is where the night duty answers.
local function moon(k, y, color, back)
    k:rod(0, y, deep, 0, y, deep+0.012, 0.085, color, 18)
    k:rod(0.045, y+0.02, deep+0.004, 0.045, y+0.02, deep+0.02, 0.073, back, 18)
end

local function build(style, open)
    local g = Geometry.new()
    local k = Frame.new(g, {x = 0, z = 0}, {x = 0, y = 0, z = 0, yaw = 0})
    local s, middle = styles[style], (low + high) / 2
    if s.skirt then k:box(0, (0.38+low)/2, 0.05, 2*half, low-0.38, 0.1, s.case) end
    -- Panels close the rest of a wider window, up to the top of the housing.
    for side = -1, 1, 2 do
        if s.wide then
            k:box(side*(half+s.wide)/2, (low+high+0.22)/2, 0.03, s.wide-half, high+0.22-low, 0.05, s.case)
            k:box(side*(half+s.wide)/2, (low+high+0.22)/2, 0.06, s.wide-half-0.12, high+0.08-low, 0.012, s.slat)
        end
        k:box(side*(half-0.035), middle, deep/2, 0.07, high-low, deep, s.case)
        k:rod(side*0.3, low-0.17, 0.02, side*0.3, low-0.04, deep+0.02, 0.014, s.metal, 6)
    end
    -- The housing of the shutter with the sign of the night duty, and the polished shelf for coins and packages. Both end
    -- flush where a pier stands beside them.
    k:box(0, high+0.11, deep/2, 2*half, 0.22, deep, s.case)
    k:box(0, high+0.225, deep/2+0.02, 2*(half+s.lip), 0.02, deep+0.08, s.metal)
    moon(k, high+0.11, s.metal, s.case)
    k:box(0, low-0.02, deep/2+0.05, 2*(half+s.lip), 0.04, deep+0.14, s.stone)
    -- The bell push beside the opening.
    k:rod(half-0.035, middle, deep, half-0.035, middle, deep+0.012, 0.026, s.metal, 14)
    k:rod(half-0.035, middle, deep+0.01, half-0.035, middle, deep+0.022, 0.013, 0xfff6e2, 12)
    local inner = half - 0.07
    if not open then
        k:box(0, middle, deep-0.075, 2*inner, high-low, 0.012, s.case)
        for i = 0, 11 do
            k:box(0, low+0.03+i*0.06, deep-0.05, 2*inner, 0.054, 0.018, s.slat)
        end
        k:box(0, low+0.016, deep-0.045, 2*inner, 0.03, 0.03, s.metal)
    else
        k:box(0, middle, 0.02, 2*inner, high-low, 0.02, s.room)
        k:box(0, high-0.03, deep-0.05, 2*inner, 0.05, 0.03, s.slat)
        -- Jars on a board behind the opening, and the drawer that passes the packages through.
        k:box(0, low+0.36, 0.06, 2*inner, 0.02, 0.06, s.case)
        for i = -2, 2 do k:post(i*0.14, low+0.37, 0.06, 0.035, i%2 == 0 and 0.15 or 0.11, i%2 == 0 and s.case or s.slat, 0.028, 10) end
        k:box(0, low+0.045, 0.12, 0.42, 0.07, 0.16, s.metal)
        k:box(0, low+0.083, 0.12, 0.37, 0.008, 0.12, 0x3a2b20)
        k:box(0.05, low+0.11, 0.12, 0.13, 0.05, 0.08, 0xfffaf0)
        k:box(0.05, low+0.11, 0.162, 0.13, 0.014, 0.003, s.slat)
    end
    g:upload()
    return g
end

function Hatches.new()
    return setmetatable({meshes = {}}, Hatches)
end

function Hatches:draw(renderer, camera, world)
    for _, shop in ipairs(Night) do
        local hatch, eye = shop.hatch, camera.eye
        local dx, dz = eye.x - hatch.x, eye.z - hatch.z
        if dx*dx + dz*dz < reach*reach and dx*hatch.nx + dz*hatch.nz > 0 then
            local key = hatch.style .. (Night.closed(world, shop) and "open" or "shut")
            self.meshes[key] = self.meshes[key] or build(hatch.style, key:sub(-4) == "open")
            renderer:draw(self.meshes[key], hatch.x, world:height(hatch.x + hatch.nx, hatch.z + hatch.nz), hatch.z, hatch.yaw, 0, 0)
        end
    end
end

return Hatches
