local Kerbside = require("games.linden.klint.furniture.kerbside")
local Walk = require("games.linden.klint.sidewalk")
local kerb = require("games.linden.klint.lanes.profile").furniture
local corner = 13.3

-- Distances from the crossing fall between the street trees of each district.
local rows = {
    tenement = {{24.4,42},{"sacks","phone","news","locks","mailbox"}},
    estate   = {{24.5,37},{"locks","sacks","news","sacks","mailbox"}},
    mill     = {{30,41},{"sacks","phone","locks"}},
    loft     = {{29,45},{"locks","news","sacks","mailbox"}},
    quay     = {{27,34},{"news","sacks","locks","phone"}},
    finance  = {{23,35},{"news","planter","mailbox","sacks"}},
    luxury   = {{22.5,35.5},{"planter","news","locks","mailbox"}},
}

-- Hydrants keep to the corners. The pieces along the side walls face the people on the pavement.
return function(cell)
    local row = rows[cell.style]
    if not row or not cell.northSouth then return end
    local x,yaw = cell.x+cell.sx*(24-kerb),-cell.sx*math.pi/2
    local seed = cell.variant
    local function place(kind,u)
        local z = cell.z+cell.sz*(24-u)
        if Walk.lift(x,z-1.4)==0.15 and Walk.lift(x,z+1.4)==0.15 then
            Kerbside.place(cell,kind,x,z,yaw,seed+math.floor(u))
        end
    end
    if seed%3~=0 then place("hydrant",corner) end
    local spots,kinds = unpack(row)
    for i,u in ipairs(spots) do
        place(kinds[(math.floor(seed/7)+2*i)%#kinds+1],u)
    end
end
