local bounds = require("games.linden.klint.plan").bounds
local Furniture = require("games.linden.klint.furniture")
local Frame = require("games.linden.scenery.city.frame")
local design = require("games.linden.klint.oldtown.design")
local planting = require("games.linden.klint.oldtown.planting")
local Materials = require("games.linden.scenery.materials")
local mesh = {grass=require("tests.ground_cover").grass}

-- The foot of a pot is the lowest ring of terracotta. Its corners average to the place of the pot.
function mesh:clay(x,y,z)
    local p = self.pot
    if not p or y<p.y-0.0001 then
        p = {x=0,y=y,z=0,corners=0}
        self.pot = p
    elseif y>p.y+0.0001 then
        return
    end
    p.x,p.z = (p.x*p.corners+x)/(p.corners+1),(p.z*p.corners+z)/(p.corners+1)
    p.corners = p.corners+1
end

function mesh:triangle(x,y,z,u,v,w,a,h,c,color)
    self.count = self.count+1
    self.top = math.max(self.top,y,v,h)
    if color-color%0x1000000~=Materials.concrete then return end
    self:clay(x,y,z)
    self:clay(u,v,w)
    self:clay(a,h,c)
end

function mesh:box() self.count = self.count+12 end
function mesh:tube(_,_,_,_,_,_,_,_,n) self.count = self.count+4*n end

function mesh:plant() assert(not self.root) self.root=true end
function mesh:still() assert(self.root) self.root=false end

local function draw(cell,site,detail,model,profile)
    mesh.count,mesh.top,mesh.pot = 0,0,nil
    model(Frame.new(mesh,cell,site,detail),site,profile)
    assert(not mesh.root)
    return mesh.count
end

-- Check the whole frontage, including the walking line between beds and kerb furniture.
local function check(world,cell,item)
    assert(item.h<1 and world:blocked(item.x,item.z,0.2))
    for _,b in ipairs(cell.houses) do
        local u = item.x-b.x
        if math.abs(u)<b.w/2 then
            assert(math.abs(u)-item.w/2>4)
            assert(not Furniture.acrossShutter(b,u,item.w))
        end
    end
    for i=-2,2 do
        local x = item.x+i*item.w/4
        assert(math.abs(world:height(x,item.z)-item.y)<0.001)
        assert(not world:blocked(x,cell.z+cell.sz*14.55,0.35),cell.name)
    end
    local model = item.model.draw
    local near = draw(cell,item,0,model)
    assert(mesh.top<1.2)
    local medium = draw(cell,item,1,model)
    assert(near>medium and medium>0 and draw(cell,item,2,model)==0 and draw(cell,item,3,model)==0)
end

return function(world)
    local styles,count,pots,weeds = {},0,0,0
    world.grid:visit(bounds.left,bounds.top,bounds.right,bounds.bottom,function(cell)
        for _,item in ipairs(cell.furniture or {}) do
            -- Troughs along a side street belong to tests/klint_sides.lua.
            if item.kind=="trough" and not item.cos then
                check(world,cell,item)
                styles[cell.style] = true
                count = count+1
            end
        end
        for _,b in ipairs(cell.oldtown or {}) do
            if not b.home and not b.shed then
                local _,p = design(b)
                if draw(cell,b,0,planting,p)>0 then
                    assert(not b.shop and not b.berth)
                    if mesh.pot then
                        local x,z = cell.x+mesh.pot.x,cell.z+mesh.pot.z
                        assert(math.abs(world:height(x,z)-mesh.pot.y)<0.001,b.address)
                        assert(not world:blocked(x+b.sin,z+b.cos,0.35),b.address)
                        pots = pots+1
                    else
                        weeds = weeds+1
                    end
                end
            end
        end
    end)
    for _,style in ipairs({"quay","loft","estate","tenement","luxury","finance"}) do
        assert(styles[style],style)
    end
    assert(pots>0 and weeds>0)
    print(("Klint · %d street troughs, %d old town pots and %d wild patches"):format(count,pots,weeds))
end
