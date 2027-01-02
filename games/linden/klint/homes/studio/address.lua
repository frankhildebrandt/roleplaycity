local Stock = require("games.linden.klint.homes.stock")
local approach = 5
-- The name of a studio house for somebody inside it or in front of its entrance. Upstairs the stop of the lift follows.
return function(player,floor)
    for _,b in ipairs(Stock.near(player.x,player.z)) do
        if b.title then
            local u,v = b:locate(player.x,player.z)
            if math.abs(u)<=b.w/2 and math.abs(v)<=b.d/2 then return floor>0 and b.title.." · "..b.stops[floor] or b.title end
            for _,d in ipairs(b.plans[0].doors) do
                if d.style=="lobby" and floor==0 and (u-d.x)^2+(v-d.z)^2<approach^2 then return b.title end
            end
        end
    end
end
