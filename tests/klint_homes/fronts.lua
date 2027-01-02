local Facade = require("games.linden.klint.homes.facade")
local M = require("games.linden.scenery.materials")
local Profiles = require("games.linden.klint.homes.facade.profiles")
local Stock = require("games.linden.klint.homes.stock")
local Sills = require("games.linden.klint.homes.facade.sills")
local abs = math.abs
local function near(a,b) return abs(a-b)<0.0001 end

-- Every edge except the eight on the support must have a neighbour with the opposite winding.
local function profile(up)
    local k,edges = {},{}
    local function point(x,y,z)
        return ("%.5f/%.5f/%.5f"):format(x,y,z)
    end
    local function edge(a,b,base)
        assert(a~=b and edges[a..b]==nil)
        edges[a..b] = {reverse=b..a,base=base}
    end
    function k:tri(x,y,z,u,v,r,a,c,t)
        local p,q,s = point(x,y,z),point(u,v,r),point(a,c,t)
        local i,j,m = up and y or z,up and v or r,up and c or t
        local nx = (v-y)*(t-z)-(r-z)*(c-y)
        local ny = (r-z)*(a-x)-(u-x)*(t-z)
        local nz = (u-x)*(c-y)-(v-y)*(a-x)
        assert(nx*nx+ny*ny+nz*nz>1e-14)
        if i==0 and j==0 then assert(x*nx+y*ny+z*nz>0) end
        if i==j and j==m then assert((up and ny or nz)>0) end
        edge(p,q,i==0 and j==0)
        edge(q,s,j==0 and m==0)
        edge(s,p,m==0 and i==0)
    end
    if up then Profiles.trough(k,0,0,0,0.32,0x765040)
    else Profiles.bell(k,0,0,0,0.078,0.137,0x675240) end
    local open = 0
    for _,e in pairs(edges) do
        if not edges[e.reverse] then assert(e.base) open = open+1 end
    end
    assert(open==8)
end
profile(true)
profile(false)

-- A trough needs the full sill of a furnished living room. Leave the doorway clear.
local function trough(b,x,y,z,w)
    for _,door in ipairs(b.plans[0].doors) do
        if door.street and door.z>0 then assert(abs(x-door.x)>w/2+door.width/2+0.3,b.id) end
    end
    for _,o in ipairs(b.plans[0].openings) do
        if o.face=="front" and abs(o.at-x)+w/2<o.width/2 and near(y-0.1,o.low) then
            return o.space.kind=="living" and o.space.unit.furnished and z-0.062>o.line and z+0.062<o.line+Sills.depth
        end
    end
end

-- The switch is on the left jamb. The right one belongs to the house number.
local function bell(b,x,y,z,w)
    for _,door in ipairs(b.plans[0].doors) do
        if door.street and door.z>0 and near(x,door.x-door.width/2-0.15) then
            return w<0.3 and near(y,b.heights[0]+1.27) and near(z-0.032,door.z+0.19)
        end
    end
end

-- The fold straddles the top rail of a private balcony, never a gallery or a stair.
local function towel(b,x,y,z,w)
    for _,e in ipairs(b.plans[1].walls) do
        if e.kind=="rail" and not e.upright and near(z,e.at) and x-w/2>e.from and x+w/2<e.to then
            return e.a.kind=="balcony" and e.a.unit.furnished and near(y,b.heights[1]+1.087)
        end
    end
end

-- Both the nick in the lip and the wash on the wall start at the underside of an actual sill.
local function mark(b,x,y)
    for _,o in ipairs(b.plans[0].openings) do
        if o.face=="front" and abs(o.at-x)<o.width/2 and near(y,o.low-Sills.height) then return true end
    end
end

