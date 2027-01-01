local Kit = require("games.linden.scenery.buildings.kit")
local Materials = require("games.linden.scenery.materials")
local facade = require("games.linden.scenery.facade")
local function ignore() end
local mesh = {tube = ignore, oval = ignore, plant = ignore, still = ignore, rooms = 0, framed = 0, plain = 0}

function mesh:box(_, _, _, _, _, _, color)
    assert(not Materials.isPane(color), "Facade glass must use a single outward face")
end

-- Record both halves in the order expected by world.vs, even after a half turn.
function mesh:triangle(x, y, z, u, v, w, a, h, c, color)
    if not Materials.isPane(color) then return end
    local tag = math.floor(color / 0x1000000)
    if tag == 0x15 or tag == 0x16 then
        self.plain = self.plain + 1
        return
    end
    if not self.first then
        assert((tag == 0x19 or tag == 0x1a or tag == 0x0a or tag == 0x0b) and y == v and h > v and u == a and w == c)
        self.first = {x = x, y = y, z = z, u = a, v = h, w = c, color = color}
    else
        local first = self.first
        assert(color == first.color + 0x02000000 and y < v and h == v and a == x and c == z)
        assert(x == first.x and y == first.y and z == first.z and u == first.u and v == first.v and w == first.w)
        local kind = tag < 0x19 and "framed" or "rooms"
        self.first, self[kind] = nil, self[kind] + 1
    end
end

local function check(framed, rooms, plain)
    assert(not mesh.first and mesh.framed == framed and mesh.rooms == rooms and mesh.plain == 2 * plain)
    mesh.framed, mesh.rooms, mesh.plain = 0, 0, 0
end

local lower, upper = Materials.window(Kit.glass)
assert(lower == 0x194b6979 and upper == 0x1b4b6979)
lower, upper = Materials.window(Materials.lit + 0x425968)
assert(lower == 0x1a425968 and upper == 0x1c425968)
lower, upper = Materials.window(Materials.framed(Materials.lit + 0x425968))
assert(lower == 0x0b425968 and upper == 0x0d425968 and Materials.isPane(lower) and Materials.isPane(upper))
lower, upper = Materials.window(Materials.framed(Kit.glass))
assert(lower == 0x0a4b6979 and upper == 0x0c4b6979)

for detail = 0, 3 do
    for s = -1, 1, 2 do
        local b = {x = 0, y = 0, z = 0, facing = s, seed = 12, kind = "block"}
        local kit = Kit.new(mesh, b, detail)
        kit:window(1, 3, 5, 1.65, 1.55, kit.glass)
        kit:window(-1, 3, -5, 1.65, 1.55, kit.glass)
        kit:panel(4, 3, 1, 1.65, 1.55, Materials.lit + 0x4b6979, true)
        kit:panel(-4, 3, 1, 1.65, 1.55, kit.glass, true)
        check(2, detail < 3 and 2 or 0, detail < 3 and 0 or 2)
        kit:door(0, 5, 2.15, 2.9, kit.iron)
        check(0, 0, detail == 0 and 1 or 0)
        b.kind = "frontage"
        kit:panel(0, 1.83, 4, 3.14, 2.466, Materials.lit + 0x385865)
        kit:panel(0, 1.73, 4, 1.06, 1.57, kit.glass)
        kit:panel(0, 2.98, 4, 1.38, 0.30, Materials.lit + 0x385865)
        check(0, detail < 3 and 1 or 0, detail < 3 and 2 or 3)
        b.kind = "object"
        kit:panel(0, 1.73, 4, 1.8, 1.6, kit.glass)
        check(0, 0, 1)
        b.kind = nil
        kit:panel(0, 1.73, 4, 1.8, 1.6, kit.glass)
        check(0, 0, 1)
    end
end

-- The fitted cafe underneath the flats has actual furniture and its own glass.
facade(mesh, {x = 0, index = 2, fitted = true}, {seed = 1}, 0)
check(0, 20, 0)
facade(mesh, {x = 0, index = 2, fitted = true}, {seed = 1}, 2)
check(10, 0, 0)

-- Exercise the actual island layouts, including upper storeys and reversed street fronts.
local Buildings = require("games.linden.scenery.buildings")
for _, plan in ipairs(require("games.linden.island.buildings")) do
    if plan.kind == "house" or plan.kind == "block" or plan.kind == "chalet" then
        local b, last = setmetatable({y = 0}, {__index = plan}), 0
        for detail = 0, 3 do
            Buildings.draw(mesh, b, detail)
            assert(not mesh.first and mesh.framed > 0, "Missing windows on " .. plan.kind)
            if plan.kind == "block" and detail > 0 then
                -- Only the window in the gable stays behind.
                assert(detail == 1 or math.abs(last - mesh.framed) <= (detail == 2 and 1 or 0), "Storeys change in the distance")
                last = mesh.framed
            end
            mesh.framed, mesh.rooms, mesh.plain = 0, 0, 0
        end
    end
end
