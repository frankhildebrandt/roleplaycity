local Site = require("games.linden.klint.breakers.estate.site")
local Lounge = {}
local ceiling,beam = 2.48,2.34

-- Seats look at the screen: two folding chairs first, then the cane chairs, a bench along the tarp.
local function rows(place)
    for i,id in ipairs({"klappsessel","klappsessel","rattansessel_braun"}) do place(id,-2.9+i*0.95,-1.5,180+(2-i)*5) end
    for i=1,4 do place("rattansessel",-3.25+i*0.9,0.1,180+(2.5-i)*3) end
    for i=1,2 do
        place("rattansessel",-3.25+i*0.9,1.7,180+(2.5-i)*3)
        place("polsterstuhl",-1.35+i*0.82,1.72,176)
    end
    place("bierbank",-1.55,3.62,180)
end

-- Drinks wait beside the brick wall, the keg stands on the wooden table near the entrance.
local function tables(place)
    place("campingtisch",2.52,-0.6,-90)
    place("holztisch",0.8,3.38,4)
    place("partyfass",0.64,3.53,200,0.727)
    place("sortimentskasten",0.94,3.23,82,0.727)
    place("eistee",2.55,1.05,12)
end

local function screen(place)
    place("leinwand",-0.72,-4.1)
    place("beamer",-0.72,0,180,beam)
    place("partybox",-2.52,-3.55,18)
    place("spielplan_en",-3.005,3.1,90,1.5)
end

local function flags(place)
    place("riesenflagge",-3.49,0,-90)
    place("flagge",0.25,4.35,0,2.14)
    place("flagge",-1.55,3.93,180,2)
    place("blumenampel",-3.02,4.6,0,1.52)
    for _,z in ipairs({-2.1,0,2.1}) do place("fahnenstab",-2.93,z+0.11,90,0.02) end
    place("fahnenstab",1.52,-4,0,0.02)
    place("fahnenstab",1.55,3.98,180,0.02)
end

-- Balls, lanterns, paper chains and foil hang at different heights and keep the beam of the projector free.
local function paper(place)
    place("wabenball",0.1,2.3,0,ceiling)
    for i,p in ipairs({{-2.5,-2.7},{1.5,-2.6},{1.9,-1.2},{-2.4,1.1},{1.5,1.4},{2.2,2.4}}) do
        place("wabenball",p[1],p[2],i*40,ceiling,0.34+i%3*0.05)
    end
    place("girlande",-1.2,3.35,0,ceiling)
    place("girlande",2.1,-2,90,ceiling,0.8)
    place("luftschlangen",-1.7,2.55,0,ceiling)
    place("luftschlangen",1.75,0.2,90,ceiling)
    for _,p in ipairs({{-2.75,3.7},{1.25,-3.7},{1.2,3.8}}) do place("spirale",p[1],p[2],0,ceiling) end
    place("lampion",-2.35,-1.9,0,ceiling)
    place("lampion",1.35,2.55,0,ceiling)
    place("lampion",2.2,-3.1,0,ceiling)
end

-- Garden chairs stand on the gravel in front of the tarp, a lantern and herbs beside the entrance.
local function outside(place,prop)
    place("gartensessel",-1.9,6.2,160)
    place("gartensessel",-0.5,6.5,195)
    prop("klint_wohn_beistelltisch",-1.2,6.35)
    prop("kneipe_windlicht",-1.2,6.35,0,0.56)
    prop("motel_fussmatte_en",2.34,4.75)
    prop("kneipe_windlicht",1.35,4.62)
    prop("eigenheim_kraeutertopf",0.95,4.7)
end

-- The open garage of the football fans. Local +Z is the tarp with the entrance, the long flag faces the house.
function Lounge.install(objects)
    local x,z = Site.point(Site.lounge.u,Site.lounge.v)
    local group = objects:group({x=x,z=z,yaw=Site.lounge.yaw})
    local function prop(id,u,v,yaw,lift,scale) group:place(id,{x=u,z=v,yaw=yaw or 0,lift=lift,scale=scale}) end
    local function place(id,...) prop("fanlounge_"..id,...) end
    place("hofpflaster",0,0)
    place("carport",0,0)
    rows(place)
    tables(place)
    screen(place)
    flags(place)
    paper(place)
    outside(place,prop)
end

-- Warm spots, the flickering picture and the coloured light of the speaker. Coordinates follow the same frame.
Lounge.lights = {
    {-1.6,2.2,2.4,4.6,0xffe9c4,0.42},{1.4,2.2,2.4,4.4,0xffe9c4,0.42},{-1.6,2.2,0.2,4.2,0xffe9c4,0.26},{1.7,2.2,-0.6,4.2,0xffe9c4,0.34},
    {-0.72,1.5,-3.1,4.8,0xbfd4ff,0.5},{-2.4,0.6,-3,2.2,0xff5a78,0.55},
    {2.35,2.1,5,3.4,0xffcf8a,0.4,true},
}

return Lounge
