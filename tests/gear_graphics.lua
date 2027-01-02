-- Usage: check3d taschen NAME DISTANCE TARGET "body field=value back=pack left=food weapon=1 ...;..." [yaws] [action]
-- Actions: stand, sit, film (one stride in six moments). "holstered=pistol" shows the weapon in the holster,
-- "cuffs=2 tie=1" a tied person.
local Look = require("games.linden.character.look")
local Studio = require("tests.studio")
local name, distance, target = arg[3], tonumber(arg[4]), tonumber(arg[5])
local slots = {back = true, hip = true, left = true, right = true}
local flags = {cuffs = true, tie = true, device = true, weapon = true, aim = true, wave = true}
local spec = {}

local function each(text, pattern)
    local result = {}
    for value in text:gmatch(pattern) do result[#result + 1] = tonumber(value) or value end
    return result
end

local yaws, action = each(arg[7] or "0.4 1.6 3.5", "[%d%.%-]+"), arg[8] or "stand"
local speed = tonumber(action:match("film([%d%.]+)")) or action == "film" and 1.55
for _, row in ipairs(each(arg[6], "[^;]+")) do
    for _, yaw in ipairs(yaws) do
        for moment = 1, speed and 6 or 1 do spec[#spec + 1] = {row, yaw, moment} end
    end
end
local columns = speed and 6 or math.min(#spec, tonumber(os.getenv("COLUMNS") or 6))
local rows = math.ceil(#spec / columns)
local width = math.floor(1900 / columns)
window.open(width * columns, math.floor(width * 1.35) * rows, "Taschen", true)
window.limit(0)

local function person(p, i)
    local row, yaw, moment = unpack(spec[i] or spec[1])
    local look = Look.neutral()
    look.body = tonumber(tostring(row):match("%d+"))
    p.yaw, p.id, p.state.gear, p.state.walk = yaw, 1, {}, 1
    for key, value in row:gmatch("(%a+)=([%w_%.]+)") do
        if slots[key] then p.state.gear[key] = value
        elseif key == "holstered" then p.state.holstered = value
        elseif flags[key] then p.state[key] = tonumber(value)
        else look[key] = tonumber(value) end
    end
    p.state.look, p.state.sitting = Look.encode(look), action == "sit"
    if speed then p.speed, p.lead = speed, 150 + math.floor((moment - 1) * (speed < 2 and 9.5 or 6.5)) end
    return distance, target, 11
end

Studio.sheet(Renderer.new(1024, require("engine.client.shader")), name, columns, rows, person)
print("PASS")
