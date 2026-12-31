-- Emergency calls to everybody on duty at the police or the clinic. They live as long as the shift needs them and are
-- never stored.
local Ranks = require("games.linden.duty.ranks")
local Text = require("games.linden.social.text")
local Hotline = {most = 32, ticks = 30 * 60 * 60, pause = 30 * 60}
Hotline.__index = Hotline

function Hotline.new(sim, send)
    return setmetatable({sim = sim, send = send, cases = {}, serial = 0}, Hotline)
end

local function department(player)
    if player.economy and player.economy.rest > 0 then return end
    return Ranks.department(player.state.duty)
end

function Hotline:crew(number)
    local crew = {}
    for _, player in pairs(self.sim.players) do
        if department(player) == number then crew[#crew + 1] = player end
    end
    return crew
end

local function broadcast(self, case, message)
    for _, player in ipairs(self:crew(case.department)) do self.send(player.id, message) end
end

local function describe(self, case)
    return ("case open %d %s %d %d %d %s\n%s\n%s"):format(case.id, case.number, case.x, case.z,
        math.floor((self.sim.tick - case.tick) / 60), case.name, case.text, case.helper or "")
end

local function find(self, id)
    for i, case in ipairs(self.cases) do
        if case.id == id then return case, i end
    end
end

local function prune(self)
    while self.cases[1] and (#self.cases > Hotline.most or self.sim.tick - self.cases[1].tick > Hotline.ticks) do
        local case = table.remove(self.cases, 1)
        broadcast(self, case, "case close " .. case.id)
    end
end

-- Everybody may ask how many are on duty. Only the crew receives the open cases.
function Hotline:open(player)
    prune(self)
    self.send(player.id, ("case crew %d %d"):format(#self:crew(1), #self:crew(2)))
    self.send(player.id, "case list")
    for _, case in ipairs(self.cases) do
        if case.department == department(player) then self.send(player.id, describe(self, case)) end
    end
end

-- The caller's position goes along once. Returns a reason if the call is refused.
function Hotline:call(player, number, text)
    if not Text.valid(text) then return "invalid" end
    if self.sim.tick < (player.nextCase or 0) then return "wait" end
    player.nextCase = self.sim.tick + Hotline.pause
    self.serial = self.serial + 1
    local case = {id = self.serial, department = number, player = player, number = player.number,
                  name = player.characterName or player.name, text = Text.trim(text), tick = self.sim.tick,
                  x = math.floor(player.x + 0.5), z = math.floor(player.z + 0.5)}
    table.insert(self.cases, case)
    prune(self)
    broadcast(self, case, describe(self, case))
    self.send(player.id, ("case sent %d %d"):format(number, #self:crew(number)))
end

-- Returns true once the call belongs to this player.
function Hotline:take(player, id)
    local case = find(self, id)
    if not case or case.helper or case.department ~= department(player) then return end
    case.helper = player.characterName or player.name
    broadcast(self, case, describe(self, case))
    if self.sim.players[case.player.id] == case.player then
        self.send(case.player.id, ("case help %d %s"):format(case.department, case.helper))
    end
    return true
end

function Hotline:finish(player, id)
    local case, index = find(self, id)
    if not case or case.department ~= department(player) then return end
    table.remove(self.cases, index)
    broadcast(self, case, "case close " .. id)
end

return Hotline
