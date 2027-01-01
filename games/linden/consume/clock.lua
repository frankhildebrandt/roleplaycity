local ease = require("games.linden.ease")
local max, min = math.max, math.min

-- Where a meal stands after "age" seconds: how close the hand is to the mouth from 0 to 1, the share of everything that
-- was left before this movement, how far the thing has been emptied, the seconds since the movement began, and whether
-- its piece has already gone into the mouth.
return function(meal, age)
    local kind = meal.kind
    local time = max(0, min(meal.seconds - 0.001, age) - kind.rest / 2)
    local turn = min(meal.times - 1, math.floor(time / kind.cycle))
    local u = time - turn * kind.cycle
    local stay = kind.rise + kind.stay
    local near = u < stay and ease(u / kind.rise) or ease(1 - (u - stay) / kind.sink)
    return near, 1 - turn / meal.times, (turn + max(0, min(1, (u - kind.rise) / kind.stay))) / meal.times,
           u, u > kind.rise + kind.stay / 2
end
