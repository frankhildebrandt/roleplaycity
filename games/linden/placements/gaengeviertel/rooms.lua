local Clubs = require("games.linden.placements.gaengeviertel.clubs")
local Homes = require("games.linden.placements.gaengeviertel.homes")
local Rooms = {}

local function pendant(put, light, x, z, height, colour)
    local item = put("kneipe_haengelampe", x, z, 0, height-.019)
    light(item, -.956, 0, 5.12, colour or 0xffd095, .92)
end

function Rooms.seilerei(put, light)
    Clubs.ropewalk(put)
    Homes.flat(put, light)
    for _, x in ipairs({-5.79, -2.569, 3.15, 6.37}) do pendant(put, light, x, -2.82, 3.74) end
    for _, x in ipairs({-5.865, -.433, 3, 6.44}) do pendant(put, light, x, -7.76, 3.74) end
end

function Rooms.blechwerk(put, light)
    Clubs.works(put)
    for _, x in ipairs({.19, 3.76}) do
        for _, z in ipairs({-2.25, -6.04}) do
            pendant(put, light, x, z, 4.09, 0xd9edff)
        end
    end
    pendant(put, light, -3.45, -3.03, 4.09)
    pendant(put, light, -3.56, -7.32, 4.09)
end

function Rooms.wohnhaus(put, light)
    Homes.house(put, light)
    for _, x in ipairs({-2.89, 2.52}) do
        for _, z in ipairs({-2.32, -6.57}) do
            pendant(put, light, x, z, 3.21)
        end
    end
end

return Rooms
