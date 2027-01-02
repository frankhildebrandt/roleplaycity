local Corrections = require("engine.corrections")
-- Stretchers change rarely, so every change travels as one reliable line. Where a moving one is follows from its pusher or
-- its ambulance, see aid/litter/track.lua.
local Stretchers = {}
local codes = {car = "c", out = "o", push = "p", ["in"] = "i", free = "f"}
local stages = {}
for stage, code in pairs(codes) do stages[code] = stage end
local most = 16

local function row(id, litter)
    if not litter then return id .. " -" end
    local p = litter.stage == "in" and litter.from or litter
    return ("%d %d %s %d %.2f %.2f %.3f %d"):format(id, litter.car, codes[litter.stage], litter.patient and 1 or 0,
        p.x, p.z, p.yaw, litter.floor or 0)
end

local function read(text)
    local id, rest = text:match("^(%d%d?) (.+)$")
    id = tonumber(id)
    if not id or id < 1 or id > 30 then return end
    if rest == "-" then return {id = id} end
    local car, code, taken, x, z, yaw, floor = rest:match(
        "^(%d%d?%d?) (%a) ([01]) (%-?[%d%.]+) (%-?[%d%.]+) (%-?[%d%.]+) ([0-6])$")
    x, z, yaw = tonumber(x), tonumber(z), tonumber(yaw)
    if not stages[code] or not (x and z and yaw) then return end
    return {id = id, car = tonumber(car), stage = stages[code], taken = taken == "1", x = x, z = z, yaw = yaw,
            floor = tonumber(floor)}
end

-- A line the receivers would refuse stays out, since it would take all others along.
local function add(rows, id, litter)
    local text = row(id, litter)
    if read(text) then rows[#rows+1] = text else Corrections.tell(litter or rows, "stretcher " .. id, "place") end
end

local function packets(rows)
    if #rows == 0 then return end
    local result = {}
    for i = 1, #rows, most do result[#result+1] = "obj L " .. table.concat(rows, ";", i, math.min(#rows, i + most - 1)) end
    return result
end

-- The changes since the last call, and the whole list for those who have just come.
function Stretchers.diff(litters, joining)
    if not litters or not litters.news then return end
    local changes, all = {}, {}
    for id in pairs(litters.news) do
        add(changes, id, litters.list[id])
        litters.news[id] = nil
    end
    if joining then for id, litter in pairs(litters.list) do add(all, id, litter) end end
    return packets(changes), packets(all)
end

function Stretchers.receive(litters, data)
    local rows = {}
    for text in data:sub(7):gmatch("[^;]+") do
        local state = read(text)
        if not state then return false end
        rows[#rows+1] = state
    end
    for _, state in ipairs(rows) do
        if not state.stage then litters.list[state.id] = nil
        else
            local litter = litters.list[state.id]
            if not litter or litter.car ~= state.car then litter = litters:add(state.id, state.car) end
            if litter.stage ~= state.stage then litter.time = 0 end
            litter.stage, litter.taken = state.stage, state.taken
            if state.stage == "free" then
                litter.x, litter.z, litter.yaw, litter.floor = state.x, state.z, state.yaw, state.floor
            end
            litter.from = state.stage == "in" and {x = state.x, z = state.z, yaw = state.yaw} or nil
        end
    end
    return #rows > 0
end

return Stretchers