local function draw(b,detail,furniture)
    local g = {wallUV=function() end}
    local count,boxes,buttons,towels = 0,0,0,0
    local positions = {}
    local function check(support,x,y,z,w,color)
        assert(detail==0 and z*b.facing>0,b.id)
        assert(support(b,x*b.facing,y-b.y,z*b.facing,w),b.id.." has an unsupported detail")
        positions[#positions+1] = table.concat({x*b.facing,y,z*b.facing,w,color},",")
    end
    function g:box() count = count+12 end
    -- Read the first triangle of the soil, switch face and folded crown in the actual mesh.
    function g:triangle(x,y,z,u,v,r,a,c,t,color)
        count = count+1
        if z~=r then return end
        local depth = z*b.facing-b.d/2
        if color==M.soil+0x594734 then
            check(trough,(x+u)/2,y,(z+t)/2,abs(u-x)+0.032,color)
            for _,item in ipairs(furniture or {}) do
                local dx = abs((x+u)/2+b.x-item.x)-(abs(u-x)+item.w)/2
                local dz = abs((z+t)/2+b.z-item.z)-item.d/2
                assert(dx>0.09 or dz>0.16 or item.y+item.h<=y-0.1,b.id.." has an obstructed planter")
            end
            boxes = boxes+1
        elseif z==t and y==v and near(depth,0.222) then
            check(bell,(x+u)/2,(y+c)/2,z,abs(u-x),color)
            buttons = buttons+1
        elseif y==v and v==c and near((z-t)*b.facing,0.028) and depth>1.4 then
            check(towel,(x+u)/2,y,t,abs(u-x),color)
            towels = towels+1
        elseif z==t and (near(depth,0.006) or near(depth,Sills.depth+0.006)) then
            assert(detail==0 and mark(b,x*b.facing,y-b.y),b.id)
            assert(((u-x)*(c-y)-(v-y)*(a-x))*b.facing>0,b.id.." has an inward mark")
        end
    end
    function g:tube(_,_,_,_,_,_,r,tip,n)
        count = count+n*((r>0 and 2 or 0)+(tip>0 and 2 or 0))
    end
    function g:oval(_,_,_,_,_,_,n) count = count+2*n*(n-1) end
    function g:joint() count = count+2 end
    function g:plant() end
    function g:hem() end
    function g:still() end
    function g:vertexCount() return 3*count end
    Facade.draw(g,{x=b.x,z=b.z,homes={b},furniture=furniture},detail)
    if detail==0 and not b.host then
        local doors = 0
        for _,d in ipairs(b.plans[0].doors) do
            if d.street and d.z>0 and not b.glazed then doors = doors+1 end
        end
        assert(buttons==doors and boxes<=(b.layout=="gallery" and 2 or 1) and towels<=1,b.id)
    end
    return count,boxes,buttons,towels,table.concat(positions,"|")
end

local nearFaces,plants,switches,linen = 0,0,0,0
local world = require("engine.world").new(require("games.linden").layout)
for _,b in ipairs(Stock.all()) do
    local furniture = world.grid:at(b.x,b.z).furniture
    local faces,p,s,t,positions = draw(b,0,furniture)
    local turned = setmetatable({facing=-(b.facing or 1),cos=-b.cos},{__index=b})
    local street = {}
    for i,item in ipairs(furniture or {}) do
        street[i] = setmetatable({x=2*b.x-item.x,z=2*b.z-item.z},{__index=item})
    end
    local mirrored,_,_,_,other = draw(turned,0,street)
    assert(mirrored==faces and positions==other,b.id)
    for detail=1,3 do draw(b,detail) end
    nearFaces,plants,switches,linen = nearFaces+faces,plants+p,switches+s,linen+t
end
-- The original meshes had 380052 faces. Allow 6500 for the fittings, 2500 for the round drains, 10000 for the gutters,
-- 13000 for the fins, louvres and planters of the airport hotel, 1000 for the paving of its terrace, 1500 for the slats
-- before its stores, 5000 for the walled-up windows of the blocks and 3000 for the lintels, sills and eaves shared with
-- the other houses of Klint. 62000 stand on the 23 shared roofs and the flat houses with galleries: beds, loungers,
-- washing, a bar and machines. 5500 are the roller shutters over the shops that have closed for the day and 75000 belong
-- to the two towers with music studios.
assert(nearFaces<565052 and plants>25 and switches>60 and linen>0)
print(("Klint housing · %d triangles, %d planted sills, %d bells and intercoms, %d towels")
    :format(nearFaces,plants,switches,linen))
