local Game = require("games.linden")
local bounds = require("games.linden.klint.plan").bounds
local Street = require("games.linden.klint.streets")
local Freight = require("games.linden.klint.freight")
local Shipyard = require("games.linden.klint.shipyard")
local quarters = require("games.linden.klint.quarters")
local Mexico = require("games.linden.klint.quarters.mexico")
local Frame = require("games.linden.scenery.city.frame")
local world = require("engine.world").new(Game.layout)
local Motors = require("games.linden.klint.motors")
local mesh = {}

-- Count the triangles emitted by native Geometry, including caps and the poles of each oval.
function mesh:triangle(x,y,z,u,v,w,a,b,c)
    local nx = (v-y)*(c-z)-(w-z)*(b-y)
    local ny = (w-z)*(a-x)-(u-x)*(c-z)
    local nz = (u-x)*(b-y)-(v-y)*(a-x)
    assert(nx*nx+ny*ny+nz*nz>1e-14,"Collapsed face")
    self.count = self.count+1
end
function mesh:box(_,_,_,w,h,d)
    assert(w>0 and h>0 and d>0)
    self.count = self.count+12
end
function mesh:tube(x,y,z,u,v,w,r,tip,n)
    assert((x-u)^2+(y-v)^2+(z-w)^2>1e-12 and r>0 and tip>=0)
    self.count = self.count+n*(tip>0 and 4 or 2)
end
function mesh:oval(_,_,_,w,h,d,n)
    assert(w>0 and h>0 and d>0)
    self.count = self.count+2*n*(math.floor(n/2)-1)
end
function mesh:joint() self.count = self.count+2 end
function mesh:vertexCount() return 3*self.count end
function mesh:flag() end
function mesh:hem() end
function mesh:plant() end
function mesh:still() end

local function freight(g,cell,detail)
    if cell.freight then Freight.draw(g,cell,detail) end
end

-- Casa del Sol is drawn from the civic skyline, outside the ordinary house list.
local civic = {}
for _,site in ipairs(require("games.linden.klint.civic.sites")) do
    if Mexico[site.address] then civic[world.grid:at(site.x,site.z)] = site end
end
local function frontages(g,cell,detail)
    quarters(g,cell,detail)
    local site = civic[cell]
    if site and detail<=1 then
        Mexico[site.address](Frame.new(g,cell,site,detail):at(0,0,site.d/2),site)
    end
end

-- Bound the busiest tile as well as the cost of repeating a detail across every street.
local function budget(name,draw,peak,limits)
    local total = {0,0,0,0}
    world.grid:visit(bounds.left,bounds.top,bounds.right,bounds.bottom,function(cell)
        local previous = peak
        for i=1,4 do
            mesh.count = 0
            draw(mesh,cell,i-1)
            assert(mesh.count<=previous,("%s at %d, %d · LOD %d reached %d triangles")
                :format(name,cell.x,cell.z,i-1,mesh.count))
            total[i] = total[i]+mesh.count
            previous = mesh.count
        end
    end)
    assert(total[1]>total[2] and total[2]>0,name)
    for i,limit in ipairs(limits) do
        assert(total[i]<=limit,("%s · LOD %d used %d of %d triangles"):format(name,i-1,total[i],limit))
    end
    print(("Klint · %s · LOD 0–3 · %s triangles"):format(name,table.concat(total,", ")))
end

budget("streets",Street.draw,3600,{565000,370000,94000,45000})
budget("quarters",frontages,5000,{47100,15600,5000,0})
budget("freight",freight,40500,{140000,54000,12600,10400})
budget("shipyard",Shipyard.draw,18000,{92000,49000,13500,10000})
budget("motors",Motors.draw,80000,{197000,70500,17000,10800})
