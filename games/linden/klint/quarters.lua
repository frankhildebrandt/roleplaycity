local Frame = require("games.linden.scenery.city.frame")
local Far = require("games.linden.klint.quarters.far")
local fronts = {}
for _,name in ipairs({"china","italy","ireland","mexico","east","moscow"}) do
    for address,draw in pairs(require("games.linden.klint.quarters."..name)) do
        assert(not fronts[address],address)
        fronts[address] = draw
    end
end

local function decorate(g,cell,detail,houses)
    if not houses then return end
    for _,b in ipairs(houses) do
        local draw = fronts[b.address]
        if draw and (b.homes or not b.rebuilt) then
            local house = b.homes or b
            local site = house.yaw and house or {x=b.x,y=b.y,z=b.z,yaw=b.facing==1 and 0 or math.pi}
            draw(Frame.new(g,cell,site,detail):at(0,0,house.d/2+(b.homes and 0.12 or 0)),b)
        end
    end
end

-- From the third stage on only what shapes the front from afar remains, the map shows none of it.
return function(g,cell,detail)
    if detail>2 then return end
    if detail==2 then g,detail = Far.new(g),1 end
    decorate(g,cell,detail,cell.houses)
    decorate(g,cell,detail,cell.oldtown)
end
