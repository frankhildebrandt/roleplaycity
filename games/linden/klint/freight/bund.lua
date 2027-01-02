local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local wall, cap, floor = M.concrete+0x6d685d, M.concrete+0x837c6e, M.soil+0x5b5448
local pipe, valve, drum = M.iron+0x8d8877, M.iron+0xa33b2c, M.iron+0x35566b
local radius, offset, height, thick = 6.9, 0.6, 0.78, 0.2
local main = 7.4
local pool = {0.9,1.2,0.7,1.1,1,0.6,1.3,0.8}
local even = {1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1}
local length = 2*(radius+thick/2)*math.tan(math.pi/#even)
local Bund = {}

-- The ring leans away from the truck lane. SIDE points from the lane to the tank.
function Bund.populate(cell,x,z,side)
    for i = 1,#even do
        local a = i*2*math.pi/#even
        cell.solids[#cell.solids+1] = {
            x=x+side*offset+radius*math.sin(a),z=z+radius*math.cos(a),
            w=length,d=thick,h=height,cos=math.cos(a),sin=math.sin(a),
        }
    end
    cell.solids[#cell.solids+1] = {x=x+side*(offset+main),z=z,w=0.24,d=3.8,h=1.14}
end

-- Two pumps draw from the tank. Their pipes cross the wall and join in one main.
local function pumps(k)
    for s = -1,1,2 do
        local x = s*1.3
        k:cord(0.1,pipe,{x,0.62,5, x,0.62,6.1, x,1.02,6.6, x,1.02,main})
        k:box(x,0.3,6.2,0.7,0.55,0.5,M.concrete+0x6b665c)
        k:rod(x-0.5,0.72,6.4,x+0.24,0.72,6.4,0.2,drum,k.detail == 0 and 12 or 6)
        k:box(x,0.5,main,0.16,1,0.16,pipe)
        if k.detail == 0 then
            k:loop(x,1.3,6.6,0.2,0.2,0.025,valve,true,12)
            k:rod(x,1.02,6.6,x,1.3,6.6,0.03,valve,5)
        end
    end
    k:rod(-1.9,1.02,main,1.9,1.02,main,0.11,pipe,k.detail == 0 and 10 or 6)
end

function Bund.draw(tank,side)
    local k = tank:at(side*offset,0,0,side*90)
    for i = 1,#even do
        local part = k:at(0,0,0,i*360/#even)
        part:box(0,height/2,radius,length,height,thick,wall)
        if k.detail < 2 then part:box(0,height,radius,length,0.05,thick+0.08,cap) end
    end
    Paint.spot(k,0,0.036,0,radius,radius,floor,even)
    if k.detail > 1 then return end
    pumps(k)
    if k.detail == 0 then Paint.spot(k,3.6,0.041,5.1,1.2,0.7,M.soil+0x35302c,pool,floor) end
end

return Bund
