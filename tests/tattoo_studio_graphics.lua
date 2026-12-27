local Game = require("games.linden")
local Studios = require("games.linden.tattoos.studios")
local Style = setmetatable({}, {__index = require("games.linden.client")})
local Templates = require("games.linden.editor.templates")
local Scene = require("engine.client.scene")
local world = require("engine.world").new(Game.layout)
local output = arg[3] or "build-next-tattoo-shops/views"
assert(os.ensureDirectory(output))
window.open(1280, 720, "Tattoostudios", true)
window.limit(0)
local scene = Scene.new(world, Style, require("engine.client.fonts").new())
local time = 0

-- Approach a working chair from the footrest and use the normal interaction.
local function sit(design)
    local guest = Game.spawn(2, "Gast")
    guest.state.look = Templates.codes[design.id == "stich" and 3 or 2]
    for _, item in ipairs(world.objects.all) do
        if item.shape.id == "tattoo_stuhl_" .. design.id then
            guest.x, guest.z = item.x + item.s*1.22, item.z + item.c*1.22
            assert(not world:blocked(guest.x, guest.z, Game.radius))
            assert(Game.action(world, guest, {[2] = guest}, "use") and guest.seatObject == item)
            return guest
        end
    end
    error("Missing chair in " .. design.id)
end

-- Render the island's real geometry and lighting, without creating a session or starting audio.
local function visit(design)
    local player = Game.spawn(1, "Mira")
    local actors = {}
    local s, w = design.side, design.halfWidth
    local function point(x, y, z)
        return {x = design.x + s*x, y = y, z = design.z + s*z}
    end
    local function capture(name, x, z, tx, ty, tz, fov, hour)
        local eye, target = point(x, 1.64, z), point(tx, ty, tz)
        player.x, player.z = eye.x, eye.z
        assert(not world:blocked(player.x, player.z, Game.radius), design.id .. name)
        local camera = {eye = eye, target = target, yaw = math.atan2(target.x-eye.x, eye.z-target.z)}
        Style.fov = fov
        world.environment = Game.environment.preview(hour or 14)
        time = time + 2
        scene:update(player, actors, time, true)
        if actors[2] then
            for frame = 1, 15 do
                scene.avatars[2]:animate(actors[2], time + frame/10, actors, world)
            end
        end
        scene:render(player, actors, camera, time + 1.5)
        local shape = world.objects.library["tattoo_haus_" .. design.id]
        assert(scene.objects.cache[shape].model and not window.visible())
        assert(window.screenshot(output .. "/" .. design.id .. "-" .. name .. ".png"))
        window.finish()
    end
    capture("fassade", 3.18*s, 11.6, 0, 2.45, -.85, 39, s > 0 and 15 or 8)
    capture("eingang", 0, design.distance, 0, 2.04, 0, 54, s > 0 and 15 or 8)
    capture("abend", 1.6*s, 9.7, 0, 2.25, 0, 44, 21)
    capture("strasse", 9.65*s, 7.72, .4*s, 2.25, -1.84, 48, s > 0 and 15 or 8)
    player.x, player.z = design.x, design.z + s
    assert(Game.action(world, player, {player}, "use"))
    capture("offen", 0, 1, -.76*s, 1.26, -6.73, 63)
    assert(world:trace(point(0, 1.6, 1), point(0, 1.6, -2)) == 1)
    assert(Game.action(world, player, {player}, "use"))
    capture("empfang", -.52*s, -.97, 2.85*s, 1.17, -2.97, 56)
    capture("warten", -.5*s, -3.69, -4.18*s, 1.05, -2.05, 54)
    capture("atelier", .04*s, -2.03, -1.68*s, 1.24, -7.33, 54)
    capture("arbeit", -.4*s, -4.84, -2.06*s, 1.14, -7.23, 55)
    capture("motive", -(w-3.42)*s, -8.13, -(w-3.42)*s, 2.03, -10.09, 62)
    capture("wc", (w-2.67)*s, -7.69, (w-1.82)*s, 1.04, -9.83, 60)
    actors[2] = sit(design)
    local guest = actors[2]
    local x, z = (guest.x-design.x)*s, (guest.z-design.z)*s
    capture("sitzprobe", x+1.79*s, z+2.35, x, .95, z, 48)
end

for _, studio in ipairs(Studios) do visit(studio) end
print("PASS tattoo studio exteriors, signs, stations, gallery, WC and evening lights")
