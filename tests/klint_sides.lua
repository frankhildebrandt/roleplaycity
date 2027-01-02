-- No converted ground floor, hotel or public building shows a blind wall to the street, from the doorstep to the skyline.
local Game = require("games.linden")
local Civic = require("games.linden.klint.civic")
local Community = require("games.linden.klint.community")
local Hospitality = require("games.linden.klint.hospitality")
local Hotels = require("games.linden.klint.hotels")
local Salons = require("games.linden.klint.salons")
local M = require("games.linden.scenery.materials")
local bounds = require("games.linden.klint.plan").bounds
local world = require("engine.world").new(Game.layout)
local mesh = {}
local function ignore() end
for _,name in ipairs({"box","tube","oval","joint","hem","sheet","flag","plant","still","wallUV"}) do mesh[name] = ignore end
function mesh:vertexCount() return 0 end

-- Collect the glass that lies within 30 cm of the side wall, either below the flats or in their own storeys.
function mesh:triangle(x,y,z,u,v,w,a,b,c,color)
    if math.abs(x-self.wall)>0.3 or math.abs(u-x)>0.01 or math.abs(a-x)>0.01 or math.max(y,v,b)>4~=self.flats then return end
    if M.isPane(color) then self.area = self.area+math.abs((v-y)*(c-z)-(w-z)*(b-y))/2 end
end

local function glazed(cell,house,draw,flats)
    for detail=0,3 do
        mesh.flats,mesh.area,mesh.wall = flats or false,0,house.x+cell.sx*house.w/2-(detail==3 and 0 or cell.x)
        draw(mesh,cell,detail)
        assert(mesh.area>house.d*0.9,("%s shows %.1f m2 of glass at LOD %d"):format(house.address,mesh.area,detail))
    end
end

-- Casa del Sol stands 34 cm beside its neighbour and keeps its closed walls. The Old Town Hall has real windows.
local civic = {}
for _,s in ipairs(require("games.linden.klint.civic.sites")) do
    if s.rooms and s.rooms~="shelter" then civic[world.grid:at(s.x,s.z)] = s end
end

local houses,salons,halls,venues,planters = 0,0,0,0,0
world.grid:visit(bounds.left,bounds.top,bounds.right,bounds.bottom,function(cell)
    local hall = cell.hotel or civic[cell]
    if hall then
        halls = halls+1
        glazed(cell,hall,cell.hotel and Hotels.draw or Civic.draw)
    end
    if cell.salonHouse then
        salons = salons+1
        glazed(cell,cell.salonHouse,Salons.draw)
    end
    -- Side B opens to the courtyard, so its street front is the rear of the plot.
    if cell.hospitality and cell.hospitality.house.style=="loft" then
        venues = venues+1
        glazed(cell,cell.hospitality.house,Hospitality.draw,true)
    end
    if not cell.communityBlock then return end
    houses = houses+1
    glazed(cell,cell.communityBlock,Community.draw)
    for _,item in ipairs(cell.furniture or {}) do
        planters = planters+1
        -- A person passes between the planter and the kerb.
        local x = item.x+cell.sx*(item.d/2+Game.radius+0.05)
        assert(not world:blocked(x,item.z,Game.radius),("Planter blocks the walk at %.1f / %.1f"):format(item.x,item.z))
    end
end)
print(("Klint · windows along %d side streets, %d planters"):format(houses+salons+halls+venues,planters))
assert(houses==15 and salons==6 and halls==5 and venues==1 and planters>=15)
