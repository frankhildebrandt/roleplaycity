local Frame = require("games.linden.scenery.city.frame")
local Routes = require("games.linden.klint.transit.routes")
local Transit = require("games.linden.klint.transit")
local clearance = require("games.linden.layout").clearance
local origin = {x=0,y=0,z=0,yaw=0}

-- Measure rolled edges and their box replacements in the stop's local frame.
local function bounds(part,detail)
    local mesh = {left=math.huge,right=-math.huge,front=-math.huge}
    local function point(x,y,z)
        if y < 2.45 then return end
        mesh.left,mesh.right = math.min(mesh.left,x),math.max(mesh.right,x)
        mesh.front = math.max(mesh.front,z)
    end
    function mesh:triangle(x,y,z,u,v,w,a,b,c)
        point(x,y,z)
        point(u,v,w)
        point(a,b,c)
    end
    function mesh:box(x,y,z,w,h,d)
        point(x-w/2,y+h/2,z+d/2)
        point(x+w/2,y+h/2,z+d/2)
    end
    function mesh:tube(x,y,z,u,v,w,r)
        if x==0 and z==0 and u==0 and w==0 then self.top = math.max(self.top or 0,v) end
        if x==0 and z==0 and u>0 and w==0 then self.arm = {base=y,bottom=y-r,tip=v,x=u} end
    end
    function mesh:oval() end
    part.draw(Frame.new(mesh,origin,origin,detail),unpack(part.args))
    return mesh
end

local function near(a,b) return math.abs(a-b)<0.00001 end
local function tile(x) return math.floor((x+24)/48)*48 end

-- Find the original breakable post and both faces in the same streaming cell.
local function check(p)
    local c,s = math.cos(p.yaw),math.sin(p.yaw)
    local u = p.kind=="bay" and -1.42 or p.kind and 1.14 or 3.18
    local v = p.kind and 0 or p.id=="breakers" and 1.48 or 0.74
    local x,z = p.x+c*u+s*v,p.z-s*u+c*v
    local cell = {x=tile(x),z=tile(z),solids={},seats={}}
    Transit.populate(cell)
    local post,roof
    for _,box in ipairs(cell.solids) do
        if near(box.x,x) and near(box.z,z) and box.brittle==60 then
            assert(box.w==0.24 and box.d==0.24 and box.h==3.33)
            post = box.item
        end
    end
    assert(post and post.model.draw==post.draw,p.name)
    for _,part in ipairs(cell.transit.parts) do
        if part.args[2]==p then roof = part end
    end
    assert(p.kind or roof,p.name)
    local center
    for detail=0,2 do
        local board = bounds(post,detail)
        local canopy = roof and bounds(roof,detail)
        center = center or (board.left+board.right)/2
        assert(near(board.left,center-0.57) and near(board.right,center+0.57))
        if canopy and v-board.front<=canopy.front then
            local gap = u+board.left-canopy.right
            assert(gap>=0.05,("%s LOD %d roof clearance %.3f m"):format(p.name,detail,gap))
            local arm = assert(board.arm)
            assert(arm.bottom>=roof.args[1]+clearance,p.name.." headroom")
            assert(arm.base<board.top and arm.tip>2.485 and arm.tip<3.275 and near(arm.x,center))
        else
            assert(near(center,0) and not board.arm)
        end
    end
    local far = bounds(post,3)
    assert(not far.arm and not far.top and far.left==math.huge)
    local faces = {0,0}
    for _,label in ipairs(cell.transit.labels) do
        if label.owner==post then
            local dx,dz = label[2]-x,label[4]-z
            local d = math.cos(label[6]-p.yaw)
            assert(near(c*dx-s*dz,center) and near(s*dx+c*dz,d*0.081),p.name)
            local i = d>0 and 1 or 2
            faces[i] = faces[i]+1
        end
    end
    assert(faces[1]==2 and faces[2]==2,p.name)
end

local count = 0
for _,p in ipairs(Routes.points) do
    if p.kind~="island" and p~=Routes.shelter then
        check(p)
        count = count+1
    end
end
print(("Klint Transit · %d two-sided stop boards · LOD 0–3"):format(count))
