local Stations = require("games.linden.island.stations")
local B = require("games.linden.scenery.stations.brand")
local Prints = require("games.linden.scenery.prints")
local Posters = {}

-- One local booking per workshop. The opposite wall stays clear.
local bookings = {
    fjord_nordwall = {1, -1}, fjord_westbogen = {2, 1}, fjord_suedhafen = {5, 1},
    fjord_kamm = {6, -1}, fjord_forst = {4, 1}, fjord_silbersee = {3, -1}, fjord_oststrand = {7, 1},
}

function Posters.draw(frame, site)
    local s = bookings[site.id][2]
    local k = frame:at(17.4,1.87,s*6.205,s == 1 and 0 or 180)
    k:box(0,0,0, 4.12,2.794,0.038,B.metal)
    k:box(0,0,0.026, 4.016,2.695,0.038,B.black)
    if k.detail > 0 then return end
    for side = -1, 1, 2 do
        k:box(0,1.372*side,0.013, 4.126,0.043,0.117,B.ink)
    end
end

function Posters.label(fonts, sign, site)
    local index, s = unpack(bookings[site.id])
    local x, z = Stations.point(site,17.4,s*6.267)
    Prints.poster(fonts, index, x, site.y+1.87, z, 3.9, site.yaw+(s == 1 and 0 or math.pi))
    for side = -1, 1, 2 do
        sign(site.name, 17.4, 3.931, side*6.251, 0.323, side == 1 and 0 or 180, B.ice)
    end
end

return Posters
