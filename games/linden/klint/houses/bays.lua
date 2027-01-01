local Masonry = require("games.linden.klint.houses.masonry")
local floor,max = math.floor,math.max

-- Towers differ in the pitch of their bays and in the share of glass, from slots between piers to bands around the house.
local punched = {{2.85,0.54,0.58},{2.4,0.46,0.74},{3.4,0.68,0.54}}
local glazed = {{2.85,0.91,0.81},{3.3,0.97,0.60},{2.1,0.88,0.86}}

-- One rhythm of windows for the street wall and the flats behind it. A house may ask for wider bays of its own.
-- Distant facades use fewer, wider bays.
return function(b,width,rise,distant)
    local factory = b.style == "loft" or b.style == "mill"
    local tower = b.style == "finance"
    local modern = tower and b.h < 150 and b.seed%7%2 == 0
    local type = tower and b.h<150 and (modern and glazed or punched)[floor(b.seed/7)%3+1]
    local ribbon = Masonry.scheme(b).ribbon
    local floors = max(1, floor(rise/(factory and 4 or 3.2)+0.5))
    local step = rise/floors
    local pitch = b.rhythm or type and type[1] or factory and 4 or ribbon and 3.75 or 2.85
    if distant and not b.rhythm then pitch = tower and 4.2 or 5.2 end
    local count = max(2, floor(width/pitch))
    local gap = width/count
    return {
        floors = floors, step = step, count = count, gap = gap,
        width = gap*(type and type[2] or factory and 0.79 or ribbon and 0.82 or 0.54),
        height = step*(type and type[3] or 0.58),
    }
end
