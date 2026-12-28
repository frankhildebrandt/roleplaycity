local lasts = require("games.linden.character.animation.lasts")
local soles = {}

-- Leave a little more knee flexion as the arch steepens. Only the ankles receive the full rise.
for body, cuts in ipairs(lasts) do
    soles[body] = {}
    for cut, sizes in pairs(cuts) do
        local pitch, rise = sizes[5] * 0.001, sizes[6] * 0.001
        local edge = {}
        for i = 7, #sizes do edge[i-6] = sizes[i] * 0.001 end
        soles[body][cut] = {
            edge = edge,
            heel = sizes[1] * 0.001, tip = sizes[2] * 0.001, spring = sizes[3] * 0.001,
            thickness = sizes[4] * 0.001, pitch = pitch, rise = rise, gain = rise - 0.006 * pitch,
        }
    end
end

return function(body, cut)
    return soles[body][cut]
end
