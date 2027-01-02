local Stairs = require("games.linden.klint.civic.stairs")
local Sites = require("games.linden.klint.civic.sites")
local Ceiling = require("games.linden.klint.fitout.ceiling")
local joints,recess = 1.5,0.01

-- Call back for every field of floor, either whole or around the stairs. No field shows its edge in a face of the walls.
local function fields(b,open,visit)
    local s = b.site
    if open then return Stairs.bays(s,visit,recess) end
    visit(-s.w/2+recess,s.w/2-recess,-s.d/2+recess,s.d/2-recess)
end

local function paving(b)
    local c = b.finish
    fields(b,b.floor>0,function(x1,x2,z1,z2)
        local x,z,w,d = (x1+x2)/2,(z1+z2)/2,x2-x1,z2-z1
        b:box(x,0.001,z,w,0.002,d,c.floor)
        for i=math.ceil(x1/joints),math.floor(x2/joints) do b:box(i*joints,0.002,z,0.012,0.002,d,c.joint) end
        for i=math.ceil(z1/joints),math.floor(z2/joints) do b:box(x,0.002,i*joints,w,0.002,0.012,c.joint) end
    end)
end

-- Registers and sprinklers sit in the lay-in ceiling beside the lamps. The sprinklers hang just below the bars.
local function fixtures(b,y)
    for _,x in ipairs({-13,-3.2,6.2,14.6}) do
        for _,z in ipairs({-13.4,-6.7,5.5,12.2}) do
            if math.abs(x)<b.site.w/2-1 then
                b:part(Ceiling.diffuser,x,y,z,0)
                b:part(Ceiling.sprinkler,x+1.83,y-0.005,z,0)
            end
        end
    end
end

return function(b)
    local y = Sites.ceiling-0.02
    paving(b)
    fields(b,b.floor<b.site.top,function(x1,x2,z1,z2)
        if z2-z1>0.5 then Ceiling.grid(b,x1,z1,x2,z2,y,b.finish.ceiling) end
    end)
    fixtures(b,y)
end
