local Level = require("games.linden.klint.homes.level")
local Openings = require("games.linden.klint.homes.openings")
local Stock = require("games.linden.klint.homes.stock")

-- No part of a room may share the plane of the facade in front of it, or its colour flickers through from the street.
local function clear(b,level,face,parts)
    local across,along = face.upright and 1 or 3,face.upright and 3 or 1
    local out = face.out or (face.at<0 and -1 or 1)
    local from,to = face.from or -face.span/2,face.to or face.span/2
    for _,p in ipairs(parts) do
        local beside = p[along]+p[along+3]/2>from+0.001 and p[along]-p[along+3]/2<to-0.001
        local gap = math.abs(p[across]+out*p[across+3]/2-face.at)
        assert(not beside or gap>0.004,b.id.." shows a room through the "..face.name.." facade on storey "..level)
    end
end

local checked = 0
for _,b in ipairs(Stock.all()) do
    for level=0,b.top do
        local parts = Level.shape(b,level)
        for _,face in ipairs(Openings.faces(b,level)) do
            clear(b,level,face,parts)
            checked = checked+1
        end
    end
end
assert(checked>0)
print(("Klint housing · %d facades clear of the rooms behind them"):format(checked))
