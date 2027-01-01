-- The figure of the lab survives a restart. All files are replaced by a table.
local Figure = require("games.linden.labor.figure")
local Look = require("games.linden.character.look")
local read, write = storage.read, storage.write
local files, default, chosen = {}, Look.encode(Look.neutral()), Look.neutral()
chosen.hat = 2
chosen = Look.encode(chosen)
storage.read = function(key) return files[key] end
storage.write = function(key, value) files[key] = value return true end

local function start(hidden)
    local ui = {hidden = hidden, me = {state = {look = default}}}
    Figure.restore(ui)
    return ui
end

local ui = start(true)
ui.me.state.look = chosen
Figure.save(ui)
assert(not next(files), "A hidden run wrote a figure")
ui = start()
assert(ui.me.state.look == default)
ui.me.state.look = chosen
Figure.save(ui)
local key = next(files)
assert(key == "linden-lab-figure-v1" and files[key] == chosen and not next(files, key) and not ui.note)
assert(start().me.state.look == chosen and start(true).me.state.look == default)
files[key] = chosen .. "\n"
assert(start().me.state.look == chosen, "A line break at the end must not lose the figure")
for _, broken in ipairs({"", "\n", "kaputt", chosen:sub(1, 12), chosen .. " " .. chosen, chosen .. "!", "\0\255"}) do
    files[key] = broken
    assert(start().me.state.look == default, broken)
end
storage.write = function() return false end
Figure.save(ui)
assert(ui.note and ui.me.state.look == chosen)
storage.read, storage.write = read, write
print("PASS Laborfigur · Speichern, Neustart, beschädigte Datei, verdeckter Lauf")
