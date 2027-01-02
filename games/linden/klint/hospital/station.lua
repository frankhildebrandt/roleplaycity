local Boards = require("games.linden.klint.fitout.boards")
local Safety = require("games.linden.klint.fitout.safety")
local Equipment = require("games.linden.klint.hospital.equipment")
local Site = require("games.linden.klint.hospital.site")
local front,top,steel = 0xd9dcd3,0xa9b0a8,0xaab0ad

-- Charts, screens and the night's printouts behind the desk, clear of the aisle the staff walk through.
local function backCounter(b)
    b:wall(24,0.45,21.36,7.6,0.9,0.5,front)
    b:box(24,0.06,21.37,7.62,0.12,0.52,0x125359)
    b:box(24,0.92,21.38,7.7,0.045,0.58,top)
    for i=0,9 do
        local x = 20.58+i*0.76
        b:box(x,0.53,21.615,0.72,0.72,0.02,front)
        b:box(x+0.24,0.76,21.635,0.15,0.018,0.02,steel)
    end
    b:part(Equipment.binders,21,0.943,21.36,0,b.floor)
    b:part(Equipment.binders,26.9,0.943,21.36,0,b.floor+3)
    for i=-1,1 do b:part(Equipment.screen,24+i*1.06,1.44,21.1,0,b.color+0x01000000) end
    b:prop("krankenhaus_tastatur_en",23.7,21.42,0,0.944)
    b:prop("krankenhaus_klemmbrett_en",24.7,21.4,-14,0.944)
    b:prop("krankenhaus_becher",25.36,21.44,0,0.944)
    b:prop("krankenhaus_tuchbox",22.5,21.4,0,0.944)
    b:box(25.86,1.07,21.36,0.42,0.25,0.38,0x565f61)
    b:box(25.86,1.2,21.44,0.3,0.012,0.26,0xf0eee5)
end

-- The west stairwell and the side of the lift shaft face the hall. They carry the boards of the ward.
local function boards(b)
    local south = Site.back+0.1
    b:part(Boards.status,32.31,0,25.6,-90,{w=2.7,h=1.3,color=b.color,seed=b.floor+2})
    b:prop("krankenhaus_uhr",32.31,25.6,-90,2.54)
    b:part(Boards.cork,13.5,0,south,0,{w=1.7,seed=b.floor+4})
    b:part(Boards.chart,15.05,0,south,0,{color=b.color,seed=b.floor})
    b:part(Safety.cabinet,17.9,0,19.6,-90)
    b:part(Safety.callPoint,17.9,0,18.9,-90)
    b:part(Safety.cabinet,30.1,0,19.6,90)
    b:part(Safety.callPoint,30.1,0,18.9,90)
    for _,x in ipairs(Site.cores) do
        Safety.exit(b,x+1,2.52,Site.start-0.16,180)
    end
end

-- Carts wait along the wall between two doors, never in front of one.
local function parked(b)
    if b.floor>4 then return end
    b:part(Equipment.linenCart,18.5,0,34.44,180,b.floor+1)
    b:solid(18.5,0.75,34.44,1.08,1.5,0.56)
    b:part(Equipment.workstation,19.6,0,34.36,180)
    b:solid(19.6,0.75,34.36,0.5,1.5,0.5)
    for i=0,1 do
        local x = 20.5+i*0.82
        b:part(Equipment.wheelchair,x,0,34.26,180)
        b:solid(x,0.48,34.26,0.62,0.95,0.9)
    end
end

return function(b)
    backCounter(b)
    boards(b)
    parked(b)
end
