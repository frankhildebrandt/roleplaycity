local Plan = require("games.linden.klint.plan")
local Parcels = require("games.linden.klint.oldtown.parcels")

local function workingHarbour(x,z)
    for _, lane in ipairs(Plan.lanes) do
        if lane.style == "quay" or lane.style == "loft" then
            for _, p in ipairs(lane.points) do
                if (p.x-x)^2+(p.z-z)^2 < 72^2 then return true end
            end
        end
    end
end

-- The old wharves follow the edge of the basin. Their freight doors face inland.
local function berth(index,houses,x,z,c,s,seed,address)
    if Plan.district(x,z)=="The Breakers" then return end
    if not workingHarbour(x,z) then return end
    local w,d = 10+seed%5, 10+math.floor(seed/5)%8
    for _, gap in ipairs({1.07,1.96,2.7}) do
        local off = d/2+gap
        local b = Parcels.box(x+s*off,z+c*off,w,d,c,s)
        if Parcels.clear(index,b) and b.wharf then
            b.seed, b.style, b.kind = seed,"quay","block"
            b.floors, b.berth = 2+seed%2,true
            b.address = address
            b.h = 3.95+(b.floors-1)*3.1
            Parcels.reserve(index,b)
            houses[#houses+1] = b
            return
        end
    end
end

return function(index,houses)
    for island, coast in ipairs(Plan.coasts) do
        local a = coast[#coast]
        for i,b in ipairs(coast) do
            local dx,dz = b.x-a.x,b.z-a.z
            local length = math.sqrt(dx*dx+dz*dz)
            local n = math.floor(length/17+0.5)
            for j = 1,n do
                local t = (j-0.5)/n
                local seed = (i*227+j*3331)%65521
                if seed%9 > 1 then
                    berth(index,houses,a.x+dx*t,a.z+dz*t,dx/length,-dz/length,seed,("Pier %d-%d-%d"):format(island,i,j))
                end
            end
            a = b
        end
    end
end
