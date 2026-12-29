local Game = require("games.linden")
local Scene = require("engine.client.scene")
local Bench = require("tests.bench_objects")
local Templates = require("games.linden.editor.templates")
local style = setmetatable({}, {__index = require("games.linden.client")})
local world = require("engine.world").new(Game.layout)
local targets = require("games.linden.places.fishery")
local output = arg[3] or "build/fishery/views"
assert(os.ensureDirectory(output))
window.open(1280, 720, "Westhafen", true)
window.limit(0)
local scene = Scene.new(world, style, require("engine.client.fonts").new())
local time = 0
local landmarks = {"fishery_halle", "fishery_wache", "fishery_raeucherhof", "fishery_batterie", "fishery_segeldach"}

-- Use the same interaction as a visitor instead of posing the avatars by hand.
local function guests(point, seats)
    local actors = {}
    for _, spot in ipairs(seats or {}) do
        local x, z, look, model = unpack(spot)
        local p = point(x, 0, z)
        local visitor = Game.spawn(look, Templates.names[look])
        assert(not world:blocked(p.x, p.z, Game.radius), model)
        visitor.x, visitor.z, visitor.state.look = p.x, p.z, Templates.codes[look]
        actors[look] = visitor
        local verb, seat = Game.interaction(world, visitor, actors)
        assert(verb == "sit" and seat.object.shape.id == model, model)
        assert(Game.action(world, visitor, actors, "use") and visitor.state.sitting)
    end
    return actors
end

-- Camera positions use the same local axes as the placement groups.
local function view(index, name, x, z, tx, ty, tz, fov, hour, height, seats)
    local target = targets[index]
    local c, s = math.cos(target.yaw), -math.sin(target.yaw)
    local ox, oz = target.x - 8*s, target.z - 8*c
    local function point(u, h, v)
        return {x = ox + u*c + v*s, y = world:height(ox, oz) + h, z = oz - u*s + v*c}
    end
    local eye, aim = point(x, height or 1.65, z), point(tx, ty, tz)
    if not height then
        assert(not world:blocked(eye.x, eye.z, Game.radius), name .. " camera blocked")
        eye.y = world:height(eye.x, eye.z) + 1.65
    end
    local camera = {eye = eye, target = aim, yaw = math.atan2(aim.x-eye.x, eye.z-aim.z)}
    local focus = {id = 0, x = eye.x, z = eye.z}
    style.fov = fov
    world.environment = Game.environment.preview(hour or 14)
    time = time + 2
    local actors = guests(point, seats)
    scene:update(focus, actors, time, true)
    for id, actor in pairs(actors) do
        for frame = 1, 18 do scene.avatars[id]:animate(actor, time+frame/10, actors, world) end
    end
    local result = Bench.measure(scene)
    scene:render(focus, actors, camera, time+1.8)
    local stats = result()
    local expected = seats and 0 or ({mitte = 1, fern = 2})[name:match("%-(%a+)$")]
    if expected then
        local model, selected = landmarks[index]
        for item, lod in pairs(scene.objects.levels) do
            if item.shape.id == model then selected = lod end
        end
        assert(selected == expected, name .. " LOD " .. tostring(selected))
        assert(scene.objects.cache[world.objects.library[model]].model, model)
    end
    assert(not window.visible() and window.screenshot(output .. "/" .. name .. ".png"))
    window.finish()
    print(("%s  %d batches, %d triangles, LOD %d/%d/%d"):format(
        name, stats.batches, stats.triangles, unpack(stats.lod)))
end

