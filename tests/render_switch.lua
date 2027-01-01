local Scenes = require("tests.render_scenes")
local Options = require("games.linden.settings.options")
local Presets = require("games.linden.settings.presets")
local sizes = {klein = {1280, 800}, gross = {2560, 1600}}
local rounds, frames, rest = 10, 16, 26

-- Other work only ever adds time, so the quicker frames tell more than the middle ones.
local function quick(values)
    table.sort(values)
    return values[math.ceil(#values / 5)]
end

-- Take turns with and without one option, so other work on the computer disturbs both sides alike.
-- check3d switch [option] [scene] [graphics level] [klein|gross] [other people]
return function(client, game)
    local key, name, level = arg[3], arg[4], tonumber(arg[5] or 2)
    Scenes.resize(unpack(sizes[arg[6] or "klein"]))
    Scenes.start(client, game)
    local graphics = {}
    for side = 1, 2 do
        local values = Options.read()
        Presets.apply(values, level)
        values[key] = side
        graphics[side] = Options.graphics(values)
    end
    local found
    for _, scene in ipairs(Scenes.list) do
        if scene.name == name then found = scene end
    end
    assert(found, "Unknown scene").guests = tonumber(arg[7]) or found.guests
    Scenes.enter(client, game, found)
    client.scene:configure(graphics[2])
    Scenes.settle(client)
    local cpu, total, now = {{}, {}}, {{}, {}}, 0
    for round = 1, 2 * rounds do
        local side = round % 2 + 1
        client.scene:configure(graphics[side])
        for frame = 1, rest + frames do
            now = now + 1 / 60
            window.syncGPU()
            local before = clock.now()
            client:render(now)
            local submitted = clock.now()
            window.syncGPU()
            if frame > rest then
                table.insert(cpu[side], (submitted - before) * 1000)
                table.insert(total[side], (clock.now() - before) * 1000)
            end
        end
    end
    print(("%s %s: cpu %.2f -> %.2f ms, frame %.2f -> %.2f ms"):format(
        name, key, quick(cpu[1]), quick(cpu[2]), quick(total[1]), quick(total[2])))
    os.exit(0)
end
