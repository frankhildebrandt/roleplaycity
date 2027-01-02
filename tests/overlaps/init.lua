-- ./build/overlap-scan <ziel> ... walks the island without a window and lists places for later polishing.
-- See docs/ueberlappungen.md.
package.path = "./?.lua;./?/init.lua"
io.stdout:setvbuf("line")

local options = {radius = 40, sicht = 20, jobs = 0, bilder = 12, ordner = "build/ueberlappungen"}
local switches = {alles = true}
local names = {}
do
    local i = 1
    while arg[i] do
        local name = arg[i]:match("^%-%-([%w_]+)$")
        if not name then
            names[#names+1] = arg[i]
        elseif switches[name] then
            options[name] = true
        else
            i = i+1
            local value = assert(arg[i], "Wert fehlt für --" .. name)
            options[name] = type(options[name]) == "number" and assert(tonumber(value), "Zahl erwartet für --" .. name) or value
        end
        i = i+1
    end
end

if #names == 0 then
    print([[
overlap-scan <ziel> ...            Umgebung von Orten ablaufen, etwa: kai markt klintseide
overlap-scan "Stadtring West"      eine Straße entlanggehen
overlap-scan 12,-40                um eine Koordinate, mit 12,-40:80,-40 eine Strecke
overlap-scan insel:lindenholm      alle Ziele einer Insel, auch insel:klint oder alle
overlap-scan ziele                 Ziele und Straßen auflisten
overlap-scan check                 den Prüfer selbst testen

--radius 40   Meter um ein Ziel        --sicht 20   Meter, aus denen eine Stelle zählt
--bilder 12   Bilder je Art            --jobs 4     Prozesse nebeneinander
--ordner ...  Ziel des Berichts        --alles      auch Teile desselben Bauwerks]])
    return
end
if names[1] == "check" then return require("tests.overlaps.check") end
if names[1] == "ziele" then
    local Atlas = require("games.linden.island.atlas")
    for _, island in ipairs(Atlas.islands) do
        for _, group in ipairs(island.groups) do
            print(island.name .. " · " .. group.name)
            for _, target in ipairs(group.targets) do print(("  %-22s %s"):format(target.id, target.name)) end
        end
    end
    print("Straßen")
    for _, road in ipairs(Atlas.roads) do print("  " .. road.name) end
    return
end
require("tests.overlaps.tour").run(names, options)
