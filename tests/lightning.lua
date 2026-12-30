-- Everybody sees the same strike, no setting flashes more than three times in a second, and thunder keeps its distance.
local Lightning = require("games.linden.environment.lightning")
local storm = {weather = {1, 1, 0.3, 1, 1}}
local function light(seconds, x, z, calm, strength)
    return select(3, Lightning.at({seconds = seconds, weather = {1, 1, 0.3, 1, strength or 1}}, x, z, calm))
end

for index = 0, 400 do
    local mine, yours = Lightning.strike(storm, index, 10, 20), Lightning.strike(storm, index, 60, -30)
    assert(mine.time == yours.time and mine.power == yours.power)
    assert(math.abs(mine.distance - yours.distance) < 80 or mine.x ~= yours.x or mine.z ~= yours.z)
    assert(mine.distance <= Lightning.spread, "The storm is on the other side of the sea")
end

-- Count how often the light rises within one second.
for _, calm in ipairs({false, true}) do
    local rises, last, most = {}, 0, 0
    for step = 0, 600 * 120 do
        local seconds = step / 120
        local now = light(seconds, 10, 20, calm)
        if now > last + 0.02 and (#rises == 0 or seconds - rises[#rises] > 0.05) then rises[#rises + 1] = seconds end
        most, last = math.max(most, now), now
    end
    for i = 4, #rises do assert(rises[i] - rises[i - 3] > 1, "More than three flashes in a second") end
    assert(calm and most < 0.13 or not calm and most > 0.4, "Brightest flash " .. most)
end
assert(light(12, 10, 20, false, 0) == 0)

local count = 0
Lightning.thunder(storm, 100, 700, 10, 20, function(strike)
    count = count + 1
    assert(strike.time + strike.distance / Lightning.sound > 100)
end)
assert(count >= 98 and count <= 102, count .. " claps in ten minutes")
print("Lightning and thunder passed")
