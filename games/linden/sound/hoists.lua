local Hoists = require("games.linden.klint.motors.highside.hoists")
local slot = 51

-- A click at the control, then the pump hums for as long as the nearest lift travels.
return function(bus,world)
    local loudest,side = 0,0
    for _,p in ipairs(Hoists) do
        local gain,pan = bus:locate(p.switch,18)
        local lowered = world.open[p.id] or false
        local last = bus.hoists[p.id]
        if last~=nil and last~=lowered then bus.bank:play("action","tap",gain*0.7,pan,0.85) end
        bus.hoists[p.id] = lowered
        if Hoists.moving(world,p) and gain>loudest then loudest,side = gain,pan end
    end
    bus.bank:loop(slot,"action","electric",loudest*0.32,side,0.62)
end
