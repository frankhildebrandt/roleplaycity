local Build = require("games.linden.klint.parking.build")
local Sites = require("games.linden.klint.parking.sites")
local Decks = require("games.linden.klint.parking.decks")
local Garage = require("games.linden.klint.parking.garage")
local Rooms = require("games.linden.klint.parking.rooms")
local Lift = require("games.linden.klint.parking.lift")
local Lot = require("games.linden.klint.parking.lot")
local Lanes = require("games.linden.klint.lanes.height")
local offices = require("games.linden.klint.parking.offices")
local Markings = require("games.linden.klint.parking.markings")
local front = require("games.linden.klint.parking.front")
local report = require("games.linden.klint.lamp")
local Frame = require("games.linden.scenery.city.frame")
local avenue = require("games.linden.klint.lanes.profile").road
local M = require("games.linden.scenery.materials")
local Parking = {
    replace=Sites.replace, height=Decks.height, advance=Decks.advance,
    deck=Decks.deck, layer=Decks.layer, cabin=Lift.cabin,
}
local horizon = {x=0,z=0}
local layouts = {}

for _,p in ipairs(Sites) do
    local b = Build.new(p)
    layouts[p] = b
    if p.floors then Garage.build(b) else Lot.build(b) end
    local edge,reach = p.d/2,p.road-(p.lane and 3.5 or avenue)
    b:box(0,-0.055,(edge+reach)/2,7,0.11,reach-edge,M.asphalt+0x545450)
end

-- Reserve the rotated clearing before the vegetation and terrain samplers run.
local function reserveBelmont()
    local Parcels = require("games.linden.klint.oldtown.parcels")
    local plots = require("games.linden.klint.infill").plots
    local p = Sites.belmont
    Parcels.reserve(plots,Parcels.box(p.x,p.z,p.w,p.d,p.c,p.s))
end

local reserved = false
function Parking.install(objects)
    if not reserved then
        reserveBelmont()
        reserved = true
    end
    for i,p in ipairs(Sites) do
        local b = layouts[p]
        b:install(objects)
        if p.floors then
            local base = 16160000+10*i
            Rooms.install(b,objects,base)
            for n=0,p.floors-1 do b:door(objects,15,11.5,base+2+n,n) end
        end
    end
end

-- Terminal Avenue is generated as waterfront infill and can span two cells.
function Parking.populate(cell)
    if math.abs(cell.x+10)>40 or math.abs(cell.z-13040)>36 then return end
    for i=#cell.solids,1,-1 do
        local b = cell.solids[i]
        if b.kind=="block" and b.x==-10 and b.z==13040 and not (b.shop or b.store or b.levels) then
            b.rebuilt = true
            table.remove(cell.solids,i)
        end
    end
end

function Parking.ground(x,z)
    if z<11590 or z>13051 then return end
    for _,p in ipairs(Sites) do
        if math.abs(x-p.x)<23 and math.abs(z-p.z)<25 then
            local u,v = Sites.localPoint(p,x,z)
            if math.abs(u)<=p.w/2 and math.abs(v)<=p.d/2 then
                return p.floors and Decks.height(0,x,z) or p.y,p.floors and "paving" or "asphalt"
            end
            if math.abs(u)<3.5 and v>=p.d/2 and v<=p.road-(p.lane and 3.5 or avenue) then
                return p.lane and math.max(p.y,Lanes.lift(x,z)) or p.y,"asphalt"
            end
        end
    end
end

function Parking.draw(g,cell,detail)
    local p = Sites.tile(cell.x,cell.z)
    if not p then return end
    local origin = detail==3 and setmetatable({fine=cell.fine},{__index=horizon}) or cell
    local k = Frame.new(g,origin,p,detail)
    for _,part in ipairs(layouts[p].parts) do k:box(unpack(part)) end
    if detail<2 then Markings.entry(k,p.d/2) end
    if p.floors then
        front(k,p)
        Markings.garage(k,p)
        if p.seed then offices(g,origin,p,detail,p.floors*Decks.pitch) end
    elseif detail<3 then
        if detail<2 then Markings.lot(k,p) end
        Lot.plant(k,layouts[p])
    end
end

function Parking.label(fonts,cell)
    local p = Sites.tile(cell.x,cell.z)
    if not p then return end
    for _,s in ipairs(layouts[p].labels) do fonts.bold:sign(unpack(s)) end
end

function Parking.lights(renderer,cell,power)
    local p = Sites.tile(cell.x,cell.z)
    if not p then return end
    for _,l in ipairs(layouts[p].lamps) do
        report(renderer,l[1],l[2],l[3],l[4],l[5],l[6]*(p.floors and 1 or power),l[7],1.7)
    end
end

return Parking
