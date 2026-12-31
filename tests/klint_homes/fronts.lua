local Facade = require("games.linden.klint.homes.facade")
local Stock = require("games.linden.klint.homes.stock")
local Sills = require("games.linden.klint.homes.facade.sills")
local abs = math.abs
local function near(a,b) return abs(a-b)<0.0001 end

-- A box needs the full sill of a furnished living room. Leave the downpipe and the doorway clear.
local function trough(b,x,y,z,w,h,d)
    if b.layout=="block" then assert(abs(x-(b.w/2-0.69))>w/2+0.1,b.id) end
    for _,door in ipairs(b.plans[0].doors) do
        if door.street and door.z>0 then assert(abs(x-door.x)>w/2+door.width/2+0.3,b.id) end
    end
    for _,o in ipairs(b.plans[0].openings) do
        if o.face=="front" and abs(o.at-x)+w/2<o.width/2 and near(y-h/2,o.low) then
            return o.space.kind=="living" and o.space.unit.furnished and z-d/2>o.line and z+d/2<o.line+Sills.depth
        end
    end
end

-- The switch is on the left jamb. The right one belongs to the house number.
local function bell(b,x,y,z,w,h,d)
    for _,door in ipairs(b.plans[0].doors) do
        if door.street and door.z>0 and near(x,door.x-door.width/2-0.15) then
            return w<0.3 and y+h/2<b.heights[0]+1.6 and z-d/2<=door.z+0.19 and z+d/2>door.z+0.19
        end
    end
end

-- The fold straddles the top rail of a private balcony, never a gallery or a stair.
local function towel(b,x,y,z,w,h,d)
    for _,e in ipairs(b.plans[1].walls) do
        if e.kind=="rail" and not e.upright and near(z,e.at) and x-w/2>e.from and x+w/2<e.to then
            return e.a.kind=="balcony" and e.a.unit.furnished and abs(y-b.heights[1]-1.08)<h/2 and d>=0.07
        end
    end
end

-- Both the nick in the lip and the wash on the wall start at the underside of an actual sill.
local function mark(b,x,y)
    for _,o in ipairs(b.plans[0].openings) do
        if o.face=="front" and abs(o.at-x)<o.width/2 and near(y,o.low-Sills.height) then return true end
    end
end

local function draw(b,detail)
    local g = {wallUV=function() end}
    local count,boxes,buttons,towels = 0,0,0,0
    local positions = {}
    function g:box(x,y,z,w,h,d,color)
        count = count+12
        local support
        if h==0.105 and d==0.116 then support,boxes = trough,boxes+1
        elseif d==0.033 and (h==0.137 or h==0.32) then support,buttons = bell,buttons+1
        elseif h==0.012 and d==0.09 then support,towels = towel,towels+1 end
        if support then
            assert(detail==0 and z*b.facing>0,b.id)
            assert(support(b,x*b.facing,y-b.y,z*b.facing,w,h,d),b.id.." has an unsupported detail")
            positions[#positions+1] = table.concat({x*b.facing,y,z*b.facing,w,color},",")
        end
    end
    function g:triangle(x,y,z,u,v,r,a,c,t)
        count = count+1
        if z~=r or z~=t then return end
        local depth = z*b.facing-b.d/2
        if near(depth,0.006) or near(depth,Sills.depth+0.006) then
            assert(detail==0 and mark(b,x*b.facing,y-b.y),b.id)
            assert(((u-x)*(c-y)-(v-y)*(a-x))*b.facing>0,b.id.." has an inward mark")
        end
    end
    function g:tube(_,_,_,_,_,_,r,tip,n)
        count = count+n*((r>0 and 2 or 0)+(tip>0 and 2 or 0))
    end
    function g:vertexCount() return 3*count end
    Facade.draw(g,{x=b.x,z=b.z,homes={b}},detail)
    if detail==0 and not b.host then
        local doors = 0
        for _,d in ipairs(b.plans[0].doors) do
            if d.street and d.z>0 then doors = doors+1 end
        end
        assert(buttons==doors and boxes<=(b.layout=="gallery" and 2 or 1) and towels<=1,b.id)
    end
    return count,boxes,buttons,towels,table.concat(positions,"|")
end

local nearFaces,plants,switches,linen = 0,0,0,0
for _,b in ipairs(Stock.all()) do
    local faces,p,s,t,positions = draw(b,0)
    local turned = setmetatable({facing=-(b.facing or 1)},{__index=b})
    local mirrored,_,_,_,other = draw(turned,0)
    assert(mirrored==faces and positions==other,b.id)
    for detail=1,3 do draw(b,detail) end
    nearFaces,plants,switches,linen = nearFaces+faces,plants+p,switches+s,linen+t
end
-- The undecorated street meshes had 380052 triangles across the housing stock.
assert(nearFaces<385000 and plants>25 and switches>60 and linen>0)
print(("Klint housing · %d triangles, %d planted sills, %d bells and intercoms, %d towels")
    :format(nearFaces,plants,switches,linen))