view(1, "losflut", -10, 21, 0, 3.04, -3, 42, 15, 5.3)
view(1, "raenge", -1.6, -.37, 1.72, 1.48, -9.1, 76, 11)
view(1, "waage", 1.29, -8.67, .21, 1.76, -11.81, 61, 16)
view(1, "gebote", -.88, -2.57, 4.31, 1.12, -6.31, 63, 16, nil, {
    {2.23,-4.365,3,"fishery_rang"}, {4.24,-6.545,4,"fishery_rang"}, {6.26,-5.455,5,"fishery_rang"},
})
view(1, "losflut-mitte", -55, 82, .59, 3.54, -6.8, 17, 15, 11)
view(1, "losflut-fern", -122, 147, 0, 4, -5, 10, 14, 35)
view(2, "westgrund", -8.8, 24.9, 1.52, 5.47, -6.9, 37, 10, 4.1)
view(2, "bootsraum", .75, .73, -.39, 1.68, -8.54, 72, 15)
view(2, "slip", 10.77, -25.3, .26, 1.44, -15.36, 58, 15, 4.4)
view(2, "bereitschaft", -.46, -.77, -4.11, 1.31, -4.75, 58, 15, nil, {{-3.32,-3.39,7,"bank"}})
view(2, "westgrund-mitte", -34, -80, .68, 5.91, -7.71, 20, 15, 6.9)
view(2, "westgrund-fern", -70, -191, .58, 3.8, -8.9, 10, 13, 16)
view(3, "kielrauch", 7.7, 17.5, -.8, 3.71, -6.6, 48, 10, 4.4)
view(3, "verkauf", -6.72, .62, -5.19, 1.42, -3.25, 56, 14)
view(3, "raeucherhof", 2.35, -3.01, -.17, 1.75, -9.75, 66, 20)
view(3, "kostprobe", 5.94, .79, 4.28, 1.26, -3.64, 59, 18, nil, {
    {2.63,-2.27,5,"kneipe_barhocker"}, {2.63,-4.19,8,"kneipe_barhocker"}, {6.71,-3.77,2,"bank"},
})
view(3, "kielrauch-mitte", 42, 63, -1, 5.1, -7.3, 18, 14, 18.3)
view(3, "kielrauch-fern", -131, 135, 0, 4.4, -7.3, 10, 14, 33)
view(4, "nullwelle", -6.2, 27.1, -4.31, 8.8, -4.96, 59, 15, 5.9)
view(4, "batterie", -8.5, 9.2, -2.35, 2.08, -2.6, 62, 16)
view(4, "studio", 1.881, -2.004, -.26, 1.28, -6.932, 71, 19)
view(4, "sendung", -2.66, -4.189, .05, 1.39, -6.78, 64, 21, nil, {{.23,-5.164,6,"polizei_drehstuhl"}})
view(4, "interview", -.63, -1.86, -4.11, 1.487, -3.64, 62, 18.6, nil, {{-3.15,-3.58,3,"kneipe_polsterbank"}})
view(4, "nullwelle-mitte", -24, 63, -4.69, 10.2, -4.06, 32, 15, 29.6)
view(4, "nullwelle-fern", -102, 207, -3.2, 8.91, -4, 11, 15, 54)
view(5, "kielbruch", 6.61, 16.25, -.53, 1.966, -4.28, 44, 15, 3.27)
view(5, "unterstand", -.61, .65, .084, 1.263, -3.943, 74, 19.8)
view(5, "skat", -.179, -1.02, -.534, 1.087, -3.77, 66, 19.7, nil, {
    {-1.49,-3.11,5,"bank"}, {.711,-2.991,7,"kneipe_barhocker"},
})
view(5, "strand", -14.52, -18.18, -2.95, 2.85, -3.66, 48, 14)
view(5, "leewind", -8.97, 5.83, -6.16, 1.7, -2.61, 58, 15)
view(5, "beiboot", 2.25, -24.41, 5.57, -1.13, -29.43, 61, 17)
view(5, "kielbruch-mitte", -26, -39, 0, 2.114, -5.14, 25, 16, 5.03)
view(5, "kielbruch-fern", -110, -134, 1.36, .918, -10.13, 11, 14, 33)
view(2, "wachweg", -61, 90, -54.66, 1.55, 84.4, 51, 15)
view(2, "batteriepfad", -.49, 26.62, 4.25, 1.69, 15.33, 42, 15)
view(5, "wrackgang", 31.688, 205.75, 35.88, 2.73, 200.85, 55, 15)
