local Scenes = require("tests.render_scenes")
local Options = require("games.linden.settings.options")
-- The visible sky and the light of windows take nine frames to settle.
local warmup, frames, rounds, dt = 10, 24, 5, 1 / 60
local sizes = {klein = {1280, 800}, gross = {2560, 1600}}
local picks = {
    "kai-mittag", "kai-regen", "stadt", "nebel", "cafe", "strasse-nachtregen", "salon-aussen", "baudi-aussen",
    "personen-nacht", "leuchtturm-nacht", "kai-nachtnebel", "salon-nacht",
}
-- Every effect is measured with and without its own switch. Bloom shows most with glowing surfaces.
local variants = {
    {"effizient"}, {"hdr", "hdr"}, {"flaechen", "emission"}, {"glanz", "polish"},
    {"hdr+flaechen", "hdr", "emission"}, {"hdr+flaechen+schein", "hdr", "emission", "bloom"},
    {"hdr+stimmung", "hdr", "grading"}, {"hdr+kegel", "hdr", "shafts"},
    {"wolken", "clouds"}, {"haut", "scatter"}, {"hdr+umgebung", "hdr", "occlusion"}, {"hdr+abprall", "hdr", "bounce"},
    {"hdr+spiegel", "hdr", "polish", "mirrors"},
    {"hdr+dampf", "hdr", "steam"},
    {"hdr+auge", "hdr", "iris"},
    {"hdr+wolken", "hdr", "billows"},
    {"hdr+strahlen", "hdr", "sunrays"},
    {"hdr+tiefe", "hdr", "relief"},
    {"hdr+spuren", "hdr", "tracks"},
    {"hdr+abprall+kanten", "hdr", "bounce", "chipped"},
    {"hdr+weich", "hdr", "penumbra"},
    {"hdr+fenster", "hdr", "windows"},
    {"hdr+tageslicht", "hdr", "daylight"},
    {"hdr+bogen", "hdr", rainbow = true},
    {"hdr+milch", "hdr", milkyway = true},
    {"hdr+gras", "hdr", grass = true},
    {"hdr+fahrzeuge", "hdr", "polish", grime = true},
    {"hdr+glanz", "hdr", "polish"},
    {"hdr+scheiben", "hdr", "polish", "mirrors", "raindrops"},
    {"hdr+spiegel", "hdr", "polish", "mirrors"},
    {"hdr+laub", "hdr", drift = true},
    {"hdr+heller", "hdr", "highlights"},
    {"hdr+schnee", "hdr", snow = 1},
    {"hdr+fokus", "hdr", focus = 1},
    {"hdr+hitze", "hdr", heat = true},
    {"hdr+falten", "hdr", "folds"},
    {"hdr+wasser", "hdr", wakes = true},
    {"hdr+ablauf", "hdr", runoff = true},
    {"alles bisher", "hdr", "emission", "bloom", "grading", "shafts", "polish"},
    {"alles", "hdr", "emission", "bloom", "grading", "shafts", "polish", "occlusion", "clouds", "scatter", "bounce",
     "mirrors", "skyline", "steam", "iris", "billows", "sunrays", "relief", "tracks", "chipped",
     "penumbra", "windows", "daylight", "raindrops", "folds", grass = true, grime = true, rainbow = true, milkyway = true, drift = true, heat = true, wakes = true, runoff = true},
}
local complete = variants[#variants]
-- The edge filters and resolutions are measured with every effect, as they are played.
for _, step in ipairs({{"aus", 0, 1}, {"smaa", 2, 1}, {"taa", 3, 1}, {"taa 77 %", 3, 0.77}, {"taa 67 %", 3, 0.67},
                       {"fxaa 150 %", 1, 1.5}}) do
    local variant = {grass = true, grime = true, rainbow = true, milkyway = true, drift = true, heat = true, wakes = true, runoff = true, unpack(complete)}
    variant[1], variant.edges, variant.scale = "alles " .. step[1], step[2], step[3]
    table.insert(variants, variant)
end

-- RPC_VARIANTS names the ones to compare, for example "hdr,hdr+dampf". They are few, so they get more rounds or RPC_ROUNDS.
local chosen = os.getenv("RPC_VARIANTS")
if chosen then
    local wanted = {}
    for name in chosen:gmatch("[^,]+") do wanted[name] = true end
    for i = #variants, 1, -1 do
        if not wanted[variants[i][1]] then table.remove(variants, i) end
    end
    rounds = tonumber(os.getenv("RPC_ROUNDS") or 25)
end

local function configure(client, values, variant)
    local graphics = Options.graphics(values)
    for name in pairs(graphics.film) do graphics.film[name] = false end
    for i = 2, #variant do graphics.film[variant[i]] = true end
    for _, name in ipairs({"grass", "grime", "rainbow", "milkyway", "drift", "heat", "wakes", "runoff"}) do graphics[name] = variant[name] or false end
    graphics.focus = variant.focus or 0
    graphics.antialias, graphics.scale = variant.edges or 1, variant.scale or 1
    client.scene:configure(graphics)
    if client.world.environment then client.world.environment.snow = variant.snow or 0 end
end

local function median(values)
    table.sort(values)
    return values[math.ceil(#values / 2)]
end

-- Alternate the variants within a scene, so a busy or throttled machine affects all of them alike.
local function measure(client, game, scene, values, times)
    Scenes.enter(client, game, scene)
    Scenes.settle(client)
    local now = 0
    for round = 1, rounds do
        for i = 1, #variants do
            local pick = round % 2 == 1 and i or #variants + 1 - i
            configure(client, values, variants[pick])
            for frame = 1, warmup + frames do
                now = now + dt
                window.syncGPU()
                local before = clock.now()
                client:render(now)
                window.syncGPU()
                if frame > warmup then table.insert(times[pick], (clock.now() - before) * 1000) end
            end
        end
    end
end

-- check3d effekte [klein|gross] [graphics level 1 to 3] [scene]
return function(client, game)
    local width, height = unpack(sizes[arg[3] or "gross"])
    local level = tonumber(arg[4] or 3)
    Scenes.resize(width, height)
    Scenes.start(client, game)
    local values = Options.read()
    values.range, values.detail, values.rays = level, level, level
    configure(client, values, variants[1])
    assert(window.syncGPU(), "Timing requires GPU synchronization")
    window.pretendHeadroom(4)
    local sums = {}
    for i = 1, #variants do sums[i] = 0 end
    local count = 0
    for _, scene in ipairs(Scenes.list) do
        local wanted = arg[5] and scene.name == arg[5]
        for _, name in ipairs(arg[5] and {} or picks) do wanted = wanted or scene.name == name end
        if wanted then
            local times, line = {}, {}
            for i = 1, #variants do times[i] = {} end
            measure(client, game, scene, values, times)
            for i, list in ipairs(times) do
                local ms = median(list)
                sums[i], line[i] = sums[i] + ms, ("%s=%.2f"):format(variants[i][1], ms)
            end
            count = count + 1
            print("effekte scene=" .. scene.name .. " " .. table.concat(line, " "))
            io.flush()
        end
    end
    assert(count > 0, "Unknown scene")
    for i, variant in ipairs(variants) do
        print(("effekte %-22s mean_median=%.3f ms  %+.3f ms"):format(variant[1], sums[i]/count, (sums[i]-sums[1])/count))
    end
    io.flush()
    os.exit(0)
end
