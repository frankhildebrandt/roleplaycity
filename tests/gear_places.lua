-- Usage: check3d taschenorte. The real inventory lays bags down on a pavement, in the grass and on a stair.
local Bags = require("games.linden.economy.bags")
local Fixture = require("tests.economy.fixture")
local Gear = require("games.linden.gear")
local Goods = require("games.linden.economy.goods")
local Kit = require("tests.luggage")
local Look = require("games.linden.character.look")
local Luggage = require("games.linden.economy.luggage")
local Plan = require("games.linden.walkways.plan")
local Scenes = require("tests.render_scenes")
local State = require("games.linden.state")
local pier = Plan.sites[1]
local sin, cos = math.sin, math.cos

-- "yaw" is the view. The bags lie across it, "way" metres ahead and "gap" apart.
local places = {
    {name = "gehweg", x = 2, z = 5.6, yaw = 1.45, way = 2.6, gap = 0.75, pitch = 0.32},
    {name = "gras", x = 864, z = 1606, yaw = -0.6, way = 2.6, gap = 0.75, pitch = 0.32},
    {name = "klint", x = 405, z = 11779.5, yaw = -1.58, way = 2.6, gap = 0.75, pitch = 0.32},
    {name = "treppe", x = pier.x, z = pier.z - pier.facing * (pier.length + 1.4), yaw = pier.facing == -1 and 0 or math.pi,
     way = 2.3, gap = 0.62, pitch = 0.20, floor = Plan.level, rows = 2},
}

local function dress(player, body, fields)
    local look = Look.neutral()
    look.body = body
    for key, value in pairs(fields) do look[key] = value end
    player.state.look = Look.encode(look)
end

-- Show only what survives the way through the network. A pistol waits in every holster.
local function wear(player, gear)
    player.economy.worn.slots = {}
    for place, id in pairs(gear) do
        Kit.wear(player.economy, place, Goods[id].rank and Kit.fill(id, id == "holster" and {pistol = 1} or {}) or Bags.article(id))
    end
    player.dressed = nil
    Gear.update(player)
    local state = assert(State.decode(State.encode(player.state)))
    player.state.gear, player.state.holstered = state.gear, state.holstered
end

-- Walk along the row and put down one bag after the other, as the inventory does it.
local function lay(f, me, place)
    local rows = place.rows or 1
    local columns = math.ceil(#Luggage / rows)
    for i, bag in ipairs(Luggage) do
        local column, row = (i - 1) % columns, math.floor((i - 1) / columns)
        local side, ahead = (column - (columns - 1) / 2) * place.gap, place.way - 0.75 + row * 1.0
        me.x = place.x + sin(place.yaw) * ahead + cos(place.yaw) * side
        me.z = place.z - cos(place.yaw) * ahead + sin(place.yaw) * side
        me.yaw = -place.yaw + 0.25 * (i % 3 - 1)
        me.state.floor = place.floor or 0
        wear(me, {right = bag.id})
        f:action(me, "lay worn 4", "laid")
    end
end

local function shoot(client, me, name, yaw, pitch, first)
    local camera = client.camera
    camera.lastX, camera.lastZ, camera.first, camera.approach = me.x, me.z, first or false, nil
    camera.yaw, camera.pitch = yaw, pitch
    for i = 1, 20 do
        client.actors:update(client.session.players, i == 1 and 1 or 1 / 60)
        client:render(i / 60, i == 20 and "build/taschen-" .. name .. ".png" or nil)
    end
end

-- Show the prompt at the last bag that was laid down, with a free hand and with two full ones.
local function prompt(client, me)
    local focused = window.focused
    window.focused = function() return true end
    for name, gear in pairs({frei = {right = "coffee"}, voll = {left = "suitcase", right = "coffee"}}) do
        wear(me, gear)
        shoot(client, me, "hinweis-" .. name, -me.yaw, 0.85, true)
    end
    window.focused = focused
end

return function(client, game)
    Scenes.resize(1600, 900)
    local f = Fixture.new()
    local me, inbox = f:join(1, "Nora")
    local session = {game = game, managed = true, id = 1, count = 1, players = {me}, inbox = inbox, world = f.sim.world}
    session.profile = game.characters.parse(game.characters.packet(me, "ready"))
    client.session, client.world.belongings = session, inbox.ground
    client.editor:sync(session)
    client.world.environment = Scenes.climate(game, {hour = 12, sky = "sun"})
    dress(me, 2, {hair = 8, coat = 51})
    lay(f, me, places[1])
    prompt(client, me)
    client.hud.present = function() end
    for i, place in ipairs(places) do
        if i > 1 then lay(f, me, place) end
        me.x, me.z, me.yaw = place.x, place.z, -place.yaw
        wear(me, {back = "pack", left = "suitcase", right = "coffee", hip = "holster"})
        shoot(client, me, "ort-" .. place.name, place.yaw, place.pitch, true)
        shoot(client, me, "ort-" .. place.name .. "-person", place.yaw + 0.5, 0.12)
    end
    for name, yaw in pairs({hinten = 0.35, seite = 1.6, vorn = 2.8}) do
        me.x, me.z, me.yaw, me.state.floor = 2, 5, 0, 0
        shoot(client, me, "haar-jacke-" .. name, yaw, 0.1)
    end
    print("PASS taschenorte")
end
