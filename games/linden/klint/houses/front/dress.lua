local Fittings = require("games.linden.klint.houses.front.fittings")
local Plan = require("games.linden.klint.houses.front.plan")
local hung = {Fittings.bills,Fittings.stickers,Fittings.conduit,Fittings.vent,Fittings.bills,Fittings.meters}

-- Piers between two units, as far as no shop front runs across them.
local function piers(plan)
    local list = {}
    for s=-1,1,2 do
        for i=plan.loading and 1 or 0,plan.count-1 do
            local x,free = s*(plan.gap+i*plan.pitch),true
            for _,u in ipairs(plan.units) do
                if u.kind=="shop" and math.abs(x-u.x)<u.w/2 then free = false end
            end
            if free then list[#list+1] = x end
        end
    end
    return list
end

-- What utilities and bill posters have left on the front, and the cellar leaves in the pavement before it.
return function(k,b,plan)
    if k.detail>1 or plan.grand or b.shop then return end
    local z,list = b.d/2,piers(plan)
    for n,x in ipairs(list) do
        local key = b.seed+n*n*7
        if n==b.seed%#list+1 then Fittings.siamese(k,x,z-0.12,b.seed)
        elseif key%4~=0 then hung[math.floor(key/4)%#hung+1](k,x,z-0.12,b.seed+n) end
    end
    if not b.kerb then return end
    for _,u in ipairs(plan.units) do
        if (u.kind=="shop" or u.kind=="window") and u.seed%5<2 then
            return Fittings.hatch(k,u.x+(u.kind=="shop" and u.entry and -u.entry*u.w/4 or 0),z)
        end
    end
end
