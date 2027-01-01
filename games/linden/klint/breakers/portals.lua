local Buckets = require("engine.world.buckets")
local Frame = require("games.linden.scenery.city.frame")
local Gates = require("games.linden.klint.breakers.gates")
local Masonry = require("games.linden.klint.breakers.masonry")
local Portals = {}
local horizon = {x=0,z=0}
local owners,solids = Buckets.new(48),Buckets.new(48)
local ink,flank = 0x241d16,0xa08c69

local function solid(b,y,h)
    local box = {x=b.x,y=y,z=b.z,w=b.w,h=h,d=b.d,cos=b.cos,sin=b.sin,volume=true}
    solids:add(box,b.x+24-b.rx,b.z+24-b.rz,b.x+24+b.rx,b.z+24+b.rz)
end

-- Vehicles and cameras meet the same steps that form the curve.
local function vault(p)
    for _,q in ipairs(Masonry.steps(p.kind)) do
        local u,low = (q.u1+q.u2)/2,math.min(q.y1,q.y2)
        local x,z,w,d = p.x+u*p.cos,p.z-u*p.sin,q.u2-q.u1,p.kind.depth
        local b = {x=x,z=z,w=w,d=d,cos=p.cos,sin=p.sin,rx=(w+d)/2,rz=(w+d)/2}
        solid(b,low,p.kind.top-low)
    end
end

for _,list in ipairs({Gates.list,Gates.signs}) do
    for _,p in ipairs(list) do
        owners:add(p,p.x+24,p.z+24,p.x+24,p.z+24)
        for _,b in ipairs(p.parts) do solid(b,-0.4,b.h+0.4) end
        if p.kind then vault(p) end
    end
end

function Portals.populate(cell)
    cell.portals = owners:at(cell.x,cell.z)
    for _,box in ipairs(solids:at(cell.x+24,cell.z+24) or {}) do cell.solids[#cell.solids+1] = box end
end

local function gate(k,p)
    Masonry.arch(k,p.kind,p.color)
    for i=2,#p.parts do
        local b = p.parts[i]
        if b.h==p.kind.height then Masonry.wall(k:at(b.u,0,0),b.w,b.h,b.d,p.color) end
    end
end

local function stone(k,p)
    Masonry.wall(k,p.w,p.h,p.d,0xe5d8be)
    if k.detail>1 then return end
    k:box(0,0.3,p.d/2+0.012,p.w-0.5,0.03,0.024,Masonry.brass)
    for s=-1,1,2 do k:box(s*1.6,0.06,p.d/2+0.4,0.24,0.12,0.14,Masonry.lamp) end
end

function Portals.draw(g,cell,detail)
    for _,p in ipairs(cell.portals or {}) do
        local k = Frame.new(g,detail==3 and horizon or cell,p,detail)
        if p.kind then gate(k,p) else stone(k,p) end
    end
end

-- Cast letters stand out from the wall. Their flanks catch the light, the face stays dark.
local function raised(fonts,p,y,out,size)
    for i,color in ipairs({flank,flank,ink}) do
        local v = out+0.016+(i-1)*size*0.022
        fonts.serif:sign(p.name,p.x+v*p.sin,y,p.z+v*p.cos,size,p.yaw,color,0.02)
    end
end

-- The name stands once, towards the visitors who arrive.
function Portals.label(fonts,cell)
    for _,p in ipairs(cell.portals or {}) do
        local kind = p.kind
        if kind then
            raised(fonts,p,(kind.top+kind.spring+kind.rise+kind.ring)/2-kind.text*0.32,kind.depth/2,kind.text)
        else raised(fonts,p,0.66,p.d/2,0.7) end
    end
end

return Portals
