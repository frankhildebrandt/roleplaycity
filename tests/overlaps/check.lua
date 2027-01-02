-- Small scenes with a known answer, then one real cell of the island.
local Objects = require("engine.world.objects")

local function mesh(draw)
    local g, starts = Geometry.new(), {}
    draw(setmetatable({}, {__index = function(_, name)
        return function(_, ...)
            starts[#starts+1] = g:vertexCount()
            g[name](g, ...)
        end
    end}))
    return scan.mesh(g, starts)
end

local eyes = {{x = 1, y = 1.7, z = 4}, {x = -3, y = 1.7, z = -3}}
local function search(draw, half)
    local scene = ScanScene.new(0, 0)
    scene:add(mesh(draw), 0, 0, 0)
    return scene:search(half or 24, eyes, 20, {})
end
local function near(a, b, gap, what) assert(math.abs(a-b) < (gap or 1e-3), ("%s: %g statt %g"):format(what or "Wert", a, b)) end
local function only(list, kind, what)
    local found
    for _, f in ipairs(list) do
        assert(f.kind == kind, ("%s: unerwartet %s"):format(what, f.kind))
        found = found or f
    end
    return assert(found, what .. " nicht gefunden")
end
local function none(list, what) assert(#list == 0, ("%s: %s gemeldet"):format(what, list[1] and list[1].kind)) end

-- Two slabs share the plane of their tops. They overlap on half a square metre.
local function slabs(lift, color)
    return function(g)
        g:box(0, 0.5, 0, 1, 0.2, 1, 0xff0000)
        g:box(0.5, 0.55+lift, 0, 1, 0.1, 0.8, color)
    end
end
local function planes(list, kind)
    local area, seen = 0, false
    for _, f in ipairs(list) do if f.kind == kind then area, seen = area+f.size, seen or f.seen end end
    return area, seen
end
local area, seen = planes(search(slabs(0, 0x00ff00)), "flicker")
near(area, 0.4, 1e-3, "Gemeinsame Fläche")
assert(seen)
area = planes(search(slabs(0, 0xff0000)), "twin")
near(area, 0.4, 1e-3, "Doppelte Fläche")
assert(planes(search(slabs(0.001, 0x00ff00)), "flicker") == 0, "Ein Millimeter Abstand flimmert nicht")

-- Nobody sees the plane below a lid, nor the backs of two boxes that stand side by side.
local _, covered = planes(search(function(g)
    slabs(0, 0x00ff00)(g)
    g:box(0.25, 0.65, 0, 3, 0.06, 3, 0x0000ff)
    g:box(0.25, 0.3, 0, 3, 0.06, 3, 0x0000ff)
    for side = -1, 1, 2 do
        g:box(0.25+side*1.5, 0.5, 0, 0.06, 0.5, 3, 0x0000ff)
        g:box(0.25, 0.5, side*1.5, 3, 0.5, 0.06, 0x0000ff)
    end
end), "flicker")
assert(not covered, "Verdeckte Flächen zählen nicht als sichtbar")
none(search(function(g)
    g:box(0, 0.5, 0, 1, 1, 1, 0xff0000)
    g:box(1, 0.4, 0, 1, 0.8, 0.7, 0x00ff00)
end), "Zwei Kisten nebeneinander")

-- A path that rises by three degrees dives into the lawn.
local graze = only(search(function(g)
    g:triangle(-4,0,-4, -4,0,4, 4,0,4, 0x448833)
    g:triangle(-4,0,-4, 4,0,4, 4,0,-4, 0x448833)
    g:triangle(-2,-0.1,-1, -2,-0.1,1, 2,0.1,1, 0x999999)
    g:triangle(-2,-0.1,-1, 2,0.1,1, 2,0.1,-1, 0x999999)
end), "graze", "Schleifender Schnitt")
assert(graze.seen)

-- A post stands twelve centimetres deep in the floor. Two crossing beams do not stand on anything.
local function post(x, z)
    return function(g)
        g:box(x, -0.5, z, 4, 1, 4, 0x888888)
        g:box(x, 0.38, z, 0.1, 1, 0.1, 0x553311)
    end
end
local pierce = only(search(post(0, 0)), "pierce", "Pfosten im Boden")
near(pierce.depth, 0.12, 1e-3, "Tiefe")
near(pierce.size, 0.4, 1e-3, "Umfang")
assert(pierce.standing and pierce.seen)
assert(not only(search(function(g)
    g:tube(-1,1,0, 1,1,0, 0.1,0.1, 8, 0x888888)
    g:tube(0,1,-1, 0,1,1, 0.1,0.1, 8, 0x553311)
end), "pierce", "Gekreuzte Rohre").standing)

-- Neighbouring windows share the work without a gap or a double count.
local sum = 0
for _, x in ipairs({24, -24}) do
    for _, f in ipairs(search(post(x, 0), 24)) do sum = sum+f.size end
end
near(sum, 0.4, 1e-3, "Umfang über die Zellgrenze")

-- A model turns the same way as its collision box, far from the centre of the map too.
local place = {x = 3001.25, y = 0, z = 12005.5, yaw = 0.7, scale = 1.5}
place.c, place.s = math.cos(place.yaw)*place.scale, math.sin(place.yaw)*place.scale
local scene, arm = ScanScene.new(3000, 12000), mesh(function(g) g:box(2, 0.5, 0.3, 0.2, 1, 0.2, 0xff0000) end)
scene:add(arm, place.x, place.y, place.z, place.yaw, place.scale)
local box = Objects.volume(place, {x = 2, y = 0.5, z = 0.3, w = 0.2, h = 1, d = 0.2})
scene:add(mesh(function(g) g:box(0, 0, 0, 20, 0.5, 20, 0x00ff00) end), 3000, 0, 12000)
local turned = only(scene:search(24, {}, 20, {}), "pierce", "Gedrehtes Modell")
near(turned:point().x, box.x-3000, 0.16, "Drehung in x")
near(turned:point().z, box.z-12000, 0.16, "Drehung in z")

-- The first visit grows the trees of a cell, later ones copy them. Both number the parts alike.
local Source = require("tests.overlaps.source")
local square = require("engine.world").new(require("games.linden.layout")).grid:get(1, 0)
local grown, copied = Source.tile(square, 0), Source.tile(square, 0)
assert(grown.mesh.parts == copied.mesh.parts and grown.mesh:count() == copied.mesh:count(), "Andere Teile beim zweiten Aufbau")
assert(grown.mesh.parts > 100 and #grown.trace(50) > 1, "Die Herkunft der Teile fehlt")

-- Around the quay the walker reaches the café, stays out of the walls and finds the same places twice.
local Walk, Tour = require("tests.overlaps.walk"), require("tests.overlaps.tour")
local Game = require("games.linden")
local world = Walk.world()
local function tour()
    local views, found = {}, {}
    Walk.explore(world, Walk.routes({"kai"}, 12)[1], views)
    for _, view in ipairs(views) do assert(not world:blocked(view.x, view.z, Game.radius), "Der Rundgang steckt in einer Wand") end
    local totals = Tour.new(world):visit(views, {sicht = 6}, function(entry)
        assert(not found[entry.id], "Stelle doppelt gemeldet")
        found[entry.id] = entry
    end)
    return totals, found
end
local first, places = tour()
local second, again = tour()
assert(first.views > 30 and first.views == second.views and first.cells == second.cells)
for id in pairs(places) do assert(again[id], "Der zweite Rundgang findet weniger") end
for id in pairs(again) do assert(places[id], "Der zweite Rundgang findet mehr") end
local indoors = false
local views = {}
Walk.explore(world, Walk.routes({"kai"}, 12)[1], views)
for _, view in ipairs(views) do indoors = indoors or Game.layout.room(world, view) ~= nil end
assert(indoors, "Der Rundgang kommt nicht durch die Tür des Cafés")
print("PASS overlaps")
