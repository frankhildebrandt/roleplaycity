local Frame = require("games.linden.scenery.city.frame")
local stall = require("games.linden.klint.arcade.stall")
local service = require("games.linden.klint.arcade.service")
local Arcade = {}
local horizon = {x=0,z=0}
local axis = 12168

-- A trade counter and a locked unit share a party wall, with a footpath on either side.
local function stand(x,side,w,storage,name,trade,paint,ink,light)
    local site = {
        x=x,y=0,z=axis,w=w,h=3.48,d=4.4,volume=true,yaw=side<0 and math.pi or 0,
        name=name,trade=trade,paint=paint,ink=ink,light=light,side=side,
    }
    local dir = storage>0 and 1 or -1
    site.unit = {
        x=x+(dir*w+storage)/2,y=0,z=axis,w=math.abs(storage),h=3.74+math.abs(storage)%1,
        d=4.61,volume=true,yaw=side<0 and 0 or math.pi,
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

function Arcade.draw(g,cell,detail)
    local site = cell.arcade
    if not site then return end
    local origin = detail == 3 and horizon or cell
    stall(Frame.new(g,origin,site,detail),site)
    service(Frame.new(g,origin,site.unit,detail),site.unit)
end

function Arcade.label(fonts,cell)
    local b = cell.arcade
    if not b then return end
    local font = fonts.bold
    local size = math.min(0.39,(b.w-1.6)/font:width(b.name,1,0.038))
    font:sign(b.name,b.x,2.91,axis+2.31*b.side,size,b.yaw,b.ink,0.038)
end

function Arcade.lights(renderer,cell,power)
    local b = cell.arcade
    if b then renderer:light(b.x,2.36,axis+b.side*1.65,5.25,b.light,0.93+0.29*power,true) end
end

return Arcade
