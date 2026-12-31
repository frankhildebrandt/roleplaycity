-- Eight steps of every kind of shoe on asphalt, stone and wood, straight from the mixer. The list gives the times.
local shoes = {
    {"Stiletto", 29}, {"Blockabsatz", 28}, {"Lederschuh", 10}, {"Stiefel", 14}, {"Sneaker", 2}, {"Sandale", 22}, {"Barfuß", 1, 4},
}
local places = {{"Asphalt", -108, 100}, {"Stein", 88, -5}, {"Holz", -3551, -716}}

return function(file)
    local sound, _, figure, step = require("tests.sound_scene")(audio.effects())
    local options = require("games.linden.settings.options").read()
    options.volume, options.footsteps, options.ambience, options.traffic = 9, 9, 1, 1
    sound:configure(options)
    local me, output, seconds = figure.player, assert(io.open(file, "wb")), 0
    local function run(speed)
        me.speed = speed
        step(1/60)
        assert(output:write(sound.bank.mixer:render(800)))
        seconds = seconds + 1/60
    end
    for _, place in ipairs(places) do
        for _, shoe in ipairs(shoes) do
            figure.look = {shoeCut = shoe[2], shoes = shoe[3] or 1}
            me.x, me.z = place[2], place[3]
            for _ = 1, 48 do run(0) end
            print(("%02d:%04.1f  %-8s %s"):format(seconds / 60, seconds % 60, place[1], shoe[1]))
            local feet, planted, steps = figure.motion.gait.feet, {true, true}, 0
            while steps < 8 do
                me.x, me.z = place[2], place[3]
                run(1.55)
                for i, foot in ipairs(feet) do
                    if foot.planted and not planted[i] then steps = steps + 1 end
                    planted[i] = foot.planted
                end
            end
            for _ = 1, 24 do run(0) end
        end
    end
    output:close()
    sound:close()
end
