local Stock = require("games.linden.klint.homes.stock")
local Stoop = {tread=0.3,width=1.7}

-- Raised ground floors have steps outside, one flight for each front or rear door. V is measured away from the house.
local function flights(b)
    if b.steps then return b.steps end
    b.steps = {}
    local high = b.heights[0]
    if high>0.2 then
        local count = math.floor(high/0.17+0.5)
        for _,d in ipairs(b.plans[0].doors) do
            if d.street then
                b.steps[#b.steps+1] = {x=d.x,side=d.z<0 and -1 or 1,z=b.d/2+(b.layout=="block" and 0.12 or 0),count=count,run=count*Stoop.tread,rise=high/count,high=high}
            end
        end
    end
    return b.steps
end

Stoop.flights = flights

local function find(x,z)
    for _,b in ipairs(Stock.near(x,z)) do
        local u,v = b:locate(x,z)
        for _,f in ipairs(flights(b)) do
            local out = v*f.side
            if math.abs(u-f.x)<=Stoop.width/2 and out>=f.z-0.4 and out<f.z+f.run then return b,f,out end
        end
    end
end

function Stoop.ground(x,z)
    local b,f,v = find(x,z)
    if not b then return end
    local steps = math.ceil((v-f.z)/Stoop.tread)
    return b.y+f.high-math.max(0,steps)*f.rise
end

-- Cheeks on both sides keep people on the steps.
function Stoop.solids(cell,b)
    for _,f in ipairs(flights(b)) do
        for side=-1,1,2 do
            local x,z = b:point(f.x+side*(Stoop.width/2+0.1),f.side*(f.z+f.run/2))
            if math.abs(x-cell.x)<27 and math.abs(z-cell.z)<27 then
                cell.solids[#cell.solids+1] = {x=x,y=b.y,z=z,w=0.2,h=f.high+0.9,d=f.run,cos=b.cos,sin=b.sin,volume=true}
            end
        end
    end
end

return Stoop
