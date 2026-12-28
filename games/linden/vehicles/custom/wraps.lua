local Tiles = require("games.linden.vehicles.custom.tiles")
local Colour = require("games.linden.vehicles.custom.colour")
local Wraps = {names = {"Ohne"}}

local function lanes(p, colour, ink)
    p:bar(ink, 0,0,1,0.17)
    p:bar(colour, 0,0.23,1,0.79)
    p:bar(ink, 0,0.85,1,0.94)
end

local function surf(p, colour, ink, tint)
    p:base(colour)
    local n = math.min(5, math.ceil(p.width/0.48))*8
    local y = 0.48
    for i = 1, n do
        local v, l, r = 0.48+0.24*math.sin(i*math.pi/4), (i-1)/n, i/n
        p:patch(ink, l,y, r,v, r,v+0.16, l,y+0.16)
        p:patch(tint, l,0, r,0, r,v-0.09, l,y-0.09)
        y = v
    end
end

local function spark(p, colour, ink, tint)
    p:base(ink)
    p:bar(colour, 0,0.37,0.32,0.63)
    p:patch(colour, 0.32,0.37, 0.456,0.66, 0.456,1, 0.32,0.63)
    p:patch(tint, 0.456,0.66, 0.544,0, 0.544,0.34, 0.456,1)
    p:patch(colour, 0.544,0, 0.68,0.37, 0.68,0.63, 0.544,0.34)
    p:bar(colour, 0.68,0.37,1,0.63)
end

local function sprint(p, colour, ink, tint)
    p:patch(ink, 0,0, 0.84,0, 1,0.94)
    p:patch(colour, 0,0.19, 0.706,0.68, 0.755,1, 0,1)
    p:patch(tint, 0.766,0.746, 0.928,1, 0.812,1)
end

local function pulse(p, colour, ink, tint)
    p:base(colour)
    local n = math.min(34, math.ceil(p.width/0.045))
    for i = 0, n-1 do
        local h = 0.06+0.39*math.abs(math.sin(i*0.83)*math.cos(i*0.17))
        p:bar(i%3 == 1 and tint or ink, (i+0.15)/n,0.5-h,(i+0.85)/n,0.5+h)
    end
end

local function skyline(p, colour, ink, tint)
    p:base(colour)
    local n = math.min(24, math.ceil(p.width/0.091))
    for i = 0, n-1 do
        local h = 0.28+(i*7%11)*0.041
        p:bar(i%4 == 1 and tint or ink, i/n,0,(i+1)/n,h)
        if i%4 == 0 then
            p:bar(ink, (i+0.23)/n,h,(i+0.46)/n,h+0.24)
        elseif i%4 == 2 then
            p:patch(ink, i/n,h, (i+1)/n,h, (i+0.5)/n,h+0.19)
        end
    end
end

local function flames(p, colour, ink)
    p:base(ink)
    local n = math.min(9, math.ceil(p.width/0.21))
    for i = 0, n-1 do
        local l, r = i/n, (i+1)/n
        local tip, h = (i+0.86)/n, 0.97-0.16*(i%3)
        p:patch(colour, l,0, (i+0.33)/n,0, (i+0.46)/n,0.38, l,0.18)
        p:patch(0xff9b27, (i+0.33)/n,0, (i+0.65)/n,0, tip,h, (i+0.46)/n,0.38)
        p:patch(0xfaf0a7, (i+0.65)/n,0, r,0, r,0.18, (i+0.84)/n,0.46)
    end
end

local patterns = {
    {"Doppelspur", lanes}, {"Startflagge", Tiles.checks}, {"Fischgrät", Tiles.chevrons},
    {"Brandung", surf}, {"Blitzkante", spark}, {"Eisbruch", Tiles.ice}, {"Waben", Tiles.honeycomb},
    {"Köpergewebe", Tiles.twill}, {"Sprintkeil", sprint}, {"Klangband", pulse},
    {"Hafensilhouette", skyline}, {"Sternennacht", Tiles.stars}, {"Raumwürfel", Tiles.cubes},
    {"Flammen", flames}, {"Blattwerk", Tiles.leaves},
}
for i, pattern in ipairs(patterns) do Wraps.names[i+1] = pattern[1] end

function Wraps.draw(panel, index, colour)
    local ink = Colour.contrast(colour)
    patterns[index-1][2](panel, colour, ink, Colour.mid(colour, ink))
end

return Wraps
