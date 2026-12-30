local Actors = require("engine.client.actors")
local Catalog = require("games.linden.influence.catalog")
local Codec = require("games.linden.combat.codec")
local Scenes = require("tests.render_scenes")
local Templates = require("games.linden.editor.templates")
local Weapons = require("games.linden.combat.weapons")
local looks = {5, 2}
local views = {front = 2.75, side = 1.75, back = 0.45}

-- Run one weapon on the server's clock up to a moment and take a picture of it from a fixed side.
local function shot(client, name, weapon, view, pose)
    local me = client.session.players[1]
    local state, now = me.state, 100
    state.weapon, state.aim, state.activity, state.remaining = weapon and weapon.index, pose.aim, nil, nil
    me.speed = pose.speed or 0
    state.influence = pose.influence
    local x, z = me.x, me.z
    local course = me.yaw + (pose.course or 0)
    client.actors = Actors.new(client.style.snap)
    client.scene.avatars = {}
    client.camera.yaw, client.camera.pitch, client.camera.zoom = view - me.yaw, 0.10, 2.35
    local function frame(capture)
        me.x, me.z = me.x + math.sin(course) * me.speed / 60, me.z + math.cos(course) * me.speed / 60
        client.actors:update(client.session.players, 1 / 60)
        client:render(now, capture)
        now = now + 1 / 60
    end
    for _ = 1, 30 do frame() end
    if pose.t then
        for i = 0, math.floor(pose.t * 60 + 0.5) - 1 do
            state.activity, state.remaining = pose.activity or 6, math.max(0.02, (pose.length or weapon.strike[1]) - i / 60)
            frame()
        end
        state.remaining = math.max(0.02, (pose.length or weapon.strike[1]) - pose.t)
    end
    frame(("build/waffen/%s.png"):format(name))
    me.x, me.z, me.speed, state.influence = x, z, 0, nil
end

-- The owner's view over the shoulder with the crosshair, and a severely wounded person limping off.
local function owner(client, present, viewpoint)
    local pistol = Weapons.pistol
    client.hud.present, client.style.viewpoint = present, viewpoint
    shot(client, "owner-aim", pistol, 0, {aim = 0})
    shot(client, "owner-shot", pistol, 0, {aim = 0, t = 0.034})
    client.hud.present, client.style.viewpoint = function() end, nil
    client.camera.side = nil
    for _, view in ipairs({"front", "side"}) do
        shot(client, "hurt-" .. view, nil, views[view], {influence = Catalog.hurt.index, speed = 1.55})
    end
end

-- Walk with a raised weapon in four directions.
local function gaits(client, weapon)
    for i, name in ipairs({"forward", "right", "backward", "left"}) do
        shot(client, ("%s-walk-%s"):format(weapon.id, name), weapon, views.front, {
            aim = 0, speed = weapon.pace or 1.4, course = (1 - i) * math.pi / 2,
        })
    end
end

local function poses(weapon)
    local list = {{"lowered", {}}, {"raised", {aim = 0}}}
    if weapon.range then
        list[#list+1] = {"up", {aim = 0.5}}
        list[#list+1] = {"down", {aim = -Codec.steepest}}
        list[#list+1] = {"shot", {aim = 0, t = 0.034}}
        return list
    end
    local length, impact = unpack(weapon.strike)
    for i, t in ipairs({0.55 * impact, 0.8 * impact, impact, impact + 0.1, 0.8 * length}) do
        list[#list+1] = {"strike" .. i, {t = t}}
    end
    return list
end

-- check3d waffen [weapon]. Pictures of both bodies go to build/waffen.
return function(client, game)
    os.ensureDirectory("build/waffen")
    Scenes.resize(560, 700)
    Scenes.start(client, game)
    for _, item in ipairs(Scenes.list) do
        if item.name == "kai-mittag" then Scenes.enter(client, game, item) end
    end
    local present, viewpoint = client.hud.present, client.style.viewpoint
    client.style.viewpoint = nil
    client.hud.present = function() end
    for body, look in ipairs(looks) do
        client.session.players[1].state.look = Templates.codes[look]
        for _, weapon in ipairs(Weapons) do
            if not arg[3] or arg[3] == weapon.id then
                for _, entry in ipairs(poses(weapon)) do
                    for view, yaw in pairs(views) do
                        if body == 1 or view == "front" then
                            shot(client, ("%s-%d-%s-%s"):format(weapon.id, body, entry[1], view), weapon, yaw, entry[2])
                        end
                    end
                end
            end
        end
    end
    client.session.players[1].state.look = Templates.codes[looks[1]]
    for _, weapon in ipairs(Weapons) do
        if not arg[3] or arg[3] == weapon.id then gaits(client, weapon) end
    end
    if not arg[3] or arg[3] == "pistol" then owner(client, present, viewpoint) end
    print("PASS waffen")
end
