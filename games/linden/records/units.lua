-- Everybody on duty is a unit with a call sign and a status. Both last as long as the shift.
local Shift = require("games.linden.jobs.shift")
local Wire = require("games.linden.records.wire")
local Units = {signs = {"Linde", "Lotse"}, states = {"Frei", "Unterwegs", "Am Ort", "Pause"}}
Units.__index = Units

function Units.new(sim, send)
    return setmetatable({sim = sim, send = send}, Units)
end

local function crew(self, department)
    local list = {}
    for _, player in pairs(self.sim.players) do
        if player.unit and player.unit.department == department then list[#list + 1] = player end
    end
    table.sort(list, function(a, b) return a.unit.number < b.unit.number end)
    return list
end

function Units:tell(department, message)
    for _, player in ipairs(crew(self, department)) do self.send(player.id, "file " .. message) end
end

local function describe(self, department)
    local rows = {"units"}
    for _, player in ipairs(crew(self, department)) do
        rows[#rows + 1] = Wire.row(player.unit.number, player.unit.state, player.unit.title, player.number or "-",
            player.characterName or player.name)
    end
    return table.concat(rows, "\n")
end

function Units:set(player, state)
    if not player.unit or player.unit.state == state then return end
    player.unit.state = state
    self:tell(player.unit.department, describe(self, player.unit.department))
end

local function free(self, department)
    local number = 1
    for _, player in ipairs(crew(self, department)) do
        if player.unit.number == number then number = number + 1 end
    end
    return number
end

-- Only a station has files, and only a rank with the duty apps works with them.
local function station(player)
    local base = player.number and Shift.base(player)
    return (base == 1 or base == 2) and Shift.may(player, "apps") and base or nil
end

-- Follow the shifts: they change at a locker, by a promotion and at a login.
function Units:update()
    local changed = {}
    for _, player in pairs(self.sim.players) do
        local department, unit = station(player), player.unit
        local title = department and player.rank.title
        if unit and unit.department ~= department then
            changed[unit.department], player.unit, unit = true, nil, nil
            self.send(player.id, "file off")
        end
        if department and not unit then
            player.unit = {department = department, number = free(self, department), state = 1, title = title}
            changed[department] = true
        elseif unit and unit.title ~= title then
            unit.title, changed[department] = title, true
        end
    end
    for department in pairs(changed) do self:tell(department, describe(self, department)) end
end

function Units:leave(player)
    local unit = player.unit
    player.unit = nil
    if unit then self:tell(unit.department, describe(self, unit.department)) end
end

return Units
