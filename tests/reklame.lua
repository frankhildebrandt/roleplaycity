local Buildings = require("games.linden.scenery.buildings")
local City = require("games.linden.scenery.city")
local stores = require("games.linden.brands.stores")
local stock = require("games.linden.scenery.buildings.coastline.stock")
local abs = math.abs

-- Exercise the same sign pass as the client, without allocating a GPU sheet.
local face, logos, ads = {}, {}, {}
local fonts = {bold=face, serif=face, sheets={emblems=logos, posters=ads}}
local names, marks, posters, used = 0, 0, 0, {}
local title

function face:width(text, size, spacing)
    return #text*size*0.81 + (#text-1)*spacing
end

function face:sign(text, x, y, z, size)
    assert(text == title and y > 0 and size > 0)
    names = names+1
end

function logos:sign(id, x, y, z, w, h, yaw)
    assert(stores[title].tile == id and id >= 1 and id <= 16)
    assert(w == h and w > 0 and y-h/2 >= 2.55)
    assert(not used[id] or used[id] == title)
    marks, used[id] = marks+1, title
end

function ads:sign(id, x, y, z, w, h, yaw)
    local bookings = {WERFTTOR=4, ["KAI 2"]=8}
    assert(id == bookings[title] and y > h/2 and abs(3*h-2*w) < 0.001)
    posters = posters+1
end

for _, area in ipairs({"neighbours", "rows"}) do
    for _, lot in ipairs(require("games.linden.island." .. area)) do
        if lot.kind == "frontage" or lot.kind == "terrace" then
            title = lot.name
            local before, count = names, marks
            local b = setmetatable({y=0}, {__index=lot})
            Buildings.label(fonts,b,b.x,b.z)
            assert(names-before == (title and title ~= "" and 1 or 0))
            assert(marks-count == (stores[title] and 2 or 0))
        end
    end
end
assert(names == 236 and marks == 42)

local fixtures = require("games.linden.scenery.city.fixtures")
require("games.linden.scenery.city.plan")(function(kind, x, z, degrees, name)
    title = name
    if not stores[title] and kind ~= "shelter" then return end
    local item = {x=x, y=0, z=z, kind=kind, model=fixtures[kind], title=title, yaw=math.rad(degrees or 0)}
    local before, count = names, marks
    City.label(fonts, {city={item}})
    assert(names-before == 1 and marks-count == (stores[title] and 1 or 0))
end)

assert(marks == 47 and posters == 2)
for i = 1,16 do
    local name = assert(used[i], i)
    local brand = stores[name]
    assert(brand.paint ~= brand.accent and stock[name] == i and fonts[brand.face])
end
