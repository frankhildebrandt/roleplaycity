-- Usage: check3d konsum NAME DISTANCE TARGET "body article field=value ...;..." [yaws] [moments] [action]
-- Moments are seconds since the beginning. Actions: stand, sit, walk. "left=1" takes the other hand.
local Look = require("games.linden.character.look")
local Studio = require("tests.studio")
local name, distance, target = arg[3], tonumber(arg[4]), tonumber(arg[5])
local action, spec = arg[9] or "stand", {}

local function each(text, pattern)
    local result = {}
    for value in text:gmatch(pattern) do result[#result + 1] = tonumber(value) or value end
    return result
end

for _, row in ipairs(each(arg[6], "[^;]+")) do
    for _, yaw in ipairs(each(arg[7] or "0.4 1.6", "[%d%.%-]+")) do
        for _, moment in ipairs(each(arg[8] or "1.2", "[%d%.]+")) do spec[#spec + 1] = {row, yaw, moment} end
    end
end
local columns = math.min(#spec, tonumber(os.getenv("COLUMNS") or 6))
local rows = math.ceil(#spec / columns)
local width = math.floor(1900 / columns)
window.open(width * columns, math.floor(width * tonumber(os.getenv("SHAPE") or 1.2)) * rows, "Konsum", true)
window.limit(0)

-- Each figure runs for three seconds up to its moment.
local function person(p, i)
    local row, yaw, moment = unpack(spec[i] or spec[1])
    local body, id = row:match("(%d) (%a+)")
    local look = Look.neutral()
    look.body = tonumber(body)
    for key, value in row:gmatch("(%a+)=([%w%.]+)") do
        if key == "left" then p.state.consumeLeft = true else look[key] = tonumber(value) end
    end
    p.yaw, p.id, p.state.walk, p.state.gear = yaw, 1, 1, {}
    p.state.look, p.state.sitting = Look.encode(look), action == "sit"
    p.speed, p.lead = action == "walk" and 1.55 or 0, 180
    function p:live(remaining)
        local age = moment - remaining
        self.state.consume, self.state.consumeAge = age >= 0 and id or nil, math.max(0, math.floor(age))
    end
    return distance, target, 11
end

Studio.sheet(Renderer.new(1024, require("engine.client.shader")), name, columns, rows, person)
print("PASS konsum")
