local Street = require("games.linden.klint.streets")
local Walk = require("games.linden.klint.sidewalk")
local M = require("games.linden.scenery.materials")
local Collision = require("engine.world.collision")
local bounds = require("games.linden.klint.plan").bounds
local world = require("engine.world").new(require("games.linden").layout)
local soil,moss = M.soil+0x49432d,M.soil+0x575637
local function ignore() end
local mesh = {box=ignore,tube=ignore,joint=ignore,oval=ignore}
local plants,leafFaces = 0,0

-- Query the actual furniture, refuse stands and masonry. Use the grate under each street tree.
local function root(x,z)
    assert(Walk.lift(x,z)==0.15)
    local plant = {x=x,z=z}
    world:solids(x-0.2,z-0.2,x+0.2,z+0.2,function(box)
        if box.vegetation then box={x=box.x,z=box.z,y=0.135,w=1.08,h=0.033,d=1.08} end
        local y = box.y or 0
        if y>0.28 or y+box.h<0.15 or not Collision.overlaps(box,x,z,0.2) then return end
        assert(not Collision.overlaps(box,x,z,0.01),("Buried root at %.3f, %.3f"):format(x,z))
        plant[#plant+1] = box
    end)
    plants = plants+1
    return plant
end

-- Test the folded edges as well as the centre. A circular bound alone rejects leaves by steps.
function mesh:triangle(x,y,z,u,v,w,a,b,c,color)
    local leaf = color-color%0x1000000==M.leaves and y>=0.15
    if color~=soil and color~=moss and not leaf then self.plant=nil return end
    local cell = self.cell
    if not self.plant then
        assert(color==soil and self.detail==0)
        self.plant = root(cell.x+x,cell.z+z)
    end
    local p = self.plant
    local function point(px,py,pz)
        local q = {x=cell.x+px,y=py,z=cell.z+pz}
        assert((q.x-p.x)^2+(q.z-p.z)^2<0.19^2 and py>=0.15 and py<0.28)
        return q
    end
    local i,j,k = point(x,y,z),point(u,v,w),point(a,b,c)
    if leaf then leafFaces = leafFaces+1 end
    for _,box in ipairs(p) do
        assert(Collision.trace(box,i,j,0.002)==1 and Collision.trace(box,j,k,0.002)==1
            and Collision.trace(box,k,i,0.002)==1,("Covered plant at %.3f, %.3f"):format(p.x,p.z))
    end
end

world.grid:visit(bounds.left,bounds.top,bounds.right,bounds.bottom,function(cell)
    for detail=0,1 do
        mesh.cell,mesh.detail,mesh.plant = cell,detail,nil
        Street.draw(mesh,cell,detail)
    end
end)
assert(plants==338 and leafFaces>=plants*16 and leafFaces<=plants*24)
print(("Klint · %d clear joints, %d folded leaves"):format(plants,leafFaces/4))
