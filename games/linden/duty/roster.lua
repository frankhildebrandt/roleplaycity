local Ranks = require("games.linden.duty.ranks")
local Roster = {}
Roster.__index = Roster
local base = {polizei = 0, klinik = 5, werkstatt = 10}

-- A character reset changes the suffix. Old assignments cannot follow the previous identity.
local function key(player)
    return player.name .. (player.resetUsed and ":1" or ":0")
end

-- Accept only plain data from the operator, never executable configuration.
local function parse(text)
    local list = {}
    for line in text:gmatch("[^\n]+") do
        line = line:gsub("#.*", "")
        if line:find("%S") then
            local account, group, grade = line:match("^%s*([%w_%-]+:[01])%s+(%a+)%s+([1-5])%s*$")
            if not account or #account > 18 or not base[group] or list[account] then return end
            list[account] = base[group] + tonumber(grade)
        end
    end
    return list
end

function Roster.new(path)
    local self = setmetatable({path = path, list = {}}, Roster)
    self:reload()
    return self
end

-- Read one bounded file for all players. Missing or ambiguous assignments never grant a uniform.
function Roster:reload()
    if not self.path then return end
    local file = io.open(self.path, "rb")
    local text = ""
    if file then
        local data, err = file:read(256 * 1024 + 1)
        file:close()
        if err or (data and #data > 256 * 1024) then text = "!" else text = data or "" end
    end
    if text == self.text then return end
    local list = parse(text)
    if not list then io.stderr:write("Invalid duty roster. Duty assignments suspended.\n") end
    self.text, self.list = text, list or {}
    return true
end

function Roster:rank(player)
    return self.list[key(player)]
end

-- Only retain a uniform while its owner is still assigned to the same department.
function Roster:check(player)
    local duty = player.state.duty
    if not duty then return end
    local rank = self:rank(player)
    if Ranks.department(rank) ~= Ranks.department(duty) then rank = nil end
    player.state.duty = rank
    if not rank then player.state.vest = nil end
end

return Roster
