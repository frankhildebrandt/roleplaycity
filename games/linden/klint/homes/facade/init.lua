local Lodge = require("games.linden.klint.homes.facade.lodge")
local Portal = require("games.linden.klint.homes.facade.portal")
local above = require("games.linden.klint.homes.facade.above")
local Block = require("games.linden.klint.homes.facade.block")
local house = require("games.linden.klint.homes.facade.house")
local Facade = {}
local Layover = require("games.linden.klint.homes.facade.layover")
local horizon = {x=0,z=0}

function Facade.draw(g,cell,detail)
    for _,b in ipairs(cell.homes or {}) do
        local draw = b.house and b.house.draw or b.above and above or b.site.facade=="layover" and Layover.draw or b.layout=="block" and Block.draw or house
        if not b.host then draw(g,detail==3 and horizon or cell,b,detail) end
    end
end

function Facade.lights(renderer,cell,power)
    for _,b in ipairs(cell.homes or {}) do Portal.lights(renderer,b,power) end
end

-- The number lies close on the plate of its portal. The glass lobby of the hotel has none, so there it stands on the
-- wall beside the panes.
local function place(b,d)
    if b.house then return d.x+b.house.number[1],d.z+b.house.number[2] end
    if b.site.facade=="layover" then return d.x+d.wide/2+0.25,d.z+0.015 end
    return d.x+d.width/2+0.15,d.z+(b.layout=="villa" and 0.175 or 0.21)
end

-- The number of the street address, small beside the front door.
function Facade.label(fonts,cell)
    for _,b in ipairs(cell.homes or {}) do
        if b.house then b.house.label(fonts,b) elseif b.site.facade=="layover" then Layover.label(fonts,b) else Block.label(fonts,b) end
        if b.name then Lodge.label(fonts,b,b.heights[b.top]+b.pitch) end
        for i,d in ipairs(b.plans[0].doors) do
            if d.street and d.z>0 then
                local x,z = b:point(place(b,d))
                local number = b.address:match("^%d+")..(b.type=="semi" and string.char(96+(d.unit and d.unit.label:byte()-64 or i)) or "")
                fonts.bold:sign(number,x,b.y+b.heights[0]+1.72,z,0.15,b.yaw,0xe9dcc0,0.02)
            end
        end
    end
end

return Facade
