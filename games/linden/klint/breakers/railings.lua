-- Balustrades along the open front and both returns of a terrace. The origin lies on its deck in the middle of the front.
local M = require("games.linden.scenery.materials")
local Railings = {}
local pane = M.pane+0x9dbbc4

-- Call with the distance across and the length along each open side.
local function returns(w,d,emit)
    for s=-1,1,2 do emit(s*w/2,-d/2) end
end

local function posts(k,w,metal)
    if k.detail>0 then return end
    local count = math.ceil(w/1.9)
    for i=0,count do k:box(w*(i/count-0.5),0.52,0,0.027,1.04,0.048,metal) end
end

function Railings.glass(k,p,w,d)
    k:box(0,0.54,0,w,1.04,0.03,pane)
    k:box(0,1.08,0,w+0.04,0.049,0.061,p.metal)
    returns(w,d,function(x,z)
        k:box(x,0.54,z,0.034,1.04,d,pane)
        k:box(x,1.08,z,0.058,0.049,d,p.metal)
    end)
    posts(k,w,p.metal)
end

-- Three slim bars as on a ship.
function Railings.bars(k,p,w,d)
    for i=1,3 do k:box(0,i*0.36,0,w+0.04,i==3 and 0.05 or 0.024,i==3 and 0.066 or 0.024,p.metal) end
    returns(w,d,function(x,z)
        for i=2,3 do k:box(x,i*0.36,z,i==3 and 0.06 or 0.024,i==3 and 0.05 or 0.024,d,p.metal) end
    end)
    posts(k,w,p.metal)
end

-- A rendered parapet below a dressed coping.
function Railings.solid(k,p,w,d)
    k:box(0,0.46,0,w+0.08,0.98,0.14,p.stone)
    k:box(0,0.98,0,w+0.16,0.07,0.24,p.trim)
    returns(w,d,function(x,z) k:box(x,0.5,z,0.14,1.03,d,p.stone) end)
end

local kinds = {glass=Railings.glass,bars=Railings.bars,solid=Railings.solid}

-- The house may ask for a railing of its own, otherwise it follows its materials.
function Railings.draw(k,p,w,d,kind)
    local rail = kinds[kind or p.rail] or kinds.glass
    rail(k,p,w,d)
end

return Railings
