local Bridges = require("games.linden.klint.bridges")
local Plan = require("games.linden.klint.plan")
local mesh = {}

local function key(x,y,z) return ("%.2f %.2f %.2f"):format(x,y,z) end

-- Record every rod in world coordinates and refuse one that a neighbouring tile has drawn already.
function mesh:tube(x,y,z,u,v,w)
    local a,b = {x=x+self.x,y=y,z=z+self.z},{x=u+self.x,y=v,z=w+self.z}
    local p,q = key(a.x,a.y,a.z),key(b.x,b.y,b.z)
    local rod = p<q and p.."|"..q or q.."|"..p
    assert(not self.rods[rod],"Doubled rod "..rod)
    self.rods[rod],self.count = true,self.count+1
    for _,node in ipairs({{at=a,name=p},{at=b,name=q}}) do
        self.nodes[node.name] = self.nodes[node.name] or {at=node.at,members=0}
        self.nodes[node.name].members = self.nodes[node.name].members+1
    end
end
for _,name in ipairs({"box","triangle","joint","oval"}) do mesh[name] = function() end end

local function trace(b,detail)
    mesh.rods,mesh.nodes,mesh.count = {},{},0
    local solids = {}
    for _,offset in ipairs({-72,-24,24,72}) do
        for _,side in ipairs({-24,24}) do
            local cell = {x=b.x+offset,z=b.z+side,solids=solids}
            Bridges.populate(cell)
            mesh.x,mesh.z = cell.x,cell.z
            if detail==3 then mesh.x,mesh.z = 0,0 end
            Bridges.draw(mesh,cell,detail)
        end
    end
    return solids
end

local function carried(solids,p)
    for _,s in ipairs(solids) do
        if math.abs(p.x-s.x)<=s.w/2 and math.abs(p.z-s.z)<=s.d/2 and p.y<=s.h then return true end
    end
end

-- Members either meet at a node of the upper chord or stand on the parapet that players collide with.
local function check(b,detail)
    local solids = trace(b,detail)
    local ends = 0
    for name,node in pairs(mesh.nodes) do
        local p = node.at
        if p.y>1 then assert(node.members>=3,"Loose end at "..name)
        else
            assert(carried(solids,p),"Unsupported foot at "..name)
            if math.abs(math.abs(p.x-b.x)-80)<0.01 then
                assert(node.members==1)
                ends = ends+1
            end
        end
    end
    assert(ends==4,"Missing end post")
    return mesh.count
end

local checked = 0
for _,b in ipairs(Plan.bridges) do
    if b.kind=="truss" then
        local count = check(b,0)
        for detail=1,3 do assert(check(b,detail)==count,"Detail "..detail.." lost a member") end
        checked = checked+count
    end
end
assert(checked>0)
print(("Klint trusses · %d members meet in nodes"):format(checked))
