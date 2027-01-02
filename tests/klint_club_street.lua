if not ... then package.path = "./?.lua;./?/init.lua;" .. package.path end
local Game = require("games.linden")
local Sites = require("games.linden.klint.clubs.sites")
local Collision = require("engine.world.collision")

-- Check both sides of each house separately so the club cannot displace its neighbour.
local function inventory(world,cell,house,front,yard)
    local street,back = {},{}
    for _,item in ipairs(cell.furniture) do
        if item.seed==house.seed then
            local list = item.y==0 and back or street
            list[#list+1] = item.kind
            assert(world:blocked(item.x,item.z,Game.radius),item.kind)
            assert(math.abs(world:height(item.x,item.z)-item.y)<0.001,item.kind)
            assert(math.abs(item.x-cell.x)+item.w/2<24 and math.abs(item.z-cell.z)+item.d/2<24)
            if item.kind=="cycles" then assert(item.id==12182602045) end
            if item.kind=="bike" then assert(item.id==12205671546) end
        end
    end
    table.sort(street)
    table.sort(back)
    assert(table.concat(street," ")==front,house.address)
    assert(table.concat(back," ")==yard,house.address)
end

-- Walk past the column on the kerb side and behind the shelter on the shop side.
local function path(world,x,z,...)
    local walker = {x=x,z=z}
    assert(not world:blocked(x,z,Game.radius))
    for _,point in ipairs({...}) do
        local u,v = unpack(point)
        world:move(walker,u-walker.x,v-walker.z,Game.radius)
        assert(math.abs(walker.x-u)+math.abs(walker.z-v)<0.001,("Blocked near %.2f, %.2f"):format(u,v))
    end
end

local function check(world)
    local function block(address)
        local p = Sites[address]
        local cell = world.grid:at(p.x,p.z)
        assert(cell.clubHouse.club==p and cell.clubHouse.rebuilt)
        return cell
    end
    local ruby = block("7 East Cut Avenue")
    assert(ruby.rebuilt and not ruby.furniture and not ruby.grit and not ruby.streetTrees)
    local press = block("21 Civic Avenue")
    assert(not press.rebuilt and not press.streetTrees and #press.furniture==14)
    assert(press.houses[1].address=="19 Civic Avenue")
    inventory(world,press,press.houses[1],"mailbox news washday","cycles dumpster sacks yardlight")
    inventory(world,press,press.clubHouse,"pillar","dumpster freight sacks")
    path(world,267,11966.55,{283,11966.55},{283,11967.85},{288,11967.85},{288,11966.55},{300,11966.55})

    local crown = block("9 Crown Street")
    assert(not crown.rebuilt and #crown.furniture==11 and #crown.streetTrees==1)
    inventory(world,crown,crown.clubHouse,"bike hedge hedge news newspapers","lime pallets sacks")
    local plane = crown.streetTrees[1]
    assert(plane.species=="plane" and plane.x==416.4 and plane.z==12319)
    assert(not Collision.overlaps(crown.clubHouse,plane.x,plane.z,plane.h*0.32))
    path(world,417.2,12340,{417.2,12350.86},{435,12350.86},{435,12349.65},{442.25,12349.65},
        {442.25,12350.65},{449,12350.65},{449,12351.25},{455,12351.25})
    print("Klint · 25 street and yard fixtures, Crown Street plane and both club approaches")
end

if ... then return check end
check(require("engine.world").new(Game.layout))
