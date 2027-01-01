local Path = require("games.linden.klint.beach.path")
local M = require("games.linden.scenery.materials")
local Boards = {}
local teak = {M.wear+0xa98a64,M.wear+0xa08159,M.wear+0xb0926c,M.wear+0x9a7c57}
local joist = M.wear+0x6b5439
local pitch,gap,thick,lift,shade = 0.16,0.011,0.045,0.003,0.62

-- Resample a centre line at even steps and keep the two edges square to it.
local function stations(points,step)
    local list,next = {},0
    local function add(a,b,t)
        local dx,dz = b.x-a.x,b.z-a.z
        local size = math.sqrt(dx*dx+dz*dz)
        list[#list+1] = {x=a.x+dx*t,z=a.z+dz*t,y=a.y+(b.y-a.y)*t,u=-dz/size,v=dx/size}
    end
    for i=2,#points do
        local a,b = points[i-1],points[i]
        local size = math.sqrt((b.x-a.x)^2+(b.z-a.z)^2)
        while next<=size do
            add(a,b,next/size)
            next = next+step
        end
        next = next-size
    end
    return list
end

local lines = {stations(Path.walk,pitch),stations(Path.ramp,pitch)}

-- One tapered board between two stations. Its ends show their thickness from the sand.
local function plank(k,a,b,color)
    local half,x,z,u,v = Path.half,a.x,a.z,b.x,b.z
    local ax,az,bx,bz = x-half*a.u,z-half*a.v,x+half*a.u,z+half*a.v
    local cx,cz,dx,dz = u+half*b.u,v+half*b.v,u-half*b.u,v-half*b.v
    k:tri(ax,a.y,az,cx,b.y,cz,dx,b.y,dz,color)
    k:tri(ax,a.y,az,bx,a.y,bz,cx,b.y,cz,color)
    k:tri(ax,a.y-thick,az,dx,b.y,dz,dx,b.y-thick,dz,color)
    k:tri(ax,a.y-thick,az,ax,a.y,az,dx,b.y,dz,color)
    k:tri(cx,b.y-thick,cz,bx,a.y,bz,bx,a.y-thick,bz,color)
    k:tri(cx,b.y-thick,cz,cx,b.y,cz,bx,a.y,bz,color)
end

-- Distant boards merge into longer panels of the same height.
local function line(k,list,inside)
    local step = ({[0]=1,2,8,16})[k.detail]
    for i=1,#list-1,step do
        local a,b = list[i],list[math.min(#list,i+step)]
        if inside(a.x,a.z) then
            plank(k,a,b,teak[i*7%#teak+1])
            if k.detail<2 then
                k:at(a.x,a.y+lift,a.z,math.deg(math.atan2(-a.v,a.u))):joint(0,0,0,2*Path.half,gap,shade)
            end
        end
    end
end

-- The sun deck stands on a closed skirt, so nobody looks through below the boards.
local function deck(k)
    local d = Path.deck
    local count = ({[0]=44,22,1,1})[k.detail]
    local depth = d.d/count
    k:box(d.x,d.y-thick-0.16,d.z,d.w-0.12,0.32,d.d-0.12,joist)
    for i=1,count do
        local z = d.z-d.d/2+(i-0.5)*depth
        local seam = k.detail==0 and ({-2.7,1.6,-0.4})[i%3+1] or 0
        for side=-1,1,2 do
            local edge = side*d.w/2
            k:box(d.x+(seam+edge)/2,d.y-thick/2,z,math.abs(edge-seam),thick,depth,teak[(i*5+side)%#teak+1])
        end
        if k.detail<2 then
            k:joint(d.x,d.y+lift,z+depth/2,d.w,gap,shade)
            k:joint(d.x+seam,d.y+lift,z,gap,depth,shade)
        end
    end
end

-- "k" is a frame at the origin of the world and "inside" tells which boards belong to the tile.
function Boards.draw(k,inside)
    for _,list in ipairs(lines) do line(k,list,inside) end
    if inside(Path.deck.x,Path.deck.z) then deck(k) end
end

return Boards
