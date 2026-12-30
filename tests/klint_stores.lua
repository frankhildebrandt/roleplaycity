local Game = require("games.linden")
local Look = require("games.linden.character.look")
local Holdings = require("tests.holdings")
local venue = require("games.linden.character.venues")
local Places = require("games.linden.economy.places")
local Cart = require("games.linden.economy.cart")
local Actions = require("games.linden.economy.actions")
local world = require("engine.world").new(Game.layout)
local player = Game.spawn(1,"Robin")
local players = {player}
local branches, hats = 0, 3
player.created, player.state.look = true, Look.encode(Look.neutral())
Game.characters.join(player)

local function cross(origin, direction)
    player.move = {x=0, z=direction}
    Game.updateDoors(world, players, 0.4, Game.radius)
    assert(not world:blocked(origin.x,origin.z+0.16,Game.radius))
    player.move = nil
end

local port = require("games.linden.island.atlas").targets.klint
player.x,player.z = port.x,port.z
for _,site in ipairs(require("games.linden.klint.stores")) do
    local origin = site.origin
    local function walk(x,z)
        local tx,tz = origin.x+x,origin.z+z
        world:move(player,tx-player.x,tz-player.z,Game.radius)
        assert(math.abs(player.x-tx)+math.abs(player.z-tz)<0.001, site.name.." blocked at "..x..","..z)
    end
    assert(Game.action(world,player,players,"travel:"..site.id))
    Game.updateDoors(world,players,0,Game.radius)
    assert(not venue(player) and not Places.at(world,player))
    assert(world:blocked(origin.x,origin.z+0.16,Game.radius))
    walk(0,1.1)
    cross(origin,-1)
    walk(0,-2)
    assert(Game.location(world,player) == site.name)
    if site.service == "shop" then
        local look = Look.decode(player.state.look)
        hats = hats+1
        look.headwear = hats
        walk(0,-9.6)
        for side=-1,1,2 do
            walk(side*4.47,-9.6)
            assert(venue(player)=="shop" and select(2,venue(player))==site)
            walk(0,-9.6)
        end
        assert(not Holdings.has(player.closet,"headwear",hats))
        assert(not Game.characters.equip(player,Look.encode(look)))
        assert(Holdings.wear(player,Look.encode(look)))
        assert(Holdings.has(player.closet,"headwear",hats))
        walk(0,-2)
    else
        local counter = Places[site.id]
        local order = Cart.order(site.id,{[counter.stock[1]]=1},"cash")
        local wallet = require("games.linden.economy.record").new()
        assert(Actions.apply(wallet,Places.at(world,player),order)=="far")
        walk(counter.x-origin.x,-2)
        assert(Places.at(world,player)==site.id,site.name)
        assert(Actions.apply(wallet,site.id,order)=="bought")
        walk(0,-2)
        walk(0,-9)
        if site.till then
            require("tests.klint_branches")(world,player,walk,site,counter)
            branches = branches+1
        end
        if site.id=="klintmorrow" then
            local function useDoor(verb)
                local action,door = Game.interaction(world,player,players)
                assert(action==verb and door.style=="privacy" and door.single and not door.automatic)
                assert(Game.action(world,player,players,"use"))
                Game.updateDoors(world,players,0.8,Game.radius)
                assert(world:blocked(door.x,door.z,Game.radius)==(verb=="close"))
                return door
            end
            local function stall(x)
                walk(x,-19.55)
                local door = useDoor("open")
                walk(x,-21.32)
                assert(useDoor("close")==door)
                walk(x,-21.64)
                local verb,seat = Game.interaction(world,player,players)
                assert(verb=="sit" and seat.object.shape.id=="polizei_wc")
                assert(Game.action(world,player,players,"use") and player.state.sitting)
                assert(Game.action(world,player,players,"use") and not player.state.sitting)
                walk(x,-21.32)
                assert(useDoor("open")==door)
                walk(x,-19.55)
                assert(useDoor("close")==door)
            end
            local function visit(x,stalls)
                walk(x,-15.5)
                walk(x,-15.84)
                local verb,door = Game.interaction(world,player,players)
                assert(verb=="open" and door.object.shape.id=="restaurant_schiebetuer")
                assert(Game.action(world,player,players,"use") and world.open[door.id])
                walk(x,-17.24)
                assert(Game.action(world,player,players,"use") and not world.open[door.id])
                if stalls then
                    walk(x,-19.55)
                    for _,u in ipairs(stalls) do stall(u) end
                    walk(x,-19.55)
                else walk(x,-20.4) end
                assert(Game.location(world,player)==site.name)
                walk(x,-17.24)
                assert(Game.action(world,player,players,"use") and world.open[door.id])
                walk(x,-15.84)
                assert(Game.action(world,player,players,"use") and not world.open[door.id])
                walk(x,-15.5)
            end
            walk(-6,-9)
            walk(-6,-15.5)
            visit(-7.03,{-8.135,-6.565})
            visit(-3.73,{-5.10,-4.05,-3.00})
            walk(-6,-15.5)
            walk(-6,-9)
            walk(3.76,-9)
            walk(3.76,-11)
            for _,z in ipairs({-11,-12.53}) do
                walk(-4.3,z)
                walk(5.96,z)
            end
            walk(5.96,-15.5)
            visit(-0.5)
            visit(3.3)
            visit(7.1)
            walk(5.96,-15.5)
            walk(5.96,-11.5)
            walk(3.76,-11.5)
            walk(3.76,-9)
            walk(0,-9)
        end
        walk(0,-2)
    end
    Game.updateDoors(world,players,3,Game.radius)
    walk(0,-0.9)
    cross(origin,1)
    walk(0,3.5)
    assert(not venue(player))
    Game.updateDoors(world,players,3,Game.radius)
    assert(world:blocked(origin.x,origin.z+0.16,Game.radius))
end
assert(branches>=6)
