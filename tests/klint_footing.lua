local Aprons = require("games.linden.klint.homes.aprons")
local Basins = require("games.linden.klint.park.basins")
local Court = require("games.linden.klint.park.court")
local Fountain = require("games.linden.klint.park.fountain")
local Hotels = require("games.linden.klint.hotels.sites")
local Paths = require("games.linden.klint.park.paths")
local Sound = require("games.linden.sound.ground")
local Stock = require("games.linden.klint.homes.stock")
local Terrain = require("games.linden.island.terrain")
local Walk = require("games.linden.klint.sidewalk")
local world = require("engine.world").new(require("games.linden").layout)
local park,dry = Paths.origin,{snow=0,moisture=0}

-- Soles rest on the drawn surface, and it sounds like what it is made of.
local function stands(x,z,top,kind)
    local y = Terrain.height(park.x+x,park.z+z)
    assert(math.abs(y-top)<0.001,("Feet off by %.3f m in the park at %g, %g"):format(y-top,x,z))
    assert(Sound(world,park.x+x,park.z+z,y,0,true,dry)==kind,kind)
end

stands(0,-96-41,Basins.walk.top,"gravel")
stands(40,-96,Basins.walk.top,"gravel")
stands(0,12,Fountain.plates[2].top,"paving")
stands(0,17,Fountain.plates[1].top,"paving")
stands(28,120,Court.top+0.003,"asphalt")
stands(20,120,Court.top,"asphalt")
stands(0,60,0.022,"paving")
stands(-32,64,0,"grass")

for _,hotel in ipairs(Hotels) do
    for _,rug in ipairs(hotel.rugs) do
        assert(math.abs(Terrain.height(hotel.x+rug.x,hotel.z+rug.z)-rug.top)<0.001,hotel.name)
    end
end

local blocks,gardens = 0,0
for _,b in ipairs(Stock.all()) do
    local function check(a)
        local x,z = b:point(a.x,a.z)
        assert(Terrain.floor(x,z) or Terrain.height(x,z)>=b.y+a.top-0.001,("Sunken feet beside %s"):format(b.address or b.id))
    end
    if b.layout=="block" then
        for i,a in ipairs(Aprons.block(b)) do
            check(a)
            blocks = blocks+1
            if i>1 then
                local x,z = b:point(a.x,a.z+a.d/2)
                assert(math.abs(Walk.lift(x,z)-b.y-a.top)<0.001,"Step between the pavement and the strip beside "..b.address)
            end
        end
    elseif b.layout=="cottage" then
        for _,s in ipairs(b.plans[0].spaces) do
            if s.kind=="garden" then
                local _,terrace = Aprons.garden(s)
                check(terrace)
                gardens = gardens+1
            end
        end
    end
end
assert(blocks>0 and gardens>0)
print(("Klint · feet on the park paths, %d paved strips and %d terraces"):format(blocks,gardens))
