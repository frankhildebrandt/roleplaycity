local M = require("games.linden.scenery.materials")
local iron, zinc, concrete = M.iron+0x3a3f3d, M.iron+0x777c78, M.concrete+0x77736a
local Yard = {height=4.9,reach=1.15}

-- A steel pole stands on a plinth against the rear wall. Its flood light points down into the yard.
local function light(k)
    k:box(0,0.21,0,0.38,0.42,0.38,concrete)
    k:post(0,0.42,0,0.06,Yard.height-0.42,iron,0.05,k.detail==0 and 8 or 5)
    k:rod(0,Yard.height-0.08,0,0,Yard.height+0.02,Yard.reach,0.035,iron,5)
    k:box(0,Yard.height-0.02,Yard.reach,0.42,0.17,0.36,zinc)
    k:box(0,Yard.height-0.13,Yard.reach,0.35,0.05,0.29,0x18ffd6a0)
    if k.detail>0 then return end
    k:box(0.09,1.42,0.04,0.17,0.31,0.13,zinc)
    k:rod(0.09,1.57,0,0.09,Yard.height-0.2,0,0.014,zinc,4)
end

Yard.models = {yardlight={0.4,0.4,5,brittle=130,draw=light}}
local stock = {
    tenement = {"sacks","clearance"}, estate = {"clearance","sacks"}, mill = {"pallets","pallets"},
    loft = {"pallets","sacks"}, quay = {"pallets","clearance"}, finance = {"sacks","pallets"}, luxury = {"sacks","pallets"},
}

-- Fill the wall on both sides of the back door. Every second yard tile holds the lamp for its neighbour.
function Yard.populate(cell,b,sign,add)
    local seed = math.floor(b.seed/11)
    local near = b.w<20 and 3.3 or 5.4
    local kinds = stock[b.style]
    if cell.sx==cell.sz and not cell.yardLight then
        cell.yardLight = add(cell,b,"yardlight",sign*near*0.62,true)
    end
    add(cell,b,kinds[seed%2+1],-sign*near,true)
    if b.w>24 then add(cell,b,kinds[(seed+1)%2+1],sign*9,true) end
end

function Yard.lights(renderer,cell,power)
    local p = cell.yardLight
    if power<=0 or not p or p.fallen then return end
    renderer:light(p.x+Yard.reach*math.sin(p.yaw),Yard.height-0.3,p.z+Yard.reach*math.cos(p.yaw),8.5,0xffcf98,power*1.7,true)
end

return Yard
