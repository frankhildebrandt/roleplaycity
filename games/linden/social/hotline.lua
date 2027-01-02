-- The hotlines of the jobs. Whoever is on duty with a rank that may do so signs on, sees the messages of the callers and
-- takes their calls. Messages live as long as the shift needs them and are never stored.
local Lines = require("games.linden.jobs.lines")
local Shift = require("games.linden.jobs.shift")
local Text = require("games.linden.social.text")
local Wire = require("games.linden.records.wire")
local Hotline = {most = 64, ticks = 30 * 60 * 60, pause = 30 * 60}
Hotline.__index = Hotline

function Hotline.new(sim, send)
    return setmetatable({sim = sim, send = send, cases = {}, serial = 0}, Hotline)
end

-- `player.hotline` is the one somebody signed on to. It only counts while the shift still fits.
local function valid(player)
    return Shift.may(player, "hotline") and Shift.desk(player) == player.hotline
end

-- The hotline somebody works on right now.
function Hotline.desk(player)
    if not player.hotline or player.economy and player.economy.rest > 0 then return end
    return valid(player) and player.hotline or nil
end

local function crew(self, number)
    local list = {}
    for _, player in pairs(self.sim.players) do if Hotline.desk(player) == number then list[#list + 1] = player end end
    return list
end

local function line(self, number)
    return Lines.find(self.sim.world.jobs, number)
end

local function broadcast(self, case, message)
    for _, player in ipairs(crew(self, case.desk)) do self.send(player.id, message) end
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

-- Only who signed on receives the open messages.
local function brief(self, player)
    self.send(player.id, "case list")
    for _, case in ipairs(self.cases) do
        if case.desk == Hotline.desk(player) then self.send(player.id, describe(self, case)) end
    end
end

-- Which hotlines there are and how many people answer them. The list of past calls takes its names from here.
function Hotline:tell(player)
    local rows = {}
    for i, entry in ipairs(Lines.list(self.sim.world.jobs)) do
        rows[i] = Wire.row(entry.number, #crew(self, entry.number), entry.name)
    end
    self.send(player.id, "case lines\n" .. table.concat(Wire.fit(rows), "\n"))
end

-- Everybody may ask for the hotlines. The open messages only go to those who signed on.
function Hotline:open(player)
    prune(self)
    self:tell(player)
    brief(self, player)
end

local function switch(self, player, on)
    player.hotline = on and Shift.desk(player) or nil
    self.send(player.id, "case desk " .. (on and 1 or 0))
    brief(self, player)
end

-- Sign on or off. Returns a reason if that is not possible.
function Hotline:sign(player, on)
    if on and not Shift.may(player, "hotline") then return "duty" end
    switch(self, player, on)
end

-- Signing on lasts at most as long as the shift.
function Hotline:update()
    for _, player in pairs(self.sim.players) do
        if player.hotline and not valid(player) then switch(self, player, false) end
    end
end

-- The caller's position goes along once. Returns a reason if the message is refused.
function Hotline:call(player, number, text)
    if not Text.valid(text) or not line(self, number) then return "invalid" end
    if self.sim.tick < (player.nextCase or 0) then return "wait" end
    player.nextCase = self.sim.tick + Hotline.pause
    self.serial = self.serial + 1
    local case = {id = self.serial, desk = number, player = player, number = player.number,
                  name = player.characterName or player.name, text = Text.trim(text), tick = self.sim.tick,
                  x = math.floor(player.x + 0.5), z = math.floor(player.z + 0.5)}
    table.insert(self.cases, case)
    prune(self)
    broadcast(self, case, describe(self, case))
    self.send(player.id, ("case sent %d %s"):format(#crew(self, number), line(self, number).name))
end

-- A message without a caller, for example of an alarm system. Nobody gets a call back from it.
function Hotline:report(number, name, text, spot)
    self.serial = self.serial + 1
    local case = {id = self.serial, desk = number, number = "0", name = name, text = text, tick = self.sim.tick,
                  x = math.floor(spot.x + 0.5), z = math.floor(spot.z + 0.5)}
    table.insert(self.cases, case)
    prune(self)
    broadcast(self, case, describe(self, case))
end

-- Who answers next: somebody without a call, whose last one is the longest ago. Returns the person and the hotline,
-- or a reason if there is nobody.
function Hotline:operator(player, number)
    local entry, best = line(self, number), nil
    if not entry then return nil, "invalid" end
    local people = crew(self, number)
    for _, other in ipairs(people) do
        if other ~= player and not other.call and (not best or (other.answered or 0) < (best.answered or 0)) then best = other end
    end
    if not best then return nil, #people > 0 and "engaged" or "nobody" end
    best.answered = self.sim.tick
    return best, entry
end

-- Returns true once the message belongs to this player. The colleagues see the name, the caller only the hotline.
function Hotline:take(player, id)
    local case = find(self, id)
    if not case or case.helper or case.desk ~= Hotline.desk(player) then return end
    case.helper = player.characterName or player.name
    broadcast(self, case, describe(self, case))
    if case.player and self.sim.players[case.player.id] == case.player then
        self.send(case.player.id, "case help " .. line(self, case.desk).name)
    end
    return true
end

function Hotline:finish(player, id)
    local case, index = find(self, id)
    if not case or case.desk ~= Hotline.desk(player) then return end
    table.remove(self.cases, index)
    broadcast(self, case, "case close " .. id)
end

return Hotline
