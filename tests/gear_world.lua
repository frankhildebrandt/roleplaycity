-- Usage: check3d taschenwelt [bilder|zeit]. Bags on the ground, people with bags, and what both cost per frame.
local Appearance = require("games.linden.gear.appearance")
local Scenes = require("tests.render_scenes")
local kinds = {"pack", "suitcase", "briefcase", "sports", "shopping", "holster", "food", "parcel"}
local quay = {x = 2, z = 12, yaw = 4.83, pitch = 0.10, hour = 12, sky = "sun"}
local sin, cos = math.sin, math.cos

-- Draw the bags together with the moving things, in the picture as well as in its shadows.
local function scatter(client, list)
    local fixtures = client.scene.fixtures
    local people = fixtures.people
    fixtures.people = function(self, renderer, ...)
        local eye = client.camera
        for _, item in ipairs(list) do
            local distance = math.sqrt((item.x - (eye.lastX or 0))^2 + (item.z - (eye.lastZ or 0))^2)
            if renderer:visible(item.x, item.y + 0.3, item.z, 0.6) then Appearance.lying(renderer, item, item.height, distance) end
        end
        return people(self, renderer, ...)
    end
end

local function put(client, id, x, z, yaw, height)
    height = height or function(u, v) return client.world:height(u, v) end
    return {id = id, x = x, y = height(x, z), z = z, yaw = yaw, height = height}
end

local function show(client, name, seconds)
    for i = 1, math.floor((seconds or 0.5) * 60) do
        client.actors:update(client.session.players, 1 / 60)
        client:render(i / 60)
    end
    client:render((seconds or 0.5) + 1 / 60, "build/taschen-" .. name .. ".png")
end

-- One row of all bags across the view. "ground" changes the height below them, which also moves a visible board.
local function row(client, scene, ahead, ground)
    local list = {}
    for i, id in ipairs(kinds) do
        local side = (i - 4) * 0.62
        local x = scene.x + sin(scene.yaw) * ahead + cos(scene.yaw) * side
        local z = scene.z - cos(scene.yaw) * ahead + sin(scene.yaw) * side
        list[i] = put(client, id, x, z, math.pi - scene.yaw + 0.5, ground and function(u, v) return ground(u, v) end)
    end
    return list
end

-- Lay a smooth board or steps over the quay, so the eye can judge how the bags meet an incline.
local function ramp(client, scene, rise, tread)
    local base = client.world:height(scene.x, scene.z)
    local function along(x, z) return (x - scene.x) * sin(scene.yaw) - (z - scene.z) * cos(scene.yaw) end
    local function height(x, z)
        local d = along(x, z) - 1
        if tread then d = math.floor(d / tread) * tread end
        return base + 0.02 + math.max(0, d) * rise
    end
    local g, half = Geometry.new(), 3
    local function corner(d, side)
        local x = scene.x + sin(scene.yaw) * d + cos(scene.yaw) * side
        return x, height(x, scene.z - cos(scene.yaw) * d + sin(scene.yaw) * side),
               scene.z - cos(scene.yaw) * d + sin(scene.yaw) * side
    end
    local step = tread or 0.5
    for i = 0, math.floor(4 / step) do
        local near, far = 1 + i * step + 1e-4, 1 + (i + 1) * step - 1e-4
        local ax, ay, az = corner(near, -half)
        local bx, by, bz = corner(near, half)
        local cx, cy, cz = corner(far, half)
        local dx, dy, dz = corner(far, -half)
        g:triangle(ax, ay, az, bx, by, bz, cx, cy, cz, 0x8f8a80)
        g:triangle(ax, ay, az, cx, cy, cz, dx, dy, dz, 0x8f8a80)
        if tread then
            local lower = ay - rise * tread
            g:triangle(ax, lower, az, bx, lower, bz, bx, by, bz, 0x6f6a62)
            g:triangle(ax, lower, az, bx, by, bz, ax, ay, az, 0x6f6a62)
        end
    end
    g:upload()
    return height, g
end

-- Return a function that puts a built surface into the scene or takes it away again.
local function stage(client)
    local surface
    local people = client.scene.fixtures.people
    client.scene.fixtures.people = function(self, renderer, ...)
        if surface then renderer:draw(surface, 0, 0, 0, 0, 0, 0) end
        return people(self, renderer, ...)
    end
    return function(built) surface = built end
end

local function dropped(client, game, lay)
    client.camera.first = true
    local list = {}
    scatter(client, list)
    local function place(items)
        for i = #list, 1, -1 do list[i] = nil end
        for i, item in ipairs(items) do list[i] = item end
    end
    local function look(pitch) client.camera.first, client.camera.pitch = true, pitch end
    Scenes.enter(client, game, quay)
    place(row(client, quay, 2.2))
    look(0.62)
    show(client, "boden")
    place(row(client, quay, 20))
    look(0.06)
    show(client, "boden-20m")
    for _, board in ipairs({{"schraege-8", 0.14}, {"schraege-20", 0.36}, {"stufen", 0.5, 0.32}}) do
        local height, g = ramp(client, quay, board[2], board[3])
        lay(g)
        place(row(client, quay, 2.6, height))
        look(0.42)
        show(client, board[1])
    end
    lay(nil)
    place({})
end

-- People of both bodies with the seven bags and a few goods, seen from the quay.
local gears = {
    {back = "pack", right = "suitcase", hip = "holster"}, {left = "shopping", right = "food"},
    {back = "pack", left = "sports", right = "coffee"}, {right = "briefcase", left = "apple", hip = "holster"},
    {back = "pack", left = "moewenrot"}, {right = "sports", left = "shopping"},
}

