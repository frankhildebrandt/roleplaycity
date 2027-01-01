local Area = require("games.linden.gestures.area")
local Beds = require("games.linden.rest.beds")
local Game = require("games.linden")
local Look = require("games.linden.character.look")
local Poses = require("games.linden.gestures.poses")
local Postures = require("games.linden.postures")
local World = require("engine.world")

-- The pieces differ in what they carry: a bench on the quay, a bar stool, a bed and a narrow couch.
local function places(world)
    local function seat(model)
        for _, item in ipairs(world.objects.all) do
            for _, one in ipairs(item.shape.id == model and world.grid:at(item.x, item.z).seats or {}) do
                if one.object == item then return {x = one.x, z = one.z, yaw = one.yaw, sitting = true} end
            end
        end
    end
    local function bed(model)
        for _, one in ipairs(Beds.list(world)) do
            if one.item.shape.id == model then return {x = one.x, z = one.z, yaw = one.yaw, bed = one.id} end
        end
    end
    return {stand = {x = 0, z = 0}, bench = seat("bank"), stool = seat("kneipe_barhocker"),
        bed = bed("motel_einzelbett"), couch = bed("krankenhaus_liege")}
end

local function dressed(skirt)
    local look = Look.neutral()
    look.skirt = skirt
    return Look.encode(look)
end

return function(menu, step)
    local world = World.new(Game.layout)
    local spots = places(world)

    local function open(place, pose, skirt)
        local spot = assert(spots[place], place)
        local me = Game.spawn(1, "Nora")
        me.x, me.z, me.yaw = spot.x, spot.z, spot.yaw or 0
        me.state.sitting, me.state.bed, me.state.pose = spot.sitting or false, spot.bed, pose
        me.state.look = dressed(skirt and 2 or 1)
        menu:open(me, {me}, world)
        menu.area = Area.open(menu, Poses)
        return menu.area
    end

    -- The reasons by pose, for everything on the page.
    local function refusals(area)
        local result, count = {}, 0
        for group, entries in ipairs(area.page.groups) do
            area.group = group
            for item, entry in ipairs(entries) do
                result[entry.id] = area:refused(item) or false
                count = count + 1
            end
        end
        return result, count
    end

    -- Each kind of furniture shows its own poses, all of them exactly once and with the plain one first.
    for place, kind in pairs({bench = "seat", stool = "seat", stand = "seat", bed = "bed", couch = "bed"}) do
        local list, count = refusals(open(place))
        assert(count == #Postures[kind] + 1 and list[0] ~= nil)
        for _, id in ipairs(Postures[kind]) do assert(list[id] ~= nil, "Missing " .. id) end
        for id, reason in pairs(list) do
            local support = Postures.support(world, menu.me)
            local free = place ~= "stand" and (id == 0 or Postures.fits(id, support, false))
            assert(free == not reason, place .. " " .. id)
        end
    end
    assert(refusals(open("stool"))[4] == "Dieser Platz hat keine Lehne")
    assert(refusals(open("couch"))[39] and refusals(open("couch"))[34] and not refusals(open("couch"))[33])
    assert(refusals(open("bench", nil, true))[11] == "Geht nur mit Hose" and not refusals(open("bench", nil, true))[7])

    -- On foot nothing reaches the server.
    local area = open("stand")
    assert(not area.entries and area:refused() == "Setz dich zuerst mit E")
    step({key = key.enter})
    step({key = key.enter})
    assert(menu.area == area)

    -- The pose in effect has the focus, the next one is a single step away.
    area = open("bench", 10)
    assert(area.entries and area:runs(area.item) and area.page.groups[area.group][area.item].id == 10)
    step({key = key.down})
    step({key = key.enter}, "pose:5")
    area = open("bench")
    assert(area:runs(1))
    step({key = key.left})
    step({key = key.down})
    step({key = key.right})
    step({key = key.enter}, "pose:7")
    area = open("bed", 33)
    step({key = key.up})
    step({key = key.enter}, "pose:0")
end
