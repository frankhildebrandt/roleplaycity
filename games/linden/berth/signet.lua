-- The mark of Berth: a car in its bay, seen from above.
local Paint = require("games.linden.scenery.traces.paint")

return function(k, x, y, z, size, color)
    local w, bar = size*0.84, size*0.13
    for side = -1, 1, 2 do Paint.face(k, x + side*(w - bar)/2, y, z, bar, size, color) end
    Paint.face(k, x, y + (size - bar)/2, z, w, bar, color)
    Paint.face(k, x, y - size*0.12, z, size*0.38, size*0.62, color)
end
