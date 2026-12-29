local Scenes = require("tests.render_scenes")
local Look = require("games.linden.character.look")
local sites = require("games.linden.places.dives")
local Stations = require("games.linden.diving.stations")
local film = require("tests.film")
local pi = math.pi

-- Drive the live actor, camera, environment, light effects and HUD with reproducible snapshots.
local views = {
    {name = "verleih", rack = true, body = 2},
    {name = "maske", rack = true, tank = 1, angle = pi-0.36, zoom = 2, pitch = -0.02},
    {name = "schwimmen", depth = 0, speed = 1.6, angle = 2.4, pitch = 0.12, zoom = 2.5, body = 2},
    {name = "brandung", site = 2, depth = 0, speed = 1.6, sky = "rain", angle = 2.4, zoom = 2.5},
    {name = "geraet", depth = 1.85, tank = 0.92, speed = 2.1, angle = 1.8, zoom = 2.3, pitch = 0.16},
    {name = "freitauchen", depth = 2.4, air = 0.16, speed = 1.3, angle = 0.5, body = 2},
    {name = "auftauchen", site = 2, depth = 2.1, tank = 0.26, first = true, pitch = -0.39},
    {name = "nacht", site = 3, depth = 5.3, tank = 0.42, hour = 23, first = true},
}
for i, site in ipairs(sites) do
    views[#views+1] = {name = site.id, site = i, speed = 1.4, depth = site.dive.depth - 1.56, tank = 0.79, body = 1+i%2}
end

local function enter(client, game, player, view)
    local site = sites[view.site or 1]
    local spot = view.rack and Stations[view.site or 1] or site.dive
    local look = Look.neutral()
    look.body = view.body or 1
    look.hair, look.skin, look.swim = look.body == 2 and 66 or 2, 3, 17
    look.swimColor, look.shoes, look.socks = 5, 4, 4
    local state, camera = player.state, client.camera
    state.look, state.tank, state.air, state.depth = Look.encode(look), view.tank, view.air or 1, view.depth
    local distance = view.rack and 1.65 or 0
    player.x = spot.x - math.sin(site.yaw)*distance
    player.z = spot.z + math.cos(site.yaw)*distance
    player.yaw, player.speed = -site.yaw, view.speed or 0
    camera.lastX, camera.lastZ, camera.first = player.x, player.z, view.first or false
    camera.yaw, camera.pitch, camera.zoom = site.yaw + (view.angle or 0), view.pitch or 0.095, view.zoom or 3.45
    client.world.environment = Scenes.climate(game, {hour = view.hour or 13, sky = view.sky or "sun"})
    client.actors:update(client.session.players, 1)
end

return function(client, game)
    Scenes.resize(1280,720)
    local player = Scenes.start(client, game)
    client.scene:configure(film())
    local count, folder = 0, arg[4] or "build"
    for i, view in ipairs(views) do
        if not arg[3] or arg[3] == "alle" or view.name == arg[3] then
            enter(client, game, player, view)
            local file = folder.."/"..view.name..".png"
            for j=1,7 do client:render(i*10+j/60, j == 7 and file or nil) end
            print(file)
            count = count+1
        end
    end
    assert(count > 0, "Unknown dive view")
end
