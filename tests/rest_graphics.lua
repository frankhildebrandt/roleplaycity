local Game = require("games.linden")
local Rest = require("games.linden.rest")
local Style = require("games.linden.client")
local Templates = require("games.linden.editor.templates")
local world = require("engine.world").new(Game.layout)
local output = arg[3] or "build-next-rest"
assert(os.ensureDirectory(output))
window.open(960, 540, "Liegen", true)
window.limit(0)
local fonts = require("engine.client.fonts").new()
local scene = require("engine.client.scene").new(world, Style, fonts)

-- Render the actual rooms and outfitted avatars without a client session or audio.
local function capture(bed, template, u, v, cx, cy, cz)
    local player = Game.spawn(1, "Marta")
    local actors, time = {player}, bed.id * 5
    player.state.look = Templates.codes[template]
    player.x, player.z = bed:point(u, v)
    player.yaw = math.atan2(player.x - bed.x, player.z - bed.z)
    scene:update(player, actors, time, true)
    local avatar = scene.avatars[1]
    local x, z = bed:point(cx, cz)
    local camera = {
        eye = {x = x, y = bed.item.y + cy, z = z},
        target = {x = bed.x, y = bed.y + 0.15, z = bed.z},
        yaw = math.atan2(bed.x - x, z - bed.z),
    }
    assert(world:trace(camera.eye, camera.target, 0.03) == 1)
    assert(Rest.use(world, player, actors) and player.state.bed == bed.id)
    for frame = 1, 17 do
        local now = time + frame / 10
        avatar:animate(player, now, actors, world)
        if frame == 6 or frame == 17 then
            local lying = avatar.motion.lying
            local step = frame == 6 and "-kante" or ""
            assert(lying > 0 and ((lying == 1) == (frame == 17)))
            assert(player.state.look == Templates.codes[template])
            scene:render(player, actors, camera, now)
            assert(scene.objects.cache[bed.item.shape].model and not window.visible())
            assert(window.screenshot(output .. "/rest-" .. bed.item.shape.id .. step .. ".png"))
            window.finish()
        end
    end
end

local rooms = {}
for _, bed in ipairs(require("games.linden.rest.beds").list(world)) do
    local id = bed.item.shape.id
    rooms[id] = rooms[id] or bed
end
capture(rooms.krankenhaus_liege, 3, 0.75, 0, 1.56, 1.90, 1.21)
capture(rooms.krankenhaus_bett, 2, 0, 1.55, -1.45, 1.90, 1.57)
capture(rooms.motel_doppelbett, 5, -1.25, 0.25, -1.58, 1.82, 1.77)
capture(rooms.motel_einzelbett, 6, 0.98, 0.12, 1.85, 1.57, 1.23)
capture(rooms.eigenheim_sprossenbett, 2, -0.12, 1.52, -1.58, 1.86, 1.77)
capture(rooms.eigenheim_kojenbett, 3, 0, 1.52, -1.60, 1.86, 1.30)
capture(rooms.eigenheim_polsterbett, 5, 0.12, 1.52, 1.58, 1.86, 1.77)
print("PASS rest in the clinic, motel, Deichhaus and Küstenvilla")
