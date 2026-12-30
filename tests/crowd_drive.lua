local Scenes = require("tests.render_scenes")
local Finish = require("games.linden.closet.finish")
local Look = require("games.linden.character.look")
local Zones = require("games.linden.closet.zones")
local Roles = require("games.linden.editor.roles")
local Templates = require("games.linden.editor.templates")
local Options = require("games.linden.settings.options")
local dt, frames, warmup = 1 / 60, 180, 15

-- Dress everybody in a piece of their own: four cuts, eleven motifs and changing cloths.
local function tailored(id, look)
    local cut = ({{"coat", 49}, {"coat", 163}, {"top", 60}, {"top", 24}})[id % 4 + 1]
    local motif, finish = 2 + id % 11, {trim = {color = id % 100 + 1, cloth = 18}}
    for i, place in ipairs(Finish.places) do
        local wanted = place[1] == "front" and 13 + id % 3 or motif
        if Zones.takes(cut[1], cut[2], place[1], wanted) then
            finish[place[1]] = {motif = wanted, color = (id * 7 + i) % 100 + 1, cloth = 1}
        end
    end
    look.dress, look.costume, look.swim, look.jacket, look.coat, look.outfit, look.top = 1, 1, 1, 1, 1, 8, 20
    look[cut[1]], look[Finish.field[cut[1]]] = cut[2], Finish.encode(finish)
    if arg[5] == "plain" then look[Finish.field[cut[1]]] = nil end
    return Look.encode(look)
end

-- Cycle through the full gallery twice before repeating an outfit on the same body.
local function costume(id)
    local source = Templates.codes[(id - 2) % (#Templates.names - 1) + 2]
    if arg[4] == "tailored" then return tailored(id, Look.decode(source)) end
    if arg[4] ~= "roles" then return source end
    local look = Look.decode(source)
    look.body = math.floor((id - 2) / #Roles) % 2 + 1
    return Look.encode(Roles.fit(look, (id - 2) % #Roles + 1))
end

-- Turn through a crowd on the open lot at Werftstraße. All people are simulated locally.
local function stage(client, game, count)
    local me = Scenes.start(client, game)
    Scenes.enter(client, game, {x = 568, z = 3392, yaw = 0, pitch = 0.1, hour = 12, sky = "sun"})
    Scenes.settle(client)
    local players = client.session.players
    for id = 2, count do
        local actor = game.spawn(id, "Gast" .. id)
        actor.state.look = costume(id)
        actor.speed = 1.55
        players[id] = actor
    end
    client.session.count = count
    return me, players
end

-- Keep the same angular spacing at every sample, with natural walking speed on each circle.
local function advance(client, me, players, t)
    for id = 2, #players do
        local actor, radius = players[id], 5 + (id - 2) % 8 * 5
        local angle = id * 2.39996323 + actor.speed * t / radius
        actor.x, actor.z = me.x + radius * math.cos(angle), me.z + radius * math.sin(angle)
        actor.yaw = math.pi - angle
    end
    client.camera.yaw = 2 * math.pi * t / (frames * dt)
end

local function report(samples, label)
    table.sort(samples)
    local sum, tail = 0, 0
    local slow = math.ceil(#samples * 0.01)
    for i, ms in ipairs(samples) do
        sum = sum + ms
        if i > #samples - slow then tail = tail + ms end
    end
    print(("crowd phase=%s mean=%.3f p50=%.3f p95=%.3f p99=%.3f worst1=%.3f max=%.3f"):format(
        label, sum/#samples, samples[math.ceil(#samples*.5)], samples[math.ceil(#samples*.95)],
        samples[math.ceil(#samples*.99)], tail/slow, samples[#samples]))
end

return function(client, game)
    local count = tonumber(arg[3] or 128)
    local capture = arg[4] == "capture" or arg[5] == "capture"
    assert(count and count >= 1 and count <= 128 and count % 1 == 0)
    Scenes.resize(2560, 1600)
    local options = Options.read()
    options.range, options.detail, options.rays = 3, 3, 3
    client.scene:configure(require("tests.film")(options))
    local me, players = stage(client, game, count)
    assert(not window.visible() and window.syncGPU())
    local w, h = window.renderSize()
    print(("crowd backend=%s width=%d height=%d actors=%d frames=%d"):format(
        window.backend and window.backend() or "gl", w, h, count, frames))
    if arg[4] == "roles" then print(("crowd gallery=%d"):format(#Roles)) end
    local cpu, wait, total = {}, {}, {}
    local output = arg[4] == "roles" and "build/roles-crowd-%03d.png" or "build/crowd-%03d.png"
    for i = 1 - warmup, frames do
        local time = (i + warmup) * dt
        advance(client, me, players, time)
        local begin = clock.now()
        client.actors:update(players, dt)
        local shot = capture and i > 0 and i % 15 == 0 and output:format(i) or nil
        client:render(time, shot)
        local submitted = clock.now()
        assert(window.syncGPU())
        local ready = clock.now()
        if i > 0 then
            cpu[i], wait[i] = (submitted - begin)*1000, (ready - submitted)*1000
            total[i] = (ready - begin)*1000
        end
    end
    for id = 1, count do assert(client.scene.avatars[id], "Missing avatar") end
    if capture then return end
    report(cpu, "cpu")
    report(wait, "wait")
    report(total, "frame")
end
