local Site = require("games.linden.klint.saltlight.site")
local Velvet = require("games.linden.klint.clubs.velvet")
local F = require("games.linden.klint.saltlight.finish")
-- Open pavilions with linen drapes. Local +Z looks at the water.
local Cabanas = {list={}}
local half,top = 1.65,2.5
for i=0,2 do
    Cabanas.list[i+1] = {u=19.4+i*4.9,y=Site.levels.deck,v=-19.2,turn=0}
    Cabanas.list[i+4] = {u=8.5,y=Site.levels.quiet,v=-33.9+i*4.2,turn=90}
end

local function frame(k)
    for _,x in ipairs({-half,half}) do
        for _,z in ipairs({-half,half}) do k:box(x,top/2,z,0.11,top,0.11,F.timber) end
    end
    for s=-1,1,2 do
        k:box(0,top+0.07,s*half,2*half+0.3,0.14,0.11,F.timber)
        k:box(s*half,top+0.07,0,0.11,0.14,2*half+0.3,F.timber)
    end
end

-- The canvas lies between the beams and rises to a small vent in the middle.
local function canvas(k)
    local r,low,high,c = half+0.12,top+0.14,top+0.62,0.45
    for i=0,3 do
        local side = k:at(0,0,0,90*i)
        side:tri(-r,low,r,r,low,r,c,high,c,F.linen)
        side:tri(-r,low,r,c,high,c,-c,high,c,F.linen)
        side:tri(r,low,r,-r,low,r,c,high,c,F.sand)
        side:tri(-r,low,r,-c,high,c,c,high,c,F.sand)
    end
    k:box(0,high+0.1,0,1.1,0.05,1.1,F.night)
    for s=-1,1,2 do k:box(s*0.4,high+0.04,0,0.04,0.1,0.8,F.timber) end
end

local function drapes(k)
    for s=-1,1,2 do
        Velvet(k,s*(half-0.3),0.06,half-0.02,0.5,top-0.08,0.05,4,0xefe7d8)
        Velvet(k,s*(half-0.3),0.06,-half+0.02,0.5,top-0.08,0.05,4,0xefe7d8)
    end
    k:box(0,1.25,-half+0.03,2*half-1.1,2.3,0.02,F.linen)
end

local function pavilion(b)
    b:draw(0,0,3,frame)
    b:draw(0,0.1,3,canvas)
    b:draw(0,0.2,1,drapes)
    for _,x in ipairs({-half,half}) do
        for _,z in ipairs({-half,half}) do b:solid(x-0.08,x+0.08,z-0.08,z+0.08,0,top) end
    end
    b:solid(-half,half,-half-0.03,-half+0.06,0,top)
    b:box(-half,half,-half,half,-0.02,0.008,F.wood,1)
    b:box(-0.09,0.09,-0.09,0.09,2.2,2.42,F.glow,1)
    b:light(0,1.95,0.2,4.2,F.warm,0.8)
end

function Cabanas.build(b)
    for _,p in ipairs(Cabanas.list) do pavilion(b:at(p.u,p.y,p.v,p.turn)) end
end

return Cabanas
