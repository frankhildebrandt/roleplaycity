local M = require("games.linden.scenery.materials")
local Terrain = require("games.linden.island.terrain")
local grey, silver, wet = M.planks+0x6b6357, M.planks+0x7f7668, M.planks+0x2c3026
local sawn, scuffed, chain = M.planks+0x776c5b, M.planks+0x9a8768, M.iron+0x5c4636
local guano, bed = 0xd9d5c6, -8
local Dolphins = {}

-- Places in the frame of the landing stage, which looks out to sea along -Z. All stand on the side of the quay,
-- so the seaward side and the gangway stay open.
local clusters = {{x=-10.9,z=-18.75},{x=10.9,z=-18.75},{x=-19.2,z=-20.4},{x=19.2,z=-20.4}}
local fenders = {{x=-6.05,z=-19.5},{x=6.05,z=-19.5}}
local span, spread, head = 6, 0.72, 0.4

-- Solid boxes reach from the bed to the tops of the piles.
function Dolphins.solids(site)
    local list = {}
    local function add(p,w,d,top)
        list[#list+1] = {x=site.x+p.x*math.cos(site.yaw)+p.z*math.sin(site.yaw), y=Terrain.sea+bed,
            z=site.z+p.z*math.cos(site.yaw)-p.x*math.sin(site.yaw), w=w, d=d, h=top-bed}
    end
    for _,p in ipairs(clusters) do add(p,1.7,1.7,4) end
    for _,p in ipairs(fenders) do add(p,span+0.3,0.8,2.6) end
    return list
end

-- A pile is dark and slimy up to the reach of the waves, bleached above and spotted by gulls on its head.
local function pile(k,x,z,u,w,top,seed)
    local sides = ({[0]=9,6})[k.detail] or 4
    local f = (0.35-bed)/(top-bed)
    local a,b = x+(u-x)*f,z+(w-z)*f
    k:rod(x,bed,z,a,0.35+seed%3*0.06,b,0.18,wet,sides)
    k:rod(a,0.35,b,u,top,w,0.172,seed%2==0 and grey or silver,sides)
    if k.detail==0 and seed%5<3 then k:post(u,top-0.01,w,0.13,0.022,guano,0.1,7) end
end

-- Short chains with a ring hang from the cross timbers for the lines of small boats.
local function rings(k,z)
    for s=-1,1,2 do
        for i=0,4 do k:loop(s*0.29,1.88-i*0.11,z,i%2==0 and 0.036 or 0.012,0.066,0.011,chain,false,6) end
        k:loop(s*0.29,1.27,z,0.1,0.1,0.016,chain,false,10)
    end
end

-- Four raking piles lean on an upright one. Two layers of cross timbers are bolted between them.
local function cluster(k,seed)
    local top = 3.85+seed%3*0.09
    pile(k,0,0,0,0,top-0.16,seed)
    local i = 0
    for s=-1,1,2 do
        for t=-1,1,2 do
            i = i+1
            local f = -bed/(top-bed)
            local base = (spread-head*f)/(1-f)
            pile(k,s*base,t*base,s*head,t*head,top+(seed*i)%4*0.07,seed+i)
        end
    end
    if k.detail>2 then return end
    for _,y in ipairs({0.72,2.05,3.38}) do
        local reach = spread+(head-spread)*y/top
        for t=-1,1,2 do
            k:box(0,y,t*(reach-0.24),2*reach+0.34,0.24,0.12,sawn)
            k:box(t*(reach-0.24),y+0.2,0,0.12,0.2,2*reach+0.28,sawn)
        end
    end
    if k.detail==0 then rings(k,-spread+0.18) end
end

-- Hulls slide along upright rubbing timbers. Their paint and the strake have worn a pale band into the wood.
local function fender(k,seed)
    local count = k.detail<2 and 6 or 3
    for s=-1,1,2 do pile(k,s*span*0.42,0.24,s*span*0.42,0.24,2.45+(seed+s)%3*0.05,seed+s) end
    pile(k,0,0.24,0,0.24,2.5,seed)
    for _,y in ipairs({0.55,1.85}) do k:box(0,y,-0.02,span,0.24,0.18,sawn) end
    for i=0,count-1 do
        local x = (i/(count-1)-0.5)*(span-0.3)
        local top = 2.3+(seed*(i+3))%5*0.05
        k:box(x,(top-0.9)/2,-0.21,0.25,top+0.9,0.2,(i+seed)%3==0 and grey or sawn)
        if k.detail<2 then
            k:box(x,1.72+(i*seed)%3*0.05,-0.311,0.22,0.5,0.012,scuffed)
            k:box(x,-0.25,-0.311,0.256,1.3,0.014,wet)
        end
        if k.detail==0 then
            for _,y in ipairs({0.55,1.85}) do k:post(x,y-0.03,-0.32,0.03,0.06,chain,0.03,6) end
        end
    end
end

function Dolphins.draw(k)
    local water = k:at(0,Terrain.sea-k.y,0)
    for i,p in ipairs(clusters) do cluster(water:at(p.x,0,p.z,i*7-16),i*3+1) end
    for i,p in ipairs(fenders) do fender(water:at(p.x,0,p.z),i*2+1) end
end

return Dolphins
