-- Fixed views of the water in several places, weathers and moments. Usage:
-- check3d sea [scene] [folder] [frames | zeit]. A frame count writes a sequence at 30 pictures per second.
-- "zeit" measures the complete frame including the GPU and the time to build a patch of coast.
local Scenes = require("tests.render_scenes")
local film = require("tests.film")
local Weather = require("games.linden.environment.weather")
local views = {
    {name = "strand-sonne", eye = {3297, 0.3, -2150}, aim = {3322, -3.2, -2085}, hour = 11, sky = "sun"},
    {name = "strand-wolken", eye = {3297, 0.3, -2150}, aim = {3322, -3.2, -2085}, hour = 14, sky = "clouds"},
    {name = "strand-sturm", eye = {3297, 0.3, -2150}, aim = {3322, -3.2, -2085}, hour = 14, sky = "rain"},
    {name = "strand-abend", eye = {3297, 0.3, -2150}, aim = {3322, -3.2, -2085}, hour = 17.9, sky = "sun"},
    {name = "strand-nacht", eye = {3297, 0.3, -2150}, aim = {3322, -3.2, -2085}, hour = 22, sky = "sun"},
    {name = "strand-nebel", eye = {3297, 0.3, -2150}, aim = {3322, -3.2, -2085}, hour = 9, sky = "fog"},
    {name = "brandung-sturm", eye = {3300, -0.6, -2100}, aim = {3340, -2.8, -2112}, hour = 15, sky = "rain"},
    {name = "gischt", eye = {3303, -1.5, -2100}, aim = {3340, -1.7, -2130}, hour = 15, sky = "rain"},
    {name = "brandung-sonne", eye = {3300, -0.6, -2100}, aim = {3340, -2.8, -2112}, hour = 15, sky = "sun"},
    {name = "kueste-oben", eye = {3270, 45, -2230}, aim = {3345, -3, -2060}, hour = 12, sky = "clouds"},
    {name = "kueste-sturm", eye = {3270, 45, -2230}, aim = {3345, -3, -2060}, hour = 12, sky = "rain"},
    {name = "westkueste", eye = {-3705, 3, -1010}, aim = {-3790, -3, -1080}, hour = 16.6, sky = "sun"},
    {name = "suedhafen", eye = {462, -0.2, 3656}, aim = {484, -2.9, 3672}, hour = 12, sky = "sun"},
    {name = "suedhafen-sturm", eye = {462, -0.2, 3656}, aim = {484, -2.9, 3672}, hour = 12, sky = "rain"},
    {name = "westhafen-nacht", eye = {-3671, 0.6, -734}, aim = {-3700, -3, -756}, hour = 22, sky = "sun"},
    {name = "see", eye = {1345, -0.6, -2390}, aim = {1420, -3, -2420}, hour = 10, sky = "sun"},
    {name = "see-regen", eye = {1345, -0.6, -2390}, aim = {1420, -3, -2420}, hour = 10, sky = "rain"},
    {name = "nordkap", eye = {-1010, 4, -6785}, aim = {-1090, -3, -6850}, hour = 9, sky = "clouds"},
    {name = "wetterfront", eye = {3299, 0.1, -2150}, aim = {3328, -3.2, -2090}, hour = 14, sky = "sun", front = "rain"},
    {name = "ozean", eye = {3310, 6, -2150}, aim = {3700, -3, -2200}, hour = 13, sky = "rain"},
}

-- A view with a second weather blends into it from the first minute on, like a front that draws near.
local function climate(game, view, seconds)
    local weather = Scenes.climate(game, view).weather
    if view.front then
        local next = Scenes.climate(game, {hour = view.hour, sky = view.front}).weather
        weather = Weather.mix(weather, next, (seconds - 63) / 14)
    end
    return game.environment.preview(view.hour, seconds, weather)
end

-- Stand far behind the camera. The third person view must not hide the shore.
local function render(client, game, view, seconds, file)
    local eye, aim = view.eye, view.aim
    local player = client.session.players[1]
    local world = client.world
    world.environment = climate(game, view, seconds)
    player.x, player.z = eye[1], eye[3]
    client.actors:update({player}, 1)
    client.scene:update(player, client.actors.visible, seconds, true)
    client.scene:render(player, client.actors.visible, {
        eye = {x = eye[1], y = eye[2], z = eye[3]}, target = {x = aim[1], y = aim[2], z = aim[3]},
        yaw = math.atan2(aim[1] - eye[1], eye[3] - aim[3]), inside = true,
    }, seconds)
    if file then assert(window.screenshot(file), "Could not write " .. file) end
    window.finish()
end

local function median(run, count)
    local times = {}
    for i = 1, count do
        local before = clock.now()
        run(i)
        times[i] = (clock.now() - before) * 1000
    end
    table.sort(times)
    return times[math.ceil(count / 10)], times[math.ceil(count / 2)]
end

local function measure(client, game, view)
    local low, middle = median(function(i)
        render(client, game, view, 60 + i / 60)
        window.syncGPU()
    end, 240)
    print(("sea scene=%s frame_p10=%.2f frame_median=%.2f"):format(view.name, low, middle))
end

return function(client, game)
    local folder, frames = arg[4] or "build/meer", tonumber(arg[5])
    assert(os.ensureDirectory(folder))
    Scenes.resize(arg[5] == "zeit" and 2560 or 1280, arg[5] == "zeit" and 1440 or 720)
    Scenes.start(client, game)
    client.scene:configure(film())
    for _, view in ipairs(views) do
        if not arg[3] or view.name:find(arg[3], 1, true) then
            for _ = 1, 40 do render(client, game, view, 60) end
            if arg[5] == "zeit" then
                measure(client, game, view)
            elseif frames then
                for i = 1, frames do
                    render(client, game, view, 60 + i / 30, ("%s/%s-%04d.png"):format(folder, view.name, i))
                end
            else
                for i, seconds in ipairs({60, 62.5, 65}) do
                    render(client, game, view, seconds, ("%s/%s-%d.png"):format(folder, view.name, i))
                end
            end
            print("PASS", view.name)
        end
    end
    if arg[5] == "zeit" then
        local Ground = require("games.linden.scenery.ground")
        local low, middle = median(function(i)
            Ground.patch({x = 3288, z = -2232 + 48 * (i % 8), size = 48, near = true}):release()
        end, 80)
        print(("sea coast_patch_p10=%.2f coast_patch_median=%.2f"):format(low, middle))
    end
end
