-- What stands along the quays: a railing where the city walks, bollards, tyres and goods where ships lie.
local Buckets = require("engine.world.buckets")
local Plan = require("games.linden.klint.plan")
local Quays = require("games.linden.klint.quays")
local Grounds = require("games.linden.klint.grounds")
local Stairs = require("games.linden.klint.waterfront.stairs")
local Goods = require("games.linden.klint.waterfront.goods")
local Fittings = require("games.linden.klint.waterfront.fittings")
local lift = require("games.linden.klint.lanes").lift
local Site = require("games.linden.klint.wharf.site")
local Moorage = {}
local abs = math.abs
local solids = Buckets.new(48)
local city = {finance="railing", luxury="railing", park="railing", loft="chain", estate="chain", tenement="chain"}
local stretch = 75

local function point(p,u,v)
    local c,s = math.cos(p.yaw),math.sin(p.yaw)
    return p.x+u*c+v*s,p.z+v*c-u*s
end

local function solid(p,u,v,w,d,y,h)
    local x,z = point(p,u,v)
    local c,s = math.cos(p.yaw),math.sin(p.yaw)
    local rx,rz = (w*abs(c)+d*abs(s))/2,(w*abs(s)+d*abs(c))/2
    solids:add({x=x,y=y,z=z,w=w,d=d,h=h,cos=c,sin=s,volume=true},x+24-rx,z+24-rz,x+24+rx,z+24+rz)
end

-- The landing of the ferry and the airport fence keep their own edge.
local function open(p)
    if not p.paved or p.y ~= 0 or p.w < 3.2 then return false end
    if abs(p.x-Site.x) < 26 and p.z < Site.front then return false end
    return p.x > 300 or p.z < 13000
end

-- No street, flight of stairs or bridge crosses the edge of this section.
local function free(p)
    for i = -2,2 do
        for _,v in ipairs({-0.6,0.5}) do
            local x,z = point(p,i*p.w/4,v)
            if lift(x,z) > 0 or not Stairs.clear(x,z,0.1) or Plan.deck(x,z) then return false end
        end
    end
    return true
end

local function roomy(p,good)
    for _,u in ipairs({-good.w/2,0,good.w/2}) do
        for _,v in ipairs({Goods.line-good.d/2,Goods.line+good.d/2}) do
            local x,z = point(p,u,v)
            if lift(x,z) > 0 or not Grounds.clear(x,z,0.1) or not Stairs.clear(x,z,1.4) then return false end
        end
    end
    return true
end

local function rail(p,kind)
    p.moorage = {draw=Fittings[kind]}
    solid(p,0,Fittings.line,p.w,0.1,Quays.top,1)
end

-- Bollards alternate with tyres. Goods wait behind every few of them, never the same ones twice in a row.
local function berth(p,n,working)
    local good = working and n%3 == 0 and Goods[math.floor(n/3)%#Goods+1]
    good = good and roomy(p,good) and good or nil
    p.moorage = {draw=Fittings.berth,bollard=n%2 == 0,tyres=working and n%2 == 1,good=good,seed=n,working=working}
    if p.moorage.bollard then solid(p,0,Fittings.line,0.4,0.4,Quays.top,0.55) end
    if good then solid(p,0,Goods.line,good.w,good.d,0,good.h) end
end

local run, last, n = 0, nil, 0
for _,p in ipairs(Quays.sections) do
    if not last or abs(p.x-last.x)+abs(p.z-last.z) > 40 then run = 0 end
    run, last = run+p.w, p
    if open(p) and free(p) then
        local _,style = Plan.district(p.x,p.z)
        local kind = city[style]
        if kind and math.floor(run/stretch)%3 ~= 2 then
            rail(p,kind)
        else
            n = n+1
            berth(p,n,not kind)
        end
    end
end

function Moorage.populate(cell)
    for _,box in ipairs(solids:at(cell.x+24,cell.z+24) or {}) do
        local rx,rz = (box.w*abs(box.cos)+box.d*abs(box.sin))/2,(box.w*abs(box.sin)+box.d*abs(box.cos))/2
        if abs(cell.x-box.x) <= 24+rx and abs(cell.z-box.z) <= 24+rz then cell.solids[#cell.solids+1] = box end
    end
end

return Moorage
