local Scenes = require("tests.render_scenes")
local Look = require("games.linden.character.look")
local sites = require("games.linden.places.dives")
local Stations = require("games.linden.diving.stations")
local film = require("tests.film")
local pi = math.pi

-- Drive the live actor, camera, environment, light effects and HUD with reproducible snapshots.
local views = {
    {name = "verleih", rack = true, body = 2, side = 0.9, angle = -0.19},
    {name = "maske", rack = true, side = 3.2, tank = 1, angle = pi-0.36, zoom = 2, pitch = -0.02},
    {name = "boje", depth = 0, speed = 1.4, tank = 1, distance = 6.5, angle = 0.18},
    {name = "schwimmen", depth = 0, speed = 1.6, angle = 2.4, pitch = 0.12, zoom = 2.5, body = 2},
    {name = "brandung", site = 2, depth = 0, speed = 1.6, sky = "rain", angle = 2.4, zoom = 2.5},
    {name = "geraet", depth = 1.85, tank = 0.92, speed = 2.1, angle = 1.8, zoom = 2.3, pitch = 0.16},
    {name = "freitauchen", depth = 2.4, air = 0.16, speed = 1.3, angle = 0.5, body = 2},
    {name = "auftauchen", site = 2, depth = 2.1, tank = 0.26, first = true, pitch = -0.39},
    {name = "nacht", site = 3, depth = 5.3, tank = 0.42, hour = 23, first = true},
    {name = "luftteilen", site = 2, depth = 3.15, tank = 0.56, buddy = true, side = -0.75, angle = 0.34},
    {name = "rettung", rack = true, side = 3.65, air = 0.21, rescue = true, pitch = 0.46, angle = 0.62},
    {name = "seeufer", site = 5, distance = 90, pitch = 0.32, angle = 0.94, sky = "rain", body = 2},
    {name = "atemnot", site = 2, depth = 3.2, tank = 0, air = 0.19, compact = true},
    {name = "waten", distance = 49, pitch = 0.18, angle = 1.94, tank = 1, speed = 1.55},
}
for i, site in ipairs(sites) do
    views[#views+1] = {name = site.id, site = i, speed = 1.4, depth = site.dive.depth - (i == 5 and 2.64 or 1.79),
        angle = 0.21, side = -1.02, tank = 0.79, body = 1+i%2}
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
    state.ragdoll = view.rescue
    local distance, side = view.distance or (view.rack and 1.65 or 0), view.side or 0
    player.x = spot.x - math.sin(site.yaw)*distance + math.cos(site.yaw)*side
    player.z = spot.z + math.cos(site.yaw)*distance + math.sin(site.yaw)*side
    player.yaw, player.speed = -site.yaw, view.speed or 0
    local session = client.session
    session.players[2], session.count = nil, 1
    session.inbox.conditions = view.compact and {hunger = 2, thirst = 1, effect = 7, frozen = 47} or nil
    if view.buddy then
        local buddy = game.spawn(2,"Nora")
        look.body,look.hair,look.swimColor = 2,66,8
        buddy.state.look, buddy.state.depth, buddy.state.air = Look.encode(look),view.depth+0.15,0.12
        buddy.x, buddy.z, buddy.yaw = player.x+1.42,player.z-0.64,1.98
        session.players[2], session.count = buddy, 2
    end
    camera.lastX, camera.lastZ, camera.first = player.x, player.z, view.first or false
    camera.yaw, camera.pitch, camera.zoom = site.yaw + (view.angle or 0), view.pitch or 0.095, view.zoom or 3.45
    client.world.environment = Scenes.climate(game, {hour = view.hour or 13, sky = view.sky or "sun"})
    client.actors:update(client.session.players, 1)
end

return function(client, game)
    Scenes.resize(1280,720)
    require("tests.diving.gear")
    local player = Scenes.start(client, game)
    client.scene:configure(film())
    local count, folder = 0, arg[4] or "build"
    assert(os.ensureDirectory(folder))
    for i, view in ipairs(views) do
        if arg[3] == "zeit" and view.name:match("^tauch") then
            enter(client, game, player, view)
            require("tests.diving.cost")(client,view,i*10)
            count = count+1
        elseif not arg[3] or arg[3] == "alle" or view.name == arg[3] then
            enter(client, game, player, view)
            if view.compact then Scenes.resize(560,420) end
            local file = folder.."/"..view.name..".png"
            local frames = view.rescue and 60 or 7
            for j=1,frames do
                client.world.environment.seconds = 12+(j-1)/60
                client:render(i*10+j/60, j == frames and file or nil)
            end
            if view.compact then Scenes.resize(1280,720) end
            print(file)
            count = count+1
        end
    end
    assert(count > 0, "Unknown dive view")
end
