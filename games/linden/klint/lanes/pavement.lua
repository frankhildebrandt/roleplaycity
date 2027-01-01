local clip = require("games.linden.klint.lanes.clip")
local Surface = require("games.linden.klint.lanes.surface")
local Walk = require("games.linden.klint.sidewalk")
local Roads = require("games.linden.klint.lanes.roads")
local Driveways = require("games.linden.klint.lanes.driveways")
local Plan = require("games.linden.klint.plan")
local avenue = require("games.linden.klint.lanes.profile").road
local M = require("games.linden.scenery.materials")
local road,stone = M.road+0x383939,M.flags+0x73706a

local function strip(x,z,u,v,dx,dz,width,flare)
    local a,b = -dz*width,dx*width
    local h,k = a,b
    if flare then h,k = -(flare+width-3.5),0 end
    return {{x=x-h,z=z-k},{x=x+h,z=z+k},{x=u+a,z=v+b},{x=u-a,z=v-b}}
end

local function cap(x,z,radius)
    local points = {}
    for i=1,36 do
        local a = -i*math.pi/18
        points[i] = {x=x+radius*math.cos(a),z=z+radius*math.sin(a)}
    end
    return points
end

-- Lower the cut edge to the adjoining avenue, including oblique approaches.
local function level(p,y)
    for _,b in ipairs(Plan.blocks) do
        local gap = math.max(b.left-p.x,p.x-b.right,b.top-p.z,p.z-b.bottom)
        if math.abs(gap-avenue)<1e-7 then return Walk.road end
    end
    return y
end

-- Store one batch per tile. The same triangles support feet and wheels before streaming begins.
local function batch(height,own)
    local tiles = {}
    return function(a,b,c,y,color)
        if (b.z-a.z)*(c.x-a.x)-(b.x-a.x)*(c.z-a.z)<=1e-8 then return end
        local x = 48*math.floor((a.x+b.x+c.x)/144+0.5)
        local z = 48*math.floor((a.z+b.z+c.z)/144+0.5)
        local key = x+z*2048
        local faces = tiles[key]
        if not faces then
            faces = {}
            tiles[key] = faces
            own({x=x,y=0,z=z,yaw=0,faces=faces})
        end
        local h,k,l = level(a,y),level(b,y),level(c,y)
        height:tri(a.x,h,a.z,b.x,k,b.z,c.x,l,c.z,color)
        faces[#faces+1] = {a.x-x,h,a.z-z,b.x-x,k,b.z-z,c.x-x,l,c.z-z,color}
    end
end

-- Give through streets priority over round caps, so each cap contributes only
-- the missing wedge outside a bend. Fill the exposed shoulder last.
return function(roads,sections,corners,height,own)
    local cut,emit = clip(16),batch(height,own)
    local function lay(poly,y,color)
        for _,piece in ipairs(cut(poly)) do
            for i=3,#piece do emit(piece[1],piece[i-1],piece[i],y,color) end
        end
    end
    for _,b in ipairs(Plan.blocks) do
        local z = (b.top+b.bottom)/2
        cut(strip(b.left-avenue,z,b.right+avenue,z,1,0,(b.bottom-b.top)/2+avenue),true)
    end
    for _,b in ipairs(Plan.bridges) do
        cut(strip(b.x-96+avenue,b.z,b.x+96-avenue,b.z,1,0,avenue),true)
    end
    for _,r in ipairs(roads) do
        if r.path and (r.path.quay or r.path.lane) then
            local n = r.flare and 1 or math.ceil(r.length/20)
            for i=1,n do
                local d = r.length*(i-0.5)/n
                sections[#sections+1] = {x=r.x+d*r.dx,z=r.z+d*r.dz,c=r.dx,s=-r.dz,length=r.length/n,flare=r.flare}
            end
        end
    end
    local function layer(radius,y,color)
        for _,p in ipairs(sections) do
            local x,z = p.c*p.length/2,-p.s*p.length/2
            local w = p.bridge and color==stone and 6 or radius
            lay(strip(p.x-x,p.z-z,p.x+x,p.z+z,p.c,-p.s,w,p.flare),y,color)
        end
        for _,lane in ipairs(Roads.lanes) do
            for _,p in ipairs(lane.path) do
                if not p.mouth and not p.flare then lay(cap(p.x,p.z,radius),y,color) end
            end
        end
        for _,r in ipairs(require("games.linden.klint.transit.access")) do
            lay(cap(r[1],r[2],radius),y,color)
        end
    end
    layer(3.5,Surface.road,road)
    for _,p in ipairs(corners) do lay({p.corner,p.a,p.b},Surface.road,road) end
    Driveways.pave(lay,cut,road)
    layer(5,Surface.base,stone)
end
