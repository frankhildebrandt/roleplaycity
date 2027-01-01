local Frame = require("games.linden.scenery.city.frame")
local walkway = require("games.linden.klint.airport.airfield.walkway")
local welcome = require("games.linden.klint.airport.terminal.welcome")
local Finishes = require("games.linden.klint.airport.terminal.finishes")
local bounds = require("games.linden.klint.plan").bounds
local Quays = require("games.linden.klint.quays")
local Waterfront = require("games.linden.klint.waterfront")
local Paths = require("games.linden.klint.park.paths")
local Basins = require("games.linden.klint.park.basins")
local Court = require("games.linden.klint.park.court")
local stops = require("games.linden.klint.transit.stops")
local Markings = require("games.linden.klint.parking.markings")
local Sites = require("games.linden.klint.parking.sites")
local origin = {x=0,y=0,z=0,yaw=0}
local mesh = {}

-- Count the same faces as native Geometry and reject collapsed strips at bends.
function mesh:triangle(x,y,z,u,v,w,a,b,c)
    local nx = (v-y)*(c-z)-(w-z)*(b-y)
    local ny = (w-z)*(a-x)-(u-x)*(c-z)
    local nz = (u-x)*(b-y)-(v-y)*(a-x)
    assert(nx*nx+ny*ny+nz*nz>1e-16,("Collapsed face at %g, %g, %g"):format(x,y,z))
    self.count = self.count+1
end
function mesh:box() self.count = self.count+12 end
function mesh:plant() end
function mesh:still() end
function mesh:tube(_,_,_,_,_,_,base,tip,n)
    assert(base>0 and tip>=0)
    self.count = self.count+n*(tip>0 and 4 or 2)
end
function mesh:oval(_,_,_,_,_,_,n)
    self.count = self.count+2*n*(math.floor(n/2)-1)
end

local function ignore() end
local function fixtures(k)
    local site = {light=ignore,solid=ignore,sign=ignore,seat=ignore,post=ignore}
    function site.part(draw,x,z,turn,...)
        draw(k:at(x,0,z,turn),...)
    end
    return site
end

-- Draw all wall sections in their own tiles, without unrelated trees and boulders.
local function walls(detail)
    for i=math.floor(bounds.left/48),math.ceil(bounds.right/48) do
        for j=math.floor(bounds.top/48),math.ceil(bounds.bottom/48) do
            local cell = {x=i*48,z=j*48,solids={}}
            Quays.populate(cell)
            Waterfront.draw(mesh,cell,detail)
        end
    end
end

local function park(k)
    for x=-72,72,48 do
        for z=-168,168,48 do
            Paths.draw(k,x,z)
            if math.abs(x)<48 and math.abs(z+96)<48 then
                Basins.reservoir(k:at(0,0,-96),x,z)
            end
        end
    end
    Court.draw(k:at(28,0,120))
end

-- Limit each location separately to the triangle counts measured when it was last reworked.
for detail=0,3 do
    local k = Frame.new(mesh,origin,origin,detail)
    local site = fixtures(k)
    local total,limit = 0,0
    mesh.count = 0
    local function check(name,...)
        local budget = select(detail+1,...)
        assert(mesh.count>0 and mesh.count<=budget,
            ("%s LOD %d has %d triangles, budget %d"):format(name,detail,mesh.count,budget))
        total,limit = total+mesh.count,limit+budget
        mesh.count = 0
    end
    walkway(k:at(84,0,48))
    welcome(site)
    Finishes.install(site)
    check("Ironhook",17297,8561,102,102)
    walls(detail)
    check("Quays",388000,198000,89000,30500)
    park(k)
    check("Park",16643,9580,3316,2216)
    stops(site)
    check("Shelters",34064,16648,1188,12)
    for _,p in ipairs(Sites) do
        local frame = k:at(p.x,p.y,p.z,math.deg(p.yaw))
        if p.floors then Markings.garage(frame,p)
        elseif detail<2 then Markings.lot(frame,p) end
    end
    check("Parking",14114,14114,720,720)
    print(("Klint · arrival LOD %d · %d / %d triangles"):format(detail,total,limit))
end
