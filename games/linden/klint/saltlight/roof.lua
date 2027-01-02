local Site = require("games.linden.klint.saltlight.site")
local Planting = require("games.linden.klint.planting")
local Seats = require("games.linden.seats")
local F = require("games.linden.klint.saltlight.finish")
local M = require("games.linden.scenery.materials")
local Sedum = require("games.linden.klint.saltlight.meadow")
local Roof = {}
local h,y,stairs = Site.hall,Site.levels.roof,Site.stairs
local mid = h.passage

local function slabs(b)
    for s=-1,1,2 do
        local v1,v2 = math.min(s*mid,s*h.v2),math.max(s*mid,s*h.v2)
        b:wall(h.u1,h.u2,v1,v2,h.ceiling,y-0.02,F.lime)
        b:box(h.u1-0.06,h.u1+0.3,v1-0.06,v2+0.06,y+0.95,y+1.02,F.coping)
        b:wall(h.u1,h.u1+0.24,v1,v2,y-0.02,y+0.95,F.lime)
    end
end

local function balustrade(b,u1,u2,v1,v2)
    b:solid(u1,u2,v1,v2,y,y+1)
    b:box(u1,u2,v1,v2,y+0.06,y+0.9,F.glass,1)
    b:box(u1-0.02,u2+0.02,v1-0.02,v2+0.02,y+0.9,y+0.95,F.brass,2)
end

-- The gable opens where the stairs arrive. Glass keeps the view over the pools and into the passage.
local function terrace(b)
    b:box(h.u1+0.24,h.u2,h.v1,-mid,y-0.02,y,F.wood)
    b:wall(h.u1+0.24,stairs.top,h.v1,h.v1+0.24,y,y+0.95,F.lime)
    b:wall(stairs.u1,h.u2,h.v1,h.v1+0.24,y,y+0.95,F.lime)
    balustrade(b,h.u2-0.06,h.u2-0.02,h.v1+0.26,-mid-0.06)
    balustrade(b,h.u1+0.26,h.u2-0.06,-mid-0.06,-mid-0.02)
end

local benches = {{u=0.72,v1=-17.6,v2=-5.2}}

-- Cushions lie on a built-in bench along the closed side, low tables stand in front.
local function lounge(b)
    for _,p in ipairs(benches) do
        b:wall(p.u-0.46,p.u+0.42,p.v1,p.v2,y,y+0.32,F.timber)
        b:draw(p.u,(p.v1+p.v2)/2,2,function(k)
            local n = math.floor((p.v2-p.v1)/1.55)
            for i=0,n-1 do
                local v = p.v1+(p.v2-p.v1)*(i+0.5)/n
                k:bevel(p.u+0.02,y+0.4,v,0.8,0.16,(p.v2-p.v1)/n-0.04,F.linen,0.04,0.03)
                k:bevel(p.u-0.34,y+0.66,v,0.18,0.42,(p.v2-p.v1)/n-0.06,i%3==1 and F.night or F.linen,0.05,0.04)
            end
        end)
    end
    for i=0,2 do
        local v = -16-i*-4.5
        b:wall(2.1,2.9,v-0.4,v+0.4,y,y+0.38,F.stone)
        b:box(2.44,2.56,v-0.06,v+0.06,y+0.38,y+0.56,F.glow,1)
        b:light(2.5,y+0.9,v,5,F.warm,0.8)
    end
end

-- Slats shade the seats and draw their stripes over the terrace, also seen from above.
local function pergola(b)
    for _,v in ipairs({-18,-11.4,-4.8}) do
        for _,u in ipairs({0.5,4.6}) do b:wall(u-0.07,u+0.07,v-0.07,v+0.07,y,y+2.6,F.dark) end
        b:box(0.3,4.9,v-0.07,v+0.07,y+2.6,y+2.78,F.dark,2)
    end
    b:draw(2.6,-11.4,3,function(k)
        local n = ({[0]=42,21,11,1})[k.detail]
        for i=0,n-1 do
            local v = -18.2+13.6*(i+0.5)/n
            k:box(2.6,y+2.83,v,5,0.1,13.6/n*0.4,F.timber)
        end
    end)
