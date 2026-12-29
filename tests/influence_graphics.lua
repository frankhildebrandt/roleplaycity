local Actors = require("engine.client.actors")
local Catalog = require("games.linden.influence.catalog")
local Options = require("games.linden.settings.options")
local Scenes = require("tests.render_scenes")
local warmup, frames, rounds, step = 6, 24, 7, 1 / 60

local function scene(name)
    for _, item in ipairs(Scenes.list) do if item.name == name then return item end end
    error("Unknown scene " .. name)
end

-- A fresh actor appears in the middle of the effect, so a picture needs no ten seconds of fading in.
local function affect(client, index)
    client.session.players[1].state.influence = index
    client.actors = Actors.new(client.style.snap)
    client.actors:update(client.session.players, 1)
end

local function configure(client, values, vision)
    values.vision = vision
    client.scene:configure(Options.graphics(values))
end

local function captures(client, game, values)
    os.ensureDirectory("build/rausch")
    for _, name in ipairs({"kai-mittag", "strasse-nacht", "cafe"}) do
        Scenes.enter(client, game, scene(name))
        affect(client)
        configure(client, values, 2)
        Scenes.settle(client)
        client:render(100, ("build/rausch/%s-0-nuechtern.png"):format(name))
        for index, kind in ipairs(Catalog) do
            for vision, title in ipairs({"reduziert", "voll"}) do
                configure(client, values, vision)
                affect(client, index)
                client:render(100, ("build/rausch/%s-%d-%s-%s.png"):format(name, index, kind.id, title))
            end
        end
    end
    client:action("phone")
    client:render(100, "build/rausch/telefon.png")
    client.hud:dismiss()
    client:action("settings")
    client.settings.page = 2
    client:render(100, "build/rausch/einstellungen.png")
end

local function median(list)
    table.sort(list)
    return list[math.ceil(#list / 2)]
end

-- Alternate the variants, so a busy machine affects all of them alike.
local function timing(client, game, values)
    assert(window.syncGPU(), "Timing requires GPU synchronization")
    local variants = {{"nuechtern"}}
    for index, kind in ipairs(Catalog) do variants[index+1] = {kind.id, index} end
    configure(client, values, 2)
    for _, name in ipairs({"kai-mittag", "strasse-nacht", "cafe"}) do
        Scenes.enter(client, game, scene(name))
        affect(client)
        Scenes.settle(client)
        local times, now, line = {}, 100, {}
        for i in ipairs(variants) do times[i] = {} end
        for round = 1, rounds do
            for i = 1, #variants do
                local pick = round % 2 == 1 and i or #variants + 1 - i
                affect(client, variants[pick][2])
                for frame = 1, warmup + frames do
                    now = now + step
                    window.syncGPU()
                    local before = clock.now()
                    client:render(now)
                    window.syncGPU()
                    if frame > warmup then table.insert(times[pick], (clock.now() - before) * 1000) end
                end
            end
        end
        for i, variant in ipairs(variants) do line[i] = ("%s=%.2f"):format(variant[1], median(times[i])) end
        print("rausch " .. name .. " ms " .. table.concat(line, " "))
    end
end

-- check3d rausch [zeit [gross]]. Pictures of every effect go to build/rausch, "zeit" measures whole frames instead.
return function(client, game)
    local big = arg[4] == "gross"
    Scenes.resize(big and 2560 or 1280, big and 1600 or 800)
    Scenes.start(client, game)
    local values = Options.read()
    if arg[3] == "zeit" then timing(client, game, values) else captures(client, game, values) end
    print("PASS rausch")
end
