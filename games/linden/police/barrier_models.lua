-- The barriers of the police as meshes. The origin lies on the ground in the middle, the face points along Z.
local Materials = require("games.linden.scenery.materials")
local Barriers = require("games.linden.police.barriers")
local Models = {}
local zinc, rubber, orange = Materials.iron + 0xa4adb0, 0x24282b, Materials.wear + 0xe2571f
local white, red, lamp = Materials.lacquer + 0xf1f0ea, Materials.lacquer + 0xb8281f, Materials.signal + 0xffa21c
local range = 140

local function cone(g)
    g:box(0, 0.018, 0, 0.38, 0.036, 0.38, rubber)
    local rings = {{0.036, 0.134, orange}, {0.27, 0.096, white}, {0.40, 0.075, orange}, {0.50, 0.059, white}, {0.60, 0.043, orange},
                   {0.72, 0.024}}
    for i = 1, #rings - 1 do
        local a, b = rings[i], rings[i + 1]
        g:tube(0, a[1], 0, 0, b[1], 0, a[2], b[2], 18, a[3])
    end
    g:tube(0, 0.72, 0, 0, 0.721, 0, 0.024, 0.002, 18, rubber)
end

local function rail(g, x0, y0, x1, y1, radius)
    g:tube(x0, y0, 0, x1, y1, 0, radius, radius, 10, zinc)
end

-- A crowd barrier: a frame of zinc tube with thin bars on two flat feet.
local function fence(g)
    local w, low, high = 1.08, 0.17, 1.08
    rail(g, -w, low, w, low, 0.016)
    rail(g, -w, high, w, high, 0.019)
    for side = -1, 1, 2 do
        rail(g, side * w, 0.03, side * w, high, 0.019)
        g:tube(side * 0.86, 0.022, -0.25, side * 0.86, 0.022, 0.25, 0.016, 0.016, 8, zinc)
        rail(g, side * 0.86, 0.022, side * 0.86, low, 0.016)
    end
    for i = -8, 8 do rail(g, i * 0.12, low, i * 0.12, high, 0.0075) end
end

-- A striped beam on two legs, with a lamp at each end.
local function block(g)
    local w = 1.30
    for side = -1, 1, 2 do
        g:box(side * 0.98, 0.03, 0, 0.09, 0.06, 0.44, rubber)
        g:box(side * 0.98, 0.50, 0, 0.045, 0.90, 0.045, zinc)
        g:tube(side * 1.18, 0.955, 0, side * 1.18, 1.05, 0, 0.055, 0.050, 14, lamp)
    end
    for _, y in ipairs({0.83, 0.47}) do
        for i = 0, 9 do g:box(-w + 0.13 + i * 0.26, y, 0, 0.26, 0.20, 0.028, i % 2 == 0 and red or white) end
    end
end

local builders, meshes = {cone, fence, block}, {}

local function mesh(kind)
    if not meshes[kind] then
        meshes[kind] = Geometry.new()
        builders[kind](meshes[kind])
        meshes[kind]:upload()
    end
    return meshes[kind]
end

function Models.draw(renderer, world, eye)
    if not world.barriers then return end
    for _, item in pairs(world.barriers.list) do
        if (item.x - eye.x)^2 + (item.z - eye.z)^2 < range^2
            and renderer:visible(item.x, item.y + 0.5, item.z, 1.5) then
            renderer:draw(mesh(item.kind), item.x, item.y, item.z, item.yaw, 0, 0)
        end
    end
end

assert(#builders == #Barriers)
return Models
