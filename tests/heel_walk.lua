local setup = require("tests.sound_scene")
local ground = require("games.linden.sound.ground")
local Camera = require("engine.client.camera")
local Diagnostics = require("games.linden.admin.diagnostics")
local dry = {snow = 0, moisture = 0}
local places = {
    {"Stadtring West", -108, 100, "asphalt"},
    {"Gehweg", -113, 100, "paving"},
    {"Wiese", 500, 500, "grass"},
    {"Sandstrand", -3825, -1230, "sand"},
    {"Kiesweg", -1475, -2123.12, "gravel"},
    {"Reusenblick", -3596.4, -665, "wood", 3},
    {"Laden", 88, -5, "tile"},
    {"Werftlauf", 405.8, 3512, "metal", 3},
    {"Altstadtpflaster", 0, -42, "paving"},
    {"Vorgarten", -99, -62, "grass"},
    {"Klint Avenue", 408, 11784, "asphalt"},
    {"Klint Gehweg", 341, 11776, "paving"},
    {"Ferry Approach", 408, 11558, "asphalt"},
    {"Five Points", 40, 12773.75, "asphalt"},
    {"Parkwiese", 376, 12040, "grass"},
    {"Parkallee", 408, 12040, "paving"},
    {"Basketballfeld", 436, 12096, "asphalt"},
    {"Beckenrand", 448, 11880, "gravel"},
    {"Brunnenplatz", 420, 11986, "paving"},
    {"Laufweg", 475, 12000, "gravel"},
    {"KCPD Rasen", 658, 12055, "grass"},
    {"KCPD Beton", 658, 12049, "paving"},
    {"Ashbank Garten", 1005.6, 11750.4, "grass"},
    {"Ashbank Terrasse", 1005.6, 11755.6, "paving"},
    {"Beacon Drive", 341, 11619, "asphalt"},
    {"Civic Parkdeck", 245, 11949, "paving"},
    {"Klint Fliesen", 341, 11768, "tile"},
    {"Klint Dielen", -226, 11861, "wood"},
    {"Civic Außentreppe", -117.6, 11951.95, "metal"},
    {"Talstraße", 674.7, -1604, "paving"},
    {"Fischerweg", -3473, -695.8, "paving"},
    {"Parkauffahrt", 492, 12150, "asphalt"},
    {"Crown Walk", 735, 12584, "paving"},
    {"Startbahn", 0, 13255, "asphalt"},
    {"Rollweg", 10, 13185, "asphalt"},
    {"Vorfeld", 20, 13148, "paving"},
    {"Frachtstraße", -235, 13134, "asphalt"},
    {"Frachthof", -240, 13148, "paving"},
    {"Flugplatzrasen", 0, 13200, "grass"},
    {"Flugfeldweg Anfang", 84, 13110, "paving"},
    {"Flugfeldweg Mitte", 93.5, 13123.5, "paving"},
    {"Flugfeldweg Ende", 103, 13132, "paving"},
    {"South Sands", 870, 13008, "sand"},
    {"Strand West", 690, 12990, "sand"},
    {"Strand Ost", 1186, 12872, "sand"},
    {"Strand Nordost", 1262, 12780, "sand"},
    {"Strandsteg", 862, 12965, "wood"},
    {"Strandrampe", 882, 12998, "wood"},
    {"Sonnendeck", 876, 12992, "wood"},
    {"Strandbar", 876.4, 12990.2, "wood"},
    {"Stranddusche", 890.2, 12999.6, "paving"},
    {"South Reach", 861.5, 12946, "paving"},
    {"Dünengras", 845, 12962, "grass"},
}
local labels = {asphalt = "Asphalt", paving = "Pflaster/Beton", tile = "Fliesen", wood = "Holz", metal = "Metall",
    grass = "Gras", sand = "Sand", gravel = "Kies"}

-- The debug display names the same ground that the steps were just heard on.
local function displayed(world, player)
    local camera = Camera.new()
    camera:place(world, player)
    for _, row in ipairs(Diagnostics.read({me = player, world = world, camera = camera, inbox = {admin = {version = "Test"}}})) do
        if row[1] == "Boden" then return row[2]:match("^(.-) · ") end
    end
end

-- Walk in place so every contact lands on the same material, even on a narrow pavement.
return function(file)
    local output = file and assert(io.open(file, "wb"))
    local seconds, count = 0, output and 8 or 1
    for _, shoe in ipairs({{251,"pin"}, {28,"block"}}) do
        local mixer = audio.effects()
        local sound, client, figure, step = setup(mixer, 2, shoe[1])
        local bank, player, motion = sound.bank, figure.player, figure.motion
        bank.steps, bank.nature, bank.cars = 1, 0, 0
        local play, events = bank.play, {}
        function bank:play(group, name, ...)
            if group == "steps" then events[#events+1] = name end
            return play(self, group, name, ...)
        end
        local function run(speed)
            player.speed = speed
            step(1/60)
            local pcm = mixer:render(800)
            if output then assert(output:write(pcm)) end
            seconds = seconds + 1/60
        end
        for _, place in ipairs(places) do
            local name, x, z, floor, level = unpack(place)
            player.x, player.z, player.state.floor = x, z, level or 0
            for _ = 1, 36 do run(0) end
            events = {}
            local start = seconds
            local strikes = 0
            while strikes < count do
                player.z = z+1.55/60
                local before = #events
                run(1.55)
                if #events > before and not events[#events]:match("^ball") then strikes = strikes+1 end
                assert(seconds-start < 6, "Missing steps at " .. name)
            end
            for _ = 1, 24 do run(0) end
            local loose = floor == "grass" or floor == "sand" or floor == "gravel"
            local expected = loose and floor or shoe[2] .. floor .. ",ball" .. floor
            assert(table.concat(events, ",") == (expected .. ","):rep(count-1) .. expected,
                   name .. " expected " .. expected .. ", played " .. table.concat(events, ","))
            local shown = displayed(client.world, player)
            assert(shown == labels[floor], ("%s displays %s instead of %s"):format(name, tostring(shown), labels[floor]))
            if output then
                local found = ground(client.world, x, z, motion.ground, level or 0, motion.openAir, dry)
                print(("%02d:%04.1f %-18s %8.2f %9.2f %-8s %-8s %-6s %s"):format(
                    start/60, start%60, name, x, z, floor, found, shoe[2], expected))
            end
        end
        sound:close()
    end
    if output then output:close() end
end
