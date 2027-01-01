local Game = require("games.linden")
local Hoists = require("games.linden.klint.motors.highside.hoists")

local function visible(world,point)
    local seen = {}
    world:openDoorsNear(point,Game.visibility,function(id) seen[id]=true end)
    return seen
end

-- Somebody at the control moves one lift for everybody nearby. Everybody else has no say.
return function(world)
    local first,second = Hoists[1],Hoists[2]
    local player = Game.spawn(1,"Robin")
    local function press() return Game.action(world,player,{player},"use") end
    player.x,player.z = first.switch.x+first.at.x-second.at.x,first.switch.z-3
    assert(not Hoists.near(player),"A lift listens from afar")
    for _,p in ipairs(Hoists) do
        local dx,dz = p.switch.x-p.at.x,p.switch.z-p.at.z
        local far = math.sqrt(dx*dx+dz*dz)
        player.x,player.z = p.switch.x+dx/far*0.6,p.switch.z+dz/far*0.6
        assert(not world:blocked(player.x,player.z,Game.radius),"Nobody can stand at the control")
        local verb,target = Game.interaction(world,player,{player})
        assert(verb=="hoist" and target==p)
        assert(press() and world.open[p.id] and visible(world,player)[p.id])
        player.state.activity = nil
        assert(world:blocked(p.at.x,p.at.z,Game.radius),"A lowered lift must stay solid")
        player.state.floor = 1
        assert(not Hoists.near(player))
        player.state.floor = 0
        player.state.cuffs = 1
        assert(not Hoists.near(player))
        player.state.cuffs = nil
    end
    assert(not visible(world,{x=first.at.x+Game.visibility+20,z=first.at.z})[first.id])

    -- The screen follows at the speed of the pump, turns around halfway and starts a new guest at the goal.
    world.hoists = nil
    Hoists.advance(world,10)
    assert(Hoists.height(world,first)==Hoists.low and not Hoists.moving(world,first))
    assert(press() and not world.open[second.id] and world.open[first.id])
    Hoists.advance(world,10+Hoists.travel/2)
    local middle = Hoists.height(world,second)
    assert(Hoists.moving(world,second) and math.abs(middle-(second.high+Hoists.low)/2)<0.001)
    assert(Hoists.height(world,first)==Hoists.low)
    player.state.activity = nil
    assert(press())
    Hoists.advance(world,10+Hoists.travel*0.75)
    assert(Hoists.height(world,second)<middle)
    Hoists.advance(world,10+Hoists.travel*2)
    assert(Hoists.height(world,second)==Hoists.low and not Hoists.moving(world,second))
    for _,p in ipairs(Hoists) do world.open[p.id] = nil end
    world.hoists = nil
end
