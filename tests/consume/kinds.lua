-- Every article that somebody can use up has a movement of its kind, and everybody else gets to know about it.
local Goods = require("games.linden.economy.goods")
local Servings = require("games.linden.consume.servings")
local State = require("games.linden.state")
local Look = require("games.linden.character.look")
local clock = require("games.linden.consume.clock")
local kinds = require("games.linden.consume.kinds")

local function close(a, b) return math.abs(a - b) < 1e-9 end

local limits = {bottle = {8, 12}, cup = {5, 8}, straw = {8, 12}, snack = {8, 12.5}, plate = {12, 18}, smoke = {40, 90},
                salve = {3, 6}, patch = {3, 6}, drops = {3, 6}, pill = {2, 4}}
local swallowed = {spark = true, tide = true, tablets = true, antibiotic = true, windstille = true}
for _, good in ipairs(Goods) do
    if good.food or good.drink or good.seconds or good.care then
        local meal = kinds(good.id)
        local name, limit = meal.kind.name, limits[meal.kind.name]
        assert(name ~= "pill" or swallowed[good.id], good.id .. " has no kind")
        assert(meal.seconds >= limit[1] and meal.seconds <= limit[2], good.id .. " takes " .. meal.seconds .. " s")
        assert(Servings.of(good.id).hand ~= "Pill" or name == "pill", good.id .. " looks like a tablet")
        assert((name ~= "plate") == (Servings.of(good.id).other == nil or name == "salve"), good.id)
        local near, left = clock(meal, 0)
        assert(near == 0 and left == 1)
        local _, last, drained, _, taken = clock(meal, meal.seconds)
        assert(close(last, 1 / meal.times) and drained == 1 and taken and clock(meal, meal.seconds) < 0.01, good.id)
    end
end
assert(kinds("nothing of this name").kind.name == "pill")

-- Nobody drinks through a cap or takes a slice out of a closed box.
for _, id in ipairs({"water", "beer", "spirit"}) do assert(Servings.of(id).hand ~= id, id .. " stays closed") end
for _, id in ipairs({"moewenrot", "sturmflut", "deichgruen", "leuchtfeuer"}) do
    assert(Servings.of(id).other ~= id, id .. " stays closed")
end
for name, good in pairs(Servings.goods) do
    assert(good.form or good.model and io.open(good.model, "rb") or name == "Salve", name .. " cannot be drawn")
end

-- The meal stands at the end of the state, next to everything else that can go on at the same time.
local look = Look.encode(Look.neutral())
for _, fields in ipairs({{}, {sitting = true, pose = 4}, {influence = 2, gear = {left = "suitcase", back = "pack"}},
                         {car = 3, seat = 2, sitting = true}, {device = 1}, {walk = 3, gear = {right = "water"}}}) do
    for _, good in ipairs(Goods) do
        if not good.rank then
            local state = {look = look, mode = 1, wave = 0, consume = good.id, consumeAge = math.floor(kinds(good.id).seconds),
                           consumeLeft = good.index % 2 == 0 or nil}
            for key, value in pairs(fields) do state[key] = value end
            local data = State.encode(state)
            local found = assert(State.decode(data), data)
            assert(found.consume == good.id and found.consumeLeft == state.consumeLeft and found.consumeAge == state.consumeAge)
            assert(State.encode(found) == data)
            for key, value in pairs(fields) do assert(key == "gear" or found[key] == value, key) end
            local stop = State.encode(setmetatable({consume = false}, {__index = state}))
            assert(data:sub(1, #stop) == stop and #data == #stop + 8)
            for cut = 1, 7 do
                local broken = State.decode(data:sub(1, -1 - cut))
                assert(not broken or not broken.consume)
            end
        end
    end
end
