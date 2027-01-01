local Vehicles = require("games.linden.klint.motors.vehicles")
local Workshop = require("games.linden.klint.motors.workshop")
local M = require("games.linden.scenery.materials")
local Trade = {}
local iron = M.iron+0x303a3e
local palette = {0x617988,0xb33e29,0xd7d1b4,0x26373e,0x538679,0xc17a36,0x393e53,0x864238}

local function reception(b,x,z)
    b:prop("autohaus_verkaufstheke",x,z)
    b:prop("autohaus_terminal",x-0.91,z,0,1.088)
    b:prop("autohaus_schluessel",x+1.36,z+0.08,14,0.814)
    b:prop("autohaus_sessel",x-0.91,z-1.21)
end

local function consultation(b,x,z)
    b:prop("autohaus_teppich",x,z)
    b:prop("autohaus_beratungstisch",x,z,0,0.015)
    b:prop("autohaus_lackfaecher",x,z,26,0.776)
    for s=-1,1,2 do b:prop("autohaus_sessel",x+s,z,-90*s,0.015) end
end

-- Marked bays along the yard. The cars on offer are real ones, see klint/parked.lua.
local function stock(b,side,count)
    for i=1,count do
        b:box(side*30,0.011,0.6-i*4.12-1.88,6.42,0.007,0.093,M.chalk+0xe3dbc6,1)
    end
end

function Trade.new(b,p)
    local z = p.front-5.3
    stock(b,1,5)
    b:prop("autohaus_stele",-5.2,-2.5,-11)
    b:prop("autohaus_felgendisplay",-8.23,p.front-20.4)
    b:prop("autohaus_lackwand",-10.8,p.front-20.4)
    b:prop("autohaus_prospektstaender",3.42,z+1.42)
    for _,h in ipairs({0.514,0.869,1.224}) do b:prop("autohaus_prospekt",3.42,z+1.52,0,h) end
    for s=-1,1,2 do
        b:prop("autohaus_ringlicht",s*7.16,z,0,4)
        b:box(s*7.16,5.646,z,0.047,1.53,0.047,iron,1)
        b:light(s*7.16,3.8,z,6,0xffe6c6,0.88)
        b:prop("autohaus_kuebel",s*3.17,p.front+1.42)
        b:prop("autohaus_strandhafer",s*3.17,p.front+1.42,0,0.7145)
    end
    for s=-1,1,2 do consultation(b,s*7.15,z) end
    consultation(b,-7.15,z-8.12)
    reception(b,7.64,z-7.17)
end

local cordHeight = 7.72
local function pennants(k,x,z)
    if k.detail>1 then return end
    local shades = {0xe8a04a,0xfff0d7,0x45afaa,0xb34238}
    for i=0,30 do
        local a,c = x-15.5+i,x-14.5+i
        local h = cordHeight-0.69*math.sin(math.pi*i/31)
        local t = cordHeight-0.69*math.sin(math.pi*(i+1)/31)
        k:rod(a,h,z,c,t,z,0.018,iron)
        local ink = shades[i%4+1]
        k:hem(math.min(h,t), function()
            k:tri(a,h,z,a+0.44,h-0.77,z+0.12,c-0.14,t,z,ink)
            k:tri(c-0.14,t,z,a+0.44,h-0.77,z+0.12,a,h,z,ink)
        end)
    end
end

function Trade.used(b,p)
    for s=-1,1,2 do
        stock(b,s,8)
        for _,u in ipairs({3.7,34.7}) do
            b:wall(s*u,cordHeight/2,-2.3,0.13,cordHeight,0.13,iron)
        end
        b:part(pennants,s*19.2,-2.3)
    end
    for _,x in ipairs({-9.17,5.81,12.53}) do b:prop("autohaus_preisaufsteller",x,-3.39) end
    reception(b,-7,p.front-7)
    consultation(b,7,p.front-7.8)
    b:prop("autohaus_felgendisplay",8,p.front-20.4)
end

function Trade.salvage(b,p)
    b:prop("story_magnetkran",-7.25,-13,90)
    b:prop("story_metall",-7.25,-26.8,90)
    b:prop("story_sortierband",7.58,-24,-90)
    b:prop("story_waage",17,-10,90)
    b:prop("story_anzeige",12.96,-15,37)
    for s=-1,1,2 do
        b:prop("story_bergeisen",s*28,-31,90*s)
        b:prop("story_reifen",s*29,-6)
        b:prop("story_metall",s*8.46,-40,72*s)
        for i=1,3 do
            Vehicles.stack(b,s*30,-8-i*4,90*s,palette[4+s+i])
        end
        for i=1,3 do b:prop("story_metall",s*30,-37-i*9,88*s) end
        b:wall(s*12,3,-29,0.22,6,0.22,iron)
        b:box(s*12,6,-29,1.29,0.28,0.75,iron)
        b:box(s*12,5.847,-29,1.19,0.049,0.625,0x18ffdb9c)
        b:light(s*12,5.56,-29,15,0xffdb9c,1.52)
    end
    reception(b,-7.62,p.front-7)
    b:prop("ganghof_werkbank",8.8,p.front-19.96)
    Workshop.rack(b,8.4,p.front-5.3)
end

function Trade.recovery(b,p)
    stock(b,-1,7)
    reception(b,-7.21,p.front-6.57)
    b:prop("ganghof_werkbank",8.32,p.front-19.95)
    b:prop("asphalt_werkzeugwagen",11.87,p.front-12.31,26)
    b:prop("story_reifen",29,-31)
    for s=-1,1,2 do
        b:wall(-8.57+s*2.35,1.34,p.front-15.09,0.14,2.68,6.44,iron)
    end
    b:prop("baudi_haus_hubwagen",-8.57,p.front-14,0)
end

function Trade.tires(b,p)
    Workshop.fit(b,p)
    stock(b,1,4)
    for i=1,4 do b:prop("story_reifen",-29,-i*3.04) end
    Workshop.rack(b,-8.32,-10.96)
    b:prop("autohaus_felgendisplay",-4.82,-10.96)
    reception(b,-6.8,p.front-4.1)
end

function Trade.tuner(b,p)
    Workshop.fit(b,p)
    b:prop("asphalt_fotowand",-33.12,-12,90)
    b:prop("asphalt_reifensitz",-29,-7)
    b:prop("asphalt_reifensitz",-30,-6.5)
    reception(b,-6.85,p.front-4.1)
end

-- A workshop with helmets and tyres. The machines on offer stand in front of the door.
function Trade.cycles(b,p)
    local z = p.front
    for s=-1,1,2 do
        b:prop("ganghof_werkbank",s*8.4,z-19.96)
    end
    b:prop("asphalt_werkzeugwagen",-10.2,z-12.6,26)
    b:prop("story_reifen",-11.2,z-17.6)
    b:prop("asphalt_plakate",0,z-20.6,0,3.9)
    Workshop.rack(b,8.6,z-12.8)
    reception(b,5.4,z-8.4)
    b:part(Workshop.helmets,11.6,z-8.6)
    b:solid(11.6,1.1,z-8.6,3.2,2.2,0.5)
    stock(b,1,3)
end

-- Much room for talks. The few cars wait in the yard.
function Trade.classic(b,p)
    local z = p.front-6.2
    for s=-1,1,2 do consultation(b,s*8.4,z) end
    reception(b,7.4,p.front-13.2)
    consultation(b,8.4,p.front-17.4)
    for s=-1,1,2 do
        b:prop("krankenhaus_gruenpflanze",s*2.1,p.front-1.2)
        b:prop("klint_bild_viadukt",s*8.4,p.front-20.75,0,2.1)
    end
end

return Trade
