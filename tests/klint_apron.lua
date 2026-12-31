local Street = require("games.linden.klint.streets")
local Walk = require("games.linden.klint.sidewalk")
local Profile = require("games.linden.klint.lanes.profile")
local M = require("games.linden.scenery.materials")
local world = require("engine.world").new(require("games.linden").layout)
local bounds = require("games.linden.klint.plan").bounds
local slab,wall,past = Profile.slab,Profile.wall,Profile.past
local function ignore() end
local mesh = {box=ignore,tube=ignore,joint=ignore,oval=ignore}
local target = world.grid:at(227,11869)
local corners,joins = 0,0

-- Each apron ends in a vertical triangle. Its normal must point back into the low corner.
function mesh:triangle(x,y,z,u,v,w,a,b,c,color)
    local cell = self.cell
    local ny = (w-z)*(a-x)-(u-x)*(c-z)
    local endcap = color==M.concrete+0x9b9587 and math.abs(v-Walk.slope(wall))<1e-8
    if not endcap and color~=M.concrete+0x777368 and color~=M.iron+0x484742 then return end
    assert(self.detail<2)
    self.faces[#self.faces+1] = {x,y,z,u,v,w,a,b,c,color}
    if endcap then
        local nx = (v-y)*(c-z)-(w-z)*(b-y)
        local nz = (u-x)*(b-y)-(v-y)*(a-x)
        assert(math.abs(ny)<1e-7 and nx*cell.sx+nz*cell.sz>0)
        self.ends = self.ends+1
        return
    end
    assert(ny>0 and math.min(y,v,b)>0 and math.max(y,v,b)<=Walk.slope(wall))
    local function point(px,pz)
        local i,j = 24-px*cell.sx,24-pz*cell.sz
        assert(math.min(i,j)>=slab-1e-7 and math.min(i,j)<=wall+1e-7 and math.max(i,j)<=past+1e-7)
    end
    point(x,z)
    point(u,w)
    point(a,c)
    assert(Walk.lift(cell.x+(x+u+a)/3,cell.z+(z+w+c)/3)==0)
    self.area = self.area+ny/2
end

-- Both orientations meet on the diagonal, filling the L between the two walks and the threshold.
local area = (past-slab)^2-(past-wall)^2
world.grid:visit(bounds.left,bounds.top,bounds.right,bounds.bottom,function(cell)
    local walk = Walk.at(cell.x,cell.z)
    if not walk or not walk.apron then return end
    local near
    for detail=0,3 do
        mesh.cell,mesh.detail,mesh.area,mesh.ends,mesh.faces = cell,detail,0,0,{}
        Street.draw(mesh,cell,detail)
        if detail<2 then
            assert(math.abs(mesh.area-area)<1e-7 and mesh.ends==2)
            if detail==0 then
                near = mesh.faces
            else
                -- Swapping meshes must not move either lip, the drain or the end of the ramp.
                assert(#mesh.faces==#near)
                for i,face in ipairs(mesh.faces) do
                    for j,v in ipairs(face) do assert(v==near[i][j]) end
                end
                corners = corners+1
                if cell==target then joins = mesh.ends end
            end
        else
            assert(mesh.area==0 and mesh.ends==0)
        end
    end
end)
assert(joins==2 and corners==228)
print(("Klint · %d matching LOD 0/1 corners, %.2f m² each at ground level"):format(corners,area))
