local Masonry = require("games.linden.klint.houses.masonry")
local floor,max = math.floor,math.max

-- One rhythm of windows for the street wall and the flats behind it. A house may ask for wider bays of its own.
-- Distant facades use fewer, wider bays.
return function(b,width,rise,distant)
    local factory = b.style == "loft" or b.style == "mill"
    local tower = b.style == "finance"
    local modern = tower and b.h < 150 and b.seed%7%2 == 0
    local ribbon = Masonry.scheme(b).ribbon
    local floors = max(1, floor(rise/(factory and 4 or 3.2)+0.5))
    local step = rise/floors
    local pitch = b.rhythm or factory and 4 or ribbon and 3.75 or 2.85
    if distant and not b.rhythm then pitch = tower and 4.2 or 5.2 end
    local count = max(2, floor(width/pitch))
    local gap = width/count
    return {
        floors = floors, step = step, count = count, gap = gap,
        width = gap*(modern and 0.91 or factory and 0.79 or ribbon and 0.82 or 0.54),
        height = step*(modern and 0.81 or 0.58),
    }
end
