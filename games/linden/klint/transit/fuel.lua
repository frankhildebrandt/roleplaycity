local Stations = require("games.linden.island.stations")
local B = require("games.linden.scenery.stations.brand")
local Canopy = require("games.linden.scenery.stations.canopy")
local Dispensers = require("games.linden.scenery.stations.dispensers")
local Paving = require("games.linden.scenery.stations.paving")
local M = require("games.linden.scenery.materials")

-- Reuse the mainland pump islands and leave the airport's front lane open to the street.
local function kiosk(k)
    k:bevel(2.4,4.93,0,12.6,0.68,12.4,B.ink,0.054)
    k:box(2.4,5.21,0,12.62,0.14,12.42,B.teal)
    for i,kind in ipairs(Stations.ironhook.lanes) do
        local lane = k:at((i-1)*Stations.spacing,0,0)
        Paving.island(lane:at(-3,0,0),{w=1.2,h=0.16,d=7.4})
        if k.detail < 3 then Dispensers[kind](lane:at(-3,0.16,0)) end
        lane:box(-0.2,4.64,0,5.98,0.094,12.42,0x01000000+B[kind])
        for s=-1,1,2 do
            Canopy.post(lane:at(-3,0.16,2.85*s),{w=0.48,h=4.34,d=0.48})
            lane:box(-0.2,4.52,2.85*s,6,0.16,0.28,B.deep)
            if k.detail < 2 then
                lane:rod(-3,3.12,2.85*s,0,4.49,2.85*s,0.1,B.deep)
                lane:box(0,4.54,2.04*s,3.7,0.09,0.4,0x18fff2c7)
            end
        end
    end
    B.mark(k:at(8.72,4.91,0,90),-2.37,0,0,0.423)
end

local function markings(k,kind)
    if k.detail < 2 then Paving.lane(k:at(0,0.024,0),0,M.chalk+B[kind]) end
end

return function(site)
    for _,station in ipairs(Stations.klint) do
        for _,kind in ipairs(station.lanes) do
            local bay = station.bays[kind]
            site.part(markings,bay.x,bay.z,90,kind)
        end
    end
    local charger = Stations.eastbank.bays.electric
    site.part(Dispensers.charger,charger.x-8,charger.z,90)
    site.solid(charger.x-8,charger.z,1,1.58,2.24)
    site.light(charger.x-7,1.8,charger.z,4,0x98eee8,0.8)

    local airport = Stations.ironhook
    local x,z = airport.x,airport.z
    site.part(kiosk,x,z,90)
    site.solid(x,z-2.4,12.42,12.62,0.83,4.44)
    for _,kind in ipairs(airport.lanes) do
        local bay = airport.bays[kind]
        site.solid(x,bay.z+3,7.4,1.2,0.16)
        site.solid(x,bay.z+3,3.7,1.04,2.36,0.16)
        for s=-1,1,2 do
            site.solid(x+2.85*s,bay.z+3,0.48,0.48,4.34,0.16)
            site.light(x+2.04*s,4.29,bay.z,7.35,kind=="fuel" and 0xffdfa8 or 0x98eee8,1.33)
        end
    end
    site.sign("FJORDFUNKE",x,4.91,z-8.73,180,0.379,B.ice)
    Dispensers.label(function(text,u,y,v,size,degrees,color)
        site.sign(text,x+v,y,z-u,90+degrees,size,color)
    end)
end
