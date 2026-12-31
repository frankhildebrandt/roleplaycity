local Horizon = require("games.linden.scenery.horizon")
local Lawns = require("engine.client.lawns")
local Presets = require("games.linden.settings.presets")
local Options = require("games.linden.settings.options")
local Scenes = require("tests.render_scenes")
local Shelf = require("engine.client.shelf")
local Tiles = require("engine.client.tiles")
local film = require("tests.film")
-- check3d world_cache [graphics level]. Jumps between places with and without the directory in RPC_WORLD_CACHE. Prints
-- how long the first complete view takes and compares the pictures byte by byte. The generator runs twice, so a
-- difference that has nothing to do with the baked world shows as well.
local places = {
    {name = "kai", x = 2, z = 12, yaw = 4.83, pitch = 0.038, hour = 12, sky = "sun"},
    {name = "forst", x = -2894, z = -2480, yaw = 0.44, pitch = 0.01, hour = 13, sky = "sun"},
    {name = "klint", x = 384, z = 12336, yaw = 0.4, pitch = 0.02, hour = 12, sky = "sun"},
    {name = "klint-nachtregen", x = 384, z = 12336, yaw = 2.2, pitch = 0.02, hour = 22, sky = "rain"},
}
local output = "build/weltcache"

local function read(path)
    local file = assert(io.open(path, "rb"))
    local text = file:read("*a")
    file:close()
    return text
end

return function(client, game)
    local baked = assert(client.baked, "Set RPC_WORLD_CACHE to a baked directory")
    client.baked = nil
    assert(os.ensureDirectory(output))
    local values, level = Options.read(), tonumber(arg[3] or 2)
    Presets.apply(values, level)
    Scenes.resize(1280, 800)
    Scenes.start(client, game)
    client.scene:configure(film(values))
    local answers, take = {}, Shelf.take
    function Shelf:take(...)
        local job = take(self, ...)
        if job ~= "waiting" then answers[job and "baked" or "built"] = (answers[job and "baked" or "built"] or 0) + 1 end
        return job
    end
    local scene, scenery, failed = client.scene, client.style.scenery, false

    -- Forget the whole static world, then enter the place as if after a long journey.
    local function visit(place, source, name)
        scene.tiles:release()
        scene.tiles = Tiles.new(client.world.grid, scenery, source)
        scene.horizon, scene.lawns = Horizon.new(source), Lawns.new(scenery.lawn, source)
        collectgarbage()
        collectgarbage()
        answers = {}
        Scenes.enter(client, game, place)
        assert(window.syncGPU())
        local start = clock.now()
        client:render(0)
        assert(window.syncGPU())
        local first = (clock.now() - start) * 1000
        Scenes.settle(client)
        local path = ("%s/%s-%d-%s.png"):format(output, place.name, level, name)
        client:render(0, path)
        return first, read(path)
    end

    for _, place in ipairs(places) do
        visit(place, nil, "live")
        local live, picture = visit(place, nil, "live")
        local _, again = visit(place, nil, "nochmal")
        local first, copy = visit(place, baked, "baked")
        local counts = answers
        print(("%s level %d first view live %.0f ms, baked %.0f ms, %d meshes from the disk, %d built, picture %s, repeated generator %s")
            :format(place.name, level, live, first, counts.baked or 0, counts.built or 0,
                    copy == picture and "identical" or "DIFFERENT", again == picture and "identical" or "DIFFERENT"))
        io.flush()
        failed = failed or copy ~= picture and again == picture
    end
    Shelf.take = take
    assert(not failed, "The baked world looks different")
end
