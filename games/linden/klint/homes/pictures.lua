local Rooms = require("games.linden.klint.window_rooms")
local Pictures = {}

-- Painted panes show the kind of room that really lies behind them.
function Pictures.tint(b,level,space)
    return Rooms.before(space and space.kind,b.seed+level*7+math.floor(space and space.x1*31+space.z1*17 or 0))
end

local function opening(b,level,name,along)
    for _,o in ipairs(b.plans[level].openings) do
        if o.face==name and math.abs(o.at-along)<o.width/2 then return o end
    end
end

-- The street wall counts its storeys from one and its bays. Floor zero stands at the pavement. Gives the colour for the pane at this place of a wall.
function Pictures.wall(b)
    local levels = {[0]=0}
    for n=0,b.top do
        local window = b.window and b.window(n)
        if window then levels[window.floor] = n end
    end
    return function(offset,side,floor,x)
        local level = levels[floor]
        local name = side and (offset<0 and "left" or "right") or offset<0 and "rear" or "front"
        local o = level and opening(b,level,name,side and -x or x)
        return Pictures.tint(b,level or 0,o and o.space)
    end
end

return Pictures
