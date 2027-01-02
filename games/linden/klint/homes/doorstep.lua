local Stock = require("games.linden.klint.homes.stock")

-- Street furniture leaves the way to every front door free. The box is aligned with the city grid.
return function(x,z,w,d)
    for _,b in ipairs(Stock.near(x,z)) do
        for _,door in ipairs(b.plans[0].doors) do
            if door.street or door.style=="street" or door.style=="flat" and b.layout=="gallery" then
                local out = door.z<0 and -1 or 1
                local px,pz = b:point(door.x,out*(b.d/2+1.5))
                if math.abs(x-px)<w/2+0.95 and math.abs(z-pz)<d/2+1.5 then return true end
            end
        end
    end
    return false
end
