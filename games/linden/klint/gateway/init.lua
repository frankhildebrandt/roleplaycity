local Build = require("games.linden.klint.community.build")
local Frame = require("games.linden.scenery.city.frame")
local Gateway = {}
local horizon = {x=0,z=0}
local store = require("games.linden.klint.gateway.stores")[1]
local design = require("games.linden.klint.gateway.hoppers")
local report = require("games.linden.klint.lamp")
-- The shops of the community count up from 1 and share the range of door numbers.
local number = 90
local diner = Build.new(number,store.name,store.origin.x,store.origin.z,11,16,design)
design.fit(diner)

local function owns(cell)
    return math.abs(cell.x-diner.x)<24 and math.abs(cell.z-diner.z)<24
end

function Gateway.install(objects) diner:install(objects) end

-- The plot lies wholly within one 48 m tile.
function Gateway.populate(cell)
    if not owns(cell) then return end
    cell.diner = diner
    for _,box in ipairs(diner.solids) do table.insert(cell.solids,box) end
    cell.venues = cell.venues or {}
    table.insert(cell.venues,{target=store,x=diner.x,z=diner.z-diner.depth/2,rx=diner.half,rz=diner.depth/2})
end

function Gateway.draw(g,cell,detail)
    if not cell.diner then return end
    local k = Frame.new(g,detail==3 and horizon or cell,diner,detail)
    design.draw(k)
    if detail>1 then return end
    for _,box in ipairs(diner.boxes) do k:box(unpack(box)) end
end

function Gateway.label(fonts,cell)
    if not cell.diner then return end
    for _,s in ipairs(diner.labels) do fonts.bold:sign(unpack(s)) end
    design.label(fonts,diner)
end

-- The kitchen has no daylight, so its lamps burn around the clock.
function Gateway.lights(renderer,cell)
    if not cell.diner then return end
    for _,l in ipairs(diner.lights) do report(renderer,unpack(l)) end
end

function Gateway.ground(x,z)
    if z<=diner.z and z>=diner.z-diner.depth and math.abs(x-diner.x)<=diner.half then return diner.y end
end

return Gateway