local function dress(client, worn)
    for i, player in ipairs(client.session.players) do
        player.state.gear = worn and i > 1 and gears[(i - 2) % #gears + 1] or nil
    end
end

-- Enter the quay with guests. "fields" change the usual view and hour.
local function meet(client, game, guests, fields)
    local scene = {guests = guests}
    for key, value in pairs(quay) do scene[key] = value end
    for key, value in pairs(fields) do scene[key] = value end
    Scenes.enter(client, game, scene)
end

-- Everyone walks past the camera. The picture shows how sharp moving bags stay.
local function stroll(client, seconds)
    local players, step = client.session.players, 1.55 / 60
    for i = 2, #players do
        players[i].yaw, players[i].speed, players[i].distance = math.pi / 2 - quay.yaw, 1.55, 0
    end
    for frame = 1, seconds * 60 do
        for i = 2, #players do
            local player = players[i]
            player.x, player.z = player.x - sin(player.yaw) * step, player.z - cos(player.yaw) * step
        end
        client.actors:update(players, 1 / 60)
        client:render(frame / 60, frame == seconds * 60 and "build/taschen-gehen.png" or nil)
    end
end

local function company(client, game)
    for name, hour in pairs({personen = 12, ["personen-nacht"] = 22}) do
        meet(client, game, 6, {pitch = 0.06, hour = hour, first = true})
        dress(client, true)
        show(client, name, 1)
    end
    meet(client, game, 6, {pitch = 0.06, first = true})
    dress(client, true)
    stroll(client, 1)
end

-- Three figures climb the steps of a house stair across the view and three come down.
local function stairs(client, game, lay)
    meet(client, game, 6, {pitch = 0.02, first = true})
    dress(client, true)
    local way = {yaw = quay.yaw + math.pi / 2}
    way.x, way.z = quay.x + 4.6 * sin(quay.yaw) - 3 * sin(way.yaw), quay.z - 4.6 * cos(quay.yaw) + 3 * cos(way.yaw)
    local height, g = ramp(client, way, 0.17 / 0.29, 0.29)
    lay(g)
    client.world.height = function(_, x, z) return height(x, z) end
    local players, step = client.session.players, 1.2 / 60
    for i = 2, 7 do
        local player, up = players[i], i % 2 == 0
        local along, side = 1.0 + math.floor(i / 2) * 0.9 - (up and 0.9 or -0.9), up and -0.6 or 0.8
        player.yaw, player.speed, player.distance = up and -way.yaw or math.pi - way.yaw, 1.2, 0
        player.x = way.x + sin(way.yaw) * along + cos(way.yaw) * side
        player.z = way.z - cos(way.yaw) * along + sin(way.yaw) * side
    end
    for frame = 1, 60 do
        for i = 2, 7 do
            local player = players[i]
            player.x, player.z = player.x - sin(player.yaw) * step, player.z - cos(player.yaw) * step
            player.distance = player.distance + step
        end
        client.actors:update(players, 1 / 60)
        client:render(frame / 60, frame == 60 and "build/taschen-treppe.png" or nil)
    end
    client.world.height = nil
    lay(nil)
end

local function median(values)
    table.sort(values)
    return values[math.ceil(#values / 2)], values[math.ceil(#values * 0.95)]
end

-- Switch the bags on and off in blocks of the same run, so both share clock, temperature and scene.
local function timing(client, game)
    assert(window.syncGPU(), "Timing requires GPU synchronization")
    meet(client, game, 48, {crowd = true})
    local list, all = {}, {}
    for i = 0, 139 do
        local ahead, side = 2 + math.floor(i / 14) * 2.2, (i % 14 - 6.5) * 0.9
        all[i + 1] = put(client, kinds[i % 7 + 1], quay.x + sin(quay.yaw) * ahead + cos(quay.yaw) * side,
                         quay.z - cos(quay.yaw) * ahead + sin(quay.yaw) * side, i)
    end
    scatter(client, list)
    local modes = {{"ohne", false, 0}, {"48 Figuren", true, 0}, {"48 Figuren, 140 abgelegt", true, 140}}
    local cpu, total, now = {{}, {}, {}}, {{}, {}, {}}, 0
    for block = 0, 11 do
        local mode = block % 3 + 1
        local _, worn, count = unpack(modes[mode])
        dress(client, worn)
        for i = 1, 140 do list[i] = i <= count and all[i] or nil end
        for i = 1, 90 do
            now = now + 1 / 60
            client.actors:update(client.session.players, 1 / 60)
            local before = clock.now()
            client:render(now)
            local submitted = clock.now()
            window.syncGPU()
            if block >= 3 and i > 30 then
                table.insert(cpu[mode], (submitted - before) * 1000)
                table.insert(total[mode], (clock.now() - before) * 1000)
            end
        end
    end
    client:render(now, "build/taschen-zeit.png")
    for mode, row in ipairs(modes) do
        local a, b = median(cpu[mode])
        local c, d = median(total[mode])
        print(("%-26s CPU median %.2f p95 %.2f   gesamt median %.2f p95 %.2f ms"):format(row[1], a, b, c, d))
    end
end

return function(client, game)
    Scenes.resize(1600, 900)
    Scenes.start(client, game)
    client.hud.present = function() end
    if arg[3] == "zeit" then timing(client, game)
    else
        local lay = stage(client)
        dropped(client, game, lay)
        company(client, game)
        stairs(client, game, lay)
    end
    print("PASS taschenwelt")
end
