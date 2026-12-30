local Look = require("games.linden.character.look")
local Stature = require("games.linden.character.stature")
local Weight = {}

-- Kilograms of a body with every slider in the middle, and what each slider takes away or adds at its end. All numbers
-- are the measured volume of the skinned figure, which weighs about as much as water. Men come first.
local bodies = {
    {base = 70, build = {4.7, 4.9}, fitness = {-4.9, -2.1}, fullness = {8.8, 45.5}, belly = {1.9, 6.7},
     hipWidth = {1.9, 4.1}, glutes = {1.6, 3.9}, thighSize = {2.5, 6.6}, armSize = {1.3, 3.2}, calfSize = {1.6, 4.6}},
    {base = 57.5, build = {6.5, 6.4}, fitness = {-3.3, -0.7}, fullness = {7.9, 41.3}, belly = {1.8, 6.5},
     hipWidth = {1.8, 3.9}, glutes = {1.4, 3.5}, thighSize = {2.2, 5.9}, armSize = {0.9, 2.3}, calfSize = {1.3, 3.6}},
}
local bend = 10
local sliders = {"build", "fitness", "fullness", "belly", "hipWidth", "glutes", "thighSize", "armSize", "calfSize"}

-- The weight of a look in kilograms. A taller figure grows in all three directions.
function Weight.of(look)
    local body = bodies[look.body]
    local kg = body.base
    for _, key in ipairs(sliders) do
        local middle = (Look.limits[key] + 1) / 2
        local t = ((look[key] or middle) - middle) / (middle - 1)
        kg = kg + (t < 0 and t * body[key][1] or t * body[key][2])
        if key == "fullness" and t > 0 then kg = kg + bend * t * t end
    end
    return kg * Stature.scale(look.body, look.height)^3
end

return Weight
