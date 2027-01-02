local Game = require("games.linden")
local World = require("engine.world")
local Stock = require("games.linden.klint.homes.stock")
local Storeys = require("games.linden.klint.homes.storeys")

-- Every door, lock, switch and piece of street furniture on both islands is one replicated number. Two owners of the
-- same one would open, lock and break together.
local world, owners, clashes, count = World.new(Game.layout), {}, {}, 0
Game.prepare(world)

-- A storey can be furnished again in between, so the place tells whether it is still the same owner.
local function claim(number, item)
    local place = ("%d, %.2f, %.2f"):format(item.floor or 0, item.x, item.z)
    if not owners[number] then count = count + 1 end
    if (owners[number] or place) ~= place then
        clashes[#clashes + 1] = ("%.0f at %s and %s"):format(number, owners[number], place)
    end
    owners[number] = place
end

local function door(item)
    for _, key in ipairs({"id", "lockId", "brokenId", "switchId"}) do
        if item[key] then claim(item[key], item) end
    end
end

local function island(left, back, right, front)
    for i = left, right do
        for j = back, front do
            local cell = world.grid:get(i, j)
            for _, item in ipairs(cell.doors) do door(item) end
            for _, item in ipairs(cell.brittle or {}) do claim(item.id, item) end
            for _, item in ipairs(cell.switches or {}) do claim(item.id, item) end
        end
        world.grid.cache = {}
    end
end

local function storeys()
    for _, building in ipairs(Stock.all()) do
        for number in pairs(building.plans) do
            for _, item in ipairs(Storeys.get(world.objects, building, number).doors) do door(item) end
        end
    end
end

-- Cars and movable furniture each have numbers of their own.
local function movable(list)
    local seen = {}
    for _, item in ipairs(list) do
        assert(not seen[item.id], "Duplicate object " .. item.id)
        seen[item.id] = true
    end
    assert(#list > 0)
end

island(-90, -90, 90, 90)
island(-12, 229, 46, 292)
storeys()
movable(world.vehicles.list)
movable(world.dynamic.list)
assert(count > 5000)
assert(#clashes == 0, "Shared numbers:\n" .. table.concat(clashes, "\n"))
