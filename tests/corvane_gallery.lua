-- Usage: check3d corvane SERIES SLOT FIRST LAST [BODY] [YAWS] [OVER] [DISTANCE,TARGET]
-- Contact sheet of consecutive cuts in the front and back view, saved as build/corvane-SERIES-SLOT-FIRST-BODY.png.
-- YAWS is a comma separated list in radians. OVER adds clothing, such as "bottom=31,coat=57,sit=1".
local Corvane = require("games.linden.character.corvane")
local Look = require("games.linden.character.look")
local Studio = require("tests.studio")

local series, slot, first, last = arg[3], arg[4], tonumber(arg[5]), tonumber(arg[6])
local body, yaws, over = tonumber(arg[7] or 2), {}, {}
for yaw in (arg[8] or "0.35,3.5"):gmatch("[^,]+") do yaws[#yaws + 1] = tonumber(yaw) end
for key, value in (arg[9] or ""):gmatch("(%w+)=(%d+)") do over[key] = tonumber(value) end

local framing = {bra = {2.5, body == 1 and 1.28 or 1.18}, briefs = {2.3, 0.86}, top = {2.9, 1.08}, coat = {4.4, 0.92},
                 bottom = {3.6, 0.62}, dress = {4.4, 0.92}}
local distance, target = unpack(Corvane.body(first) and slot == "bra" and {3.0, 1.06} or framing[slot])
local near, height = (arg[10] or ""):match("^([%d.]+),([%d.]+)$")
if near then distance, target = tonumber(near), tonumber(height) end
local sheet = {}
for cut = first, last do
    assert(Corvane.cuts[slot][cut].series == series, cut)
    for _, yaw in ipairs(yaws) do sheet[#sheet + 1] = {cut = cut, yaw = yaw} end
end
local columns = math.min(#sheet, 8)
local rows = math.ceil(#sheet / columns)

window.open(1920, math.min(1500, rows * 480), "Corvane", true)
window.limit(0)
local renderer = Renderer.new(1024, require("engine.client.shader"))
Studio.sheet(renderer, ("corvane-%s-%s-%d-%d"):format(series, slot, first, body), columns, rows, function(p, i)
    local view = sheet[i] or sheet[1]
    local row, look = Corvane.cuts[slot][view.cut], Look.neutral()
    look.body, look.outfit, look.trousers, look.lower, look.shoes, look.socks = body, 8, 8, 5, 4, 4
    look.bra, look.braColor, look.briefs, look.briefsColor = 2, 9, 5, 9
    look[slot], look[slot .. "Color"], look[slot .. "Print"] = view.cut, row.color, row.print
    for key, value in pairs(over) do
        if key ~= "sit" then look[key] = value end
    end
    p.id, p.yaw = 1, view.yaw
    p.state.look, p.state.sitting = Look.encode(look), over.sit == 1
    return distance, target, 11
end)
print("PASS corvane | " .. #sheet .. " views")