end

local function pots(b)
    for _,p in ipairs({{11,-19.9},{11,-12},{11,-4.6},{6.3,-4.5}}) do
        b:wall(p[1]-0.45,p[1]+0.45,p[2]-0.45,p[2]+0.45,y,y+0.55,F.night)
        b:draw(p[1],p[2],1,function(k) Planting.border(k:at(p[1],y+0.5,p[2]),1.3,math.floor(p[2]*-7),true) end)
    end
end

-- The closed southern roof is a meadow of stonecrop in a frame of pebbles. A slatted screen hides the plant room.
local function meadow(b)
    b:box(h.u1+0.24,h.u2-0.01,mid+0.01,h.v2-0.01,y-0.02,y+0.03,F.gravel)
    for _,r in ipairs({{h.u1+0.24,h.u2,mid,mid+0.24},{h.u1+0.24,h.u2,h.v2-0.24,h.v2},{h.u2-0.24,h.u2,mid,h.v2}}) do
        b:box(r[1],r[2],r[3],r[4],y-0.02,y+0.4,F.coping)
    end
    b:draw(6,12,3,function(k)
        Sedum(k,1,11.3,4.4,20.2,y+0.02)
        if k.detail>1 then return end
        for _,p in ipairs({{2.2,6.5,35},{5.6,13.4,-20},{9.3,14.8,50},{9,18.6,10},{2.6,12,80}}) do
            Planting.border(k:at(p[1],y+0.06,p[2],p[3]),2.4,math.floor(p[2]*3),true)
        end
    end)
    for _,v in ipairs({6.4,10}) do
        b:box(7.2,9.4,v-0.8,v+0.8,y,y+0.42,F.coping,2)
        b:box(7.3,9.3,v-0.7,v+0.7,y+0.42,y+0.45,M.lit+0x6f5c40,2)
    end
    b:box(1.6,5.4,16.2,19.6,y,y+1.1,F.dark)
    b:draw(3.5,17.9,2,function(k)
        for i=0,11 do k:box(3.5,y+1.16,16.35+i*0.28,4,0.1,0.16,F.timber) end
    end)
end

-- The lower canopy in front of both wings keeps the sun off the bar.
local function canopy(b)
    local u1,u2,top = h.u2,h.u2+3.4,3.62
    for i=0,7 do
        local v = -20.6+i*41.2/7
        b:wall(u2-0.3,u2-0.12,v-0.09,v+0.09,Site.levels.deck,top,F.dark)
        b:box(u1,u2,v-0.06,v+0.06,top,top+0.16,F.dark,2)
    end
    for s=-1,1 do
        b:draw(u1+1.7,s*13.8,3,function(k)
            local n = ({[0]=32,16,8,1})[k.detail]
            for i=0,n-1 do
                k:box(u1+1.7,top+0.21,s*13.8-6.87+13.74*(i+0.5)/n,3.5,0.09,13.74/n*0.42,F.timber)
            end
        end)
    end
    for i=0,5 do b:light(u1+1.9,3.2,-17.2+i*6.87,6,F.warm,0.7) end
end

function Roof.build(b)
    slabs(b)
    terrace(b)
    lounge(b)
    pergola(b)
    pots(b)
    meadow(b)
    canopy(b)
end

-- Seats on the roof terrace belong to the storey, out of reach for guests at the bar below.
function Roof.seats(cell)
    for _,p in ipairs(benches) do
        for v=p.v1+0.8,p.v2-0.5,1.5 do
            local x,z = Site.point(p.u+0.06,v)
            if math.abs(x-cell.x)<24 and math.abs(z-cell.z)<24 then
                Seats.add(cell,x-cell.x,z-cell.z,-math.pi/2,"bench")
            end
        end
    end
end

return Roof
