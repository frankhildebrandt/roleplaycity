local Look = require("games.linden.character.look")
local Figure = {}

-- Account profiles are named "linden-v<number>-<name in hex>", so no player name can ever reach this key.
local key = "linden-lab-figure-v1"

-- Put the last confirmed look back on. A missing, broken or outdated file leaves the default figure.
function Figure.restore(ui)
    if ui.hidden then return end
    local code = (storage.read(key) or ""):match("^(%S+)%s*$")
    if Look.valid(code) then ui.me.state.look = code end
end

-- Keep the confirmed look for the next start. Hidden runs never touch the disk.
function Figure.save(ui)
    if ui.hidden or storage.write(key, ui.me.state.look) then return end
    ui.note = "Figur konnte nicht gespeichert werden. Sie gilt nur bis zum Ende des Labors."
end

return Figure
