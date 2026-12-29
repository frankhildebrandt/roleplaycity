-- Panes hang in the windows of houses and nowhere else, and those of vehicles face the street.
local openings = require("games.linden.scenery.openings")
local Windows = require("games.linden.scenery.windows")
local Materials = require("games.linden.scenery.materials")
local houses = require("games.linden.placements.eingangstueren")
local kinds = require("games.linden.vehicles.catalog")

local function box(x, y, z, w, h, d, yaw)
    return {x = x, y = y, z = z, w = w, h = h, d = d, yaw = yaw or 0}
end

-- A front with a window from 0.9 to 2.1 m and a doorway, a plain back and a hatch in a wall within the house.
local function hut(quarter)
    local boxes = {
        box(-2.75, 1.5, 0, 0.5, 3, 0.3), box(-0.5, 1.5, 0, 1, 3, 0.3), box(2.25, 1.5, 0, 1.5, 3, 0.3),
        box(-1.75, 0.45, 0, 1.5, 0.9, 0.3), box(-1.75, 2.55, 0, 1.5, 0.9, 0.3), box(0.75, 2.5, 0, 1.5, 1, 0.3),
        box(0, 1.5, -8, 6, 3, 0.3),
        box(-2, 1.5, -4, 2, 3, 0.2), box(1.5, 1.5, -4, 3, 3, 0.2),
        box(-0.5, 0.45, -4, 1, 0.9, 0.2), box(-0.5, 2.55, -4, 1, 0.9, 0.2),
    }
    if quarter then
        for _, b in ipairs(boxes) do b.x, b.z, b.yaw = b.z, -b.x, math.pi / 2 end
    end
    return boxes
end

local function close(a, b) return math.abs(a - b) < 0.003 end
for _, quarter in ipairs({false, true}) do
    local found = openings(hut(quarter))
    assert(#found == 1, "The hut has one window, not " .. #found)
    local pane = found[1]
    assert(pane.turned == quarter and close(pane.w, 1.5) and close(pane.h, 1.2) and close(pane.y, 1.5))
    assert(close(quarter and pane.z or pane.x, quarter and 1.75 or -1.75), "The pane hangs beside its window")
end

-- No pane may block a doorway or leave the house. Upper storeys have no entrance.
local glazed, total = 0, 0
local storeys = {}
for id in pairs(require("games.linden.scenery.panes_by_hand")) do storeys[id] = false end
for id, door in pairs(houses) do storeys[id] = door end
for id, door in pairs(storeys) do
    local shape = require("assets.objects." .. id .. ".manifest")
    local b = shape.bounds
    local panes = Windows.panes({id = id, colliders = shape.colliders})
    for _, pane in ipairs(panes) do
        assert(math.abs(pane.x - b.x) < b.w / 2 and math.abs(pane.z - b.z) < b.d / 2 and pane.y + pane.h / 2 < b.h,
               id .. " has a pane outside")
        local along = pane.turned and 0 or pane.w / 2
        local blocks = door and not door.yaw and not pane.turned and math.abs(pane.z - (door.z or 0)) < 0.4
            and math.abs(pane.x - (door.x or 0)) < along + door.w / 2 - 0.05 and pane.y - pane.h / 2 < door.h - 0.05
        assert(not blocks, id .. " has a pane in its doorway")
    end
    glazed, total = glazed + (#panes > 0 and 1 or 0), total + #panes
end
assert(glazed >= 40 and total > 290, ("Only %d houses with %d panes"):format(glazed, total))

-- Measure the opaque span at eye level across both leaves of each Ironhook doorway.
local function doorPanels()
    local Doors = require("games.linden.scenery.doors")
    local terminal = {entrances = {}}
    require("games.linden.klint.airport.terminal").register(terminal)
    local function none() end
    local probe = {draw = none, tube = none, upload = none}
    function probe:box(x, y, z, w, h, d, color)
        if z ~= 0 or math.abs(y - 1.6) >= h/2 then return end
        if color - color % 0x1000000 == Materials.pane then
            self.glazed = true
        else
            self.span = self.span + w
        end
    end

    local api, seen = Geometry, {}
    Geometry = {new = function() return probe end}
    for _, door in pairs(terminal.entrances) do
        if not door.panel then
            probe.span, probe.glazed = 0, false
            Doors.draw(probe, Doors.new(), door, {open = {}})
            if door.style == "privacy" then
                assert(not probe.glazed and probe.span >= door.w, "Gap in washroom door " .. door.id)
                seen[door.cubicle and "stall" or "entrance"] = true
            else
                assert(probe.glazed, "Missing glazing on " .. door.style)
                seen.clear = true
            end
        end
    end
    Geometry = api
    assert(seen.stall and seen.entrance and seen.clear)
end
doorPanels()

-- Collect the clear faces of a body. Their normals point away from the cabin.
local function glass(spec, level)
    local faces, g = {}, {}
    local function none() end
    function g:triangle(ax, ay, az, bx, by, bz, cx, cy, cz, color)
        if color - color % 0x1000000 ~= Materials.pane then return end
        local ux, uy, uz, vx, vy, vz = bx - ax, by - ay, bz - az, cx - ax, cy - ay, cz - az
        faces[#faces + 1] = {
            x = (ax + bx + cx) / 3, y = (ay + by + cy) / 3, z = (az + bz + cz) / 3,
            nx = uy * vz - uz * vy, nz = ux * vy - uy * vx,
        }
    end
    g.box, g.tube, g.oval = none, none, none
    if spec.build then spec.build(g, level) else require("games.linden.vehicles.body")(g, 1, level) end
    return faces
end

for _, spec in ipairs(kinds) do
    if not spec.cycle then
        local name = spec.name or "Kutter"
        local faces = glass(spec, 0)
        assert(#faces >= 2 and #glass(spec, 1) >= 2, name .. " has no windscreen")
        assert(#glass(spec, 2) == 0, name .. " still blends its glass far away")
        for _, face in ipairs(faces) do
            local out = face.nx * face.x + face.nz * (face.z - spec.seatZ)
            assert(out > 0, name .. " has a pane between the driver and the street")
        end
    end
end
print(("Glazing: %d panes in %d houses, vehicle glass faces outwards"):format(total, glazed))
