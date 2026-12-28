local Game = require("games.linden")
local Atlas = require("games.linden.island.atlas")
local Style = setmetatable({}, {__index = require("games.linden.client")})
local Templates = require("games.linden.editor.templates")
local Scene = require("engine.client.scene")
local Bench = require("tests.bench_objects")
local world = require("engine.world").new(Game.layout)
local output = arg[3] or "build/eigenheim"
assert(os.ensureDirectory(output))
window.open(1280, 720, "Eigenheim", true)
window.limit(0)
local scene = Scene.new(world, Style, require("engine.client.fonts").new())
local player, time = Game.spawn(1, "Mira"), 0

-- Use the real venue orientation and lighting in a hidden window with no client session.
local function tour(id)
    local target = assert(Atlas.targets[id])
    local origin = target.origin
    local angle = math.rad(origin.yaw or 0)
    local c, s = math.cos(angle), math.sin(angle)
    local base = world:height(origin.x, origin.z)
    local actors = {}

    local function point(x, z, y)
        return {x = origin.x+c*x+s*z, z = origin.z-s*x+c*z, y = base+(y or 1.64)}
    end

    local function capture(name, x, z, tx, tz, ty, fov, hour)
        local eye, aim = point(x, z), point(tx, tz, ty)
        player.x, player.z = eye.x, eye.z
        assert(not world:blocked(player.x, player.z, Game.radius), name .. " camera blocked")
        local camera = {eye = eye, target = aim, yaw = math.atan2(aim.x-eye.x, eye.z-aim.z)}
        Style.fov = fov
        world.environment = Game.environment.preview(hour or 14)
        time = time + 2
        scene:update(player, actors, time, true)
        if actors[2] then
            for frame = 1, 15 do
                scene.avatars[2]:animate(actors[2], time+frame/10, actors, world)
            end
        end
        local measured = Bench.measure(scene)
        scene:render(player, actors, camera, time + 1.5)
        local stats = measured()
        assert(stats.instances > 0 and stats.triangles > 0 and stats.batches > 0)
        if name == "fassade" or name == "garten" or name == "terrasse" then
            print(("%s %s: %d instances, %d batches, %d triangles (LOD %d/%d/%d)"):format(
                id, name, stats.instances, stats.batches, stats.triangles, unpack(stats.lod)))
        end
        assert(scene.objects.cache[world.objects.library["eigenheim_" .. id]].model and not window.visible())
        assert(window.screenshot(output .. "/" .. id .. "-" .. name .. ".png"))
        window.finish()
    end
    local function sit(x, z, id)
        local spot, guest = point(x, z), Game.spawn(2, "Emil")
        guest.x, guest.z, guest.state.look = spot.x, spot.z, Templates.codes[3]
        assert(not world:blocked(guest.x, guest.z, Game.radius))
        assert(Game.action(world, guest, {[2] = guest}, "use") and guest.seatObject.shape.id == id)
        actors[2] = guest
    end
    return capture, sit
end

local land, fireside = tour("deichhaus")
land("fassade", 7.198, 12.948, .212, -.783, 2.67, 38, 10)
land("eingang", -2.741, 3.902, -1.874, .552, 1.221, 58, 12)
land("garten", -.144, -18.784, -.32, -10.34, 2.114, 56, 15)
land("obstgarten", -8.783, -13.032, -5.565, -10.174, 1.263, 65)
land("hof", 5.053, -14.29, -.921, -11.92, 1.4, 59, 21)
land("diele", .224, -3.401, 1.121, -.201, 1.119, 62)
land("abend", 2.57, 8.63, -.14, -.1, 2.22, 53, 21)
land("kueche", .22, -4.728, 4.325, -2.45, 1.188, 60)
land("wohnen", 2.983, -9.202, 4.812, -6.412, 1.224, 67)
land("schlafen", -2.76, -1.667, -4.299, -3.709, 1.204, 65)
land("koje", -2.609, -5.701, -5.144, -8.429, 1.052, 64)
land("bad", .642, -7.146, -.56, -9.181, 1.106, 71)
fireside(4.5, -6.8, "eigenheim_samtsofa")
land("ofen", 4.981, -9.412, 4.253, -6.711, 1.207, 69, 21)
local villa, sit = tour("kuestenvilla")
villa("fassade", 7.6, 18.9, .915, -1.45, 2.108, 41.9, 9)
villa("eingang", -4.81, 8.78, -.6, -1.31, 1.93, 49, 9)
villa("terrasse", 12.496, -20.994, 3.953, -11.691, 1.919, 55, 16)
villa("segel", 4.619, -17.995, 8.136, -14.534, 1.449, 64, 16)
villa("garten", -6.671, -20.347, -.418, -14.109, 1.819, 61, 15)
villa("diele", 1.518, -5.681, -1.164, -1.834, 1.033, 63)
villa("salon", -.27, -4.28, 6.74, -8.55, 1.53, 63)
villa("abend", -6.121, 13.221, -.3, -.25, 1.795, 46, 21)
villa("tafel", -.351, -7.159, 4.124, -2.713, 1.407, 60, 16)
villa("insel", 5.107, -5.214, 8.969, -2.079, 1.263, 57)
villa("kamin", 6.332, -6.774, 9.408, -8.581, 1.554, 63, 21)
villa("bibliothek", .22, -6.328, -4.147, -8.825, 1.249, 62)
villa("flur", -.417, -5.739, -7.667, -5.56, 1.498, 55)
villa("suite", -2.817, -11.387, -4.723, -14.713, 1.235, 63)
villa("wanne", -7.734, -11.726, -8.922, -14.102, 1.047, 66)
villa("gaeste", -6.503, -8.088, -8.531, -9.894, 1.089, 69)
villa("kinder", -7.445, -3.647, -9.355, -1.727, 1.156, 66)
villa("bad", -3.362, -3.871, -4.094, -1.228, 1.175, 65)
sit(4.534, -8.441, "eigenheim_leinensofa")
villa("sofa", 8.741, -6.991, 5.746, -8.449, 1.038, 66, 14)
sit(1.47, -16.592, "eigenheim_terrassensessel")
villa("nacht", 6.195, -18.231, 2.222, -13.996, 1.269, 59, 21)
print("PASS Eigenheim rooms, garden, terrace and facades")
