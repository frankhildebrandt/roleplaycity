local Frame = require("games.linden.scenery.city.frame")
local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local stall = require("games.linden.klint.arcade.stall")
local service = require("games.linden.klint.arcade.service")
local report = require("games.linden.klint.lamp")
local Arcade = {}
local horizon = {x=0,z=0}
local axis = 12168
local depth = 2.8

-- The two units face opposite ways, so their exposed gables have the same local sign.
local function stand(x,side,w,storage,name,trade,paint,ink,light)
    local site = {
        x=x,y=0,z=axis,w=w,h=3.48,d=depth,volume=true,yaw=side<0 and math.pi or 0,
        face=depth/2-0.15,
        name=name,trade=trade,paint=paint,ink=ink,light=light,side=side,
    }
    local dir = storage>0 and 1 or -1
    site.unit = {
        x=x+(dir*w+storage)/2,y=0,z=axis,w=math.abs(storage),h=3.74+math.abs(storage)%1,
        d=depth,volume=true,yaw=side<0 and 0 or math.pi,outer=-dir*side,
    }
    Arcade[#Arcade+1] = site
end

stand(142, 1,6.8,  9.2,"Hale News",    "news",   0x4a3027,0xecc88c,0xffcb8b)
stand(190,-1,8.4,-12.6,"Grant Tire",   "tires",  0x293b40,0xe6ac5a,0xd1e4f2)
stand(240,-1,6.2,  6.4,"Ellis Keys",   "keys",   0x3e4032,0xe0c478,0xffdcaf)
stand(286, 1,7.6, -8.7,"West Cut Deli","deli",   0x63302c,0xe6d6aa,0xffb169)
stand(525,-1,7.4, 12.2,"Fordham Radio","radio",  0x343745,0xd5c8ae,0xc0e1fc)
stand(571, 1,6.1, -6.5,"Cutler Coffee","coffee", 0x543829,0xe6ceaa,0xffbc75)
stand(627, 1,8.6, 10.1,"Bates Tool Co.","tools", 0x343b3c,0xe5ae63,0xe2eddf)
stand(675,-1,6.7, -9.8,"Novak Watch",  "watches",0x213a39,0xd9c38b,0xffd5a5)

function Arcade.populate(cell)
    if math.abs(cell.z-axis) ~= 24 then return end
    for _, site in ipairs(Arcade) do
        if math.abs(cell.x-site.x) < 24 then
            cell.solids[#cell.solids+1] = site
            cell.solids[#cell.solids+1] = site.unit
            if cell.z == axis+24*site.side then cell.arcade = site end
            return
        end
    end
end

-- Leave a metre for customers along each face and extra room for deliveries at the ends.
local function paving(k,site)
    if k.detail>=3 then return end
    local unit = site.unit
    local w,d = site.w+unit.w+3.2,depth+2
    local x = -unit.outer*unit.w/2
    Paint.sheet(k,x,0.036,0,w,d,M.pavers+0x70685d)
    if k.detail>1 then return end
    local rim,stone = 0.14,M.concrete+0xb6aa92
    for s=-1,1,2 do
        Paint.sheet(k,x,0.04,s*(d-rim)/2,w,rim,stone)
        Paint.sheet(k,x+s*(w-rim)/2,0.04,0,rim,d-2*rim,stone)
    end
end

function Arcade.draw(g,cell,detail)
    local site = cell.arcade
    if not site then return end
    local origin = detail == 3 and horizon or cell
    local k = Frame.new(g,origin,site,detail)
    paving(k,site)
    stall(k,site)
    service(Frame.new(g,origin,site.unit,detail),site.unit)
end

function Arcade.label(fonts,cell)
    local b = cell.arcade
    if not b then return end
    local font = fonts.bold
    local size = math.min(0.39,(b.w-1.6)/font:width(b.name,1,0.038))
    font:sign(b.name,b.x,2.91,axis+(b.face+0.11)*b.side,size,b.yaw,b.ink,0.038)
end

function Arcade.lights(renderer,cell,power)
    local b = cell.arcade
    if b then report(renderer,b.x,2.36,axis+b.side*(b.face-0.55),5.25,b.light,0.93+0.29*power,false) end
end

return Arcade
