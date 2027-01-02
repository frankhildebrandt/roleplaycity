-- The booths on Lindenholm. They are the same as those of Klint and just as brittle.
local Frame = require("games.linden.scenery.city.frame")
local Kerbside = require("games.linden.klint.furniture.kerbside")
local Terrain = require("games.linden.island.terrain")
local Booths = {}

for i, place in ipairs({
    {"Westhafen", -3543.6, -711.2, 0}, {"Südhafen", 333.72, 3457.9, 0}, {"Oststrand", 3121.8, -2111.3, 0},
    {"Alter Markt", -29, -49.9, 0},
}) do
    local name, x, z, yaw = unpack(place)
    local model = Kerbside.model("phone")
    Booths[i] = {name = name, kind = "phone", model = model, brittle = model.brittle, seed = i,
                 x = x, y = Terrain.height(x, z), z = z, yaw = yaw, w = model[1], d = model[2], h = model[3]}
end

function Booths.populate(cell)
    for _, booth in ipairs(Booths) do
        if math.abs(cell.x - booth.x) <= 24 and math.abs(cell.z - booth.z) <= 24 then
            cell.phones = cell.phones or {}
            cell.phones[#cell.phones + 1], cell.solids[#cell.solids + 1] = booth, booth
        end
    end
end

function Booths.draw(g, cell, detail)
    if detail == 3 then return end
    for _, booth in ipairs(cell.phones or {}) do
        if not booth.fallen then booth.model.draw(Frame.new(g, cell, booth, detail), booth) end
    end
end

return Booths
