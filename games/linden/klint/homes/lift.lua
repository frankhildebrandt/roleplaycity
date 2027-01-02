local Stock = require("games.linden.klint.homes.stock")
local Lift = {}

function Lift.storey(b,n)
    return b.names and b.names[n] or tostring(n+1)
end

local function name(b,n)
    if b.stops then return ("%-6s%s"):format(Lift.storey(b,n),b.stops[n]) end
    if n==0 then return "1     Eingang" end
    local storey = Lift.storey(b,n)
    return ("%s     Wohnungen %sA – %s%s"):format(storey,storey,storey,string.char(64+(b.count[n] or 1)))
end

-- The existing floor menu needs the storeys from top to bottom and one line for each.
local function menu(b)
    b.elevator = {order={},names={},name=b.address}
    for n=b.top,0,-1 do
        if b.plans[n].lift then
            table.insert(b.elevator.order,n)
            b.elevator.names[n] = name(b,n)
        end
    end
    return b.elevator
end

function Lift.cabin(p)
    local b,u,v = Stock.at(p.x,p.z)
    local plan = b and b.plans[p.state.floor or 0]
    for _,car in ipairs(plan and (plan.lifts or {plan.lift}) or {}) do
        if math.abs(u-car.x)<car.w/2 and math.abs(v-car.z)<car.d/2+0.1 then return b.elevator or menu(b) end
    end
end

return Lift
