-- How a figure can die: because its own player decides it while it lies unconscious, or because the project leadership has
-- set the permadeath flag and nobody of the clinic on duty came in time. Everything else only ends in unconsciousness.
local Desk = require("games.linden.records.desk")
local Journal = require("games.linden.tattoos.journal")
local Lineage = require("games.linden.character.lineage")
local Office = require("games.linden.fate.office")
local Ownership = require("games.linden.ownership.service")
local Payroll = require("games.linden.jobs.payroll")
local Recovery = require("games.linden.economy.recovery")
local Register = require("games.linden.fate.register")
local Succession = require("games.linden.character.succession")
local Wages = require("games.linden.business.wages")
-- The answer to the second question counts after one second, so that no double click decides it, and for one minute.
local Fate = {pause = 60, patience = 60 * 60}
Fate.__index = Fate

-- Treatments that wake somebody up.
local rescues = {defi = true, treat = true}

-- The files and the jobs recognise the dead by their entry in the directory.
local function bury(self, entry)
    local phone = self.exchange.directory.figures[entry.figure]
    if phone then phone.dead = entry end
end

function Fate.new(exchange, database)
    local self = setmetatable({exchange = exchange, sim = exchange.sim, send = exchange.send, database = database,
                               register = Register.open(database)}, Fate)
    for _, entry in pairs(self.register.last) do if entry.deed == "died" then bury(self, entry) end end
    return self
end

-- The number of the flag that somebody stands under. Another flag gets another number.
local function flag(self, player)
    local entry = self.register:flag(Lineage.figure(player))
    return entry and entry.id
end

-- Whoever collapses by an injury under the flag has to be rescued in time. Without the clinic nobody could do that.
-- Returns the flag that decides it.
function Fate:condemns(player, cause)
    return cause == "wound" and flag(self, player) or nil
end

-- The player learns about the flag, and nothing about who set it or why.
function Fate:tell(player)
    self.send(player.id, "fate flag " .. (flag(self, player) and 1 or 0))
end

-- Nobody doomed dies any more once the flag is gone or help has come. A crash must not bring the old countdown back.
function Fate:spare(player)
    if not player.faint or not player.faint.doomed then return end
    player.faint.doomed = nil
    if self.sim.profiles then self.sim.profiles:save(player) end
    self.send(player.id, Recovery.countdown(player))
end

-- Starting over ends the flag of the old figure. The log says so, since nobody of the project leadership has lifted it.
local function release(self, player)
    local figure = Lineage.replaced(player)
    local entry = figure and self.register:flag(figure)
    if not entry then return end
    self.register:note({figure = figure, person = entry.person, deed = "lifted", cause = "", reason = "Neuanfang der Figur",
                        author = player.characterName, account = player.account})
    self:tell(player)
end

-- Take away the jobs, the flat and the keys, and lock the cars. Only what is still there reaches the database.
local function strip(self, entry)
    local jobs = self.exchange.jobs
    for _, rank in ipairs(jobs.roster:ranks(entry.figure)) do
        jobs:dismiss(entry.figure, rank.job, entry.person, {name = "Tod der Figur", account = entry.account})
    end
    Ownership.seal(self.exchange, entry.figure)
    self.exchange.tenancy:clear(entry.figure)
end

-- The database can know a death without all that followed from it, if the server ended in between. Call it once the jobs, the
-- cars and the flats are complete.
function Fate:reconcile()
    for _, entry in pairs(self.register.last) do if entry.deed == "died" then strip(self, entry) end end
end

-- Note the death of a figure and take away what nobody may use any more. It can run again at any time and changes nothing the
-- second time. Files, traces, exhibits and weapons stay untouched, since the number of the figure stays.
local function close(self, figure, person, account, cause)
    if not self.register:death(figure) then
        self.register:note({figure = figure, person = person, deed = "died", cause = cause, reason = "", author = person,
                            account = account})
    end
    bury(self, self.register:death(figure))
    strip(self, self.register:death(figure))
    for department = 1, 2 do Desk.refresh(self.exchange.records, department, "person") end
end

-- An earlier figure of the account that still counts as alive has died, too. The database has lost its death, and the cause
-- with it.
local function recall(self, player)
    for _, figure in ipairs(Lineage.past(player)) do
        local phone = self.exchange.directory.figures[figure]
        if phone and not phone.dead then close(self, figure, phone.name, player.account, "") end
    end
end

-- Settle first what a dead figure has left behind if the server could not do it at the time of the death. Only the flag that
-- was there at the collapse threatens somebody who comes back unconscious.
function Fate:join(player)
    if player.former then
        player.former.account = player.account
        self:settle(player.former)
        player.former = nil
    end
    recall(self, player)
    if not player.created then return end
    release(self, player)
    local current = flag(self, player)
    if current then self:tell(player) end
    if player.faint and player.faint.doomed ~= current then player.faint.doomed = nil end
end

local function attended(self, patient)
    for _, player in pairs(self.sim.players) do
        local care = player.care
        if care and care.patient == patient and rescues[care.measure.id] then return true end
    end
    return self.exchange.police:rescues(patient)
end

-- Somebody doomed never wakes up alone: the last second ends with the death. A rescue that has already begun may finish.
-- Returns whether the time stands still for the figure.
function Fate:expire(player)
    if player.economy.rest ~= 1 or not (player.faint and player.faint.doomed) then return false end
    if not attended(self, player) then self:die(player, "wound") end
    return true
end

-- The death counts as soon as it is part of the profile. Without a profile nobody can die.
function Fate:die(player, cause)
    local profiles, rest = self.sim.profiles, player.economy.rest
    if player.dead or rest == 0 or not profiles then return false end
    player.dead, player.economy.rest = {cause = cause, at = math.floor(clock.unix())}, 1
    if not profiles:save(player) then
        player.dead, player.economy.rest = nil, rest
        return false
    end
    self:settle(player)
    self.send(player.id, "fate dead")
    return true
end

-- What follows from a death: the log, the estate, the wages that nobody gets any more, and the tattoos and the cupboard that
-- wait beside the record of the figure.
function Fate:settle(former)
    close(self, Lineage.figure(former), former.characterName, former.account, former.dead.cause)
    Payroll.forfeit(self.exchange.accounts, former)
    Wages.forfeit(self.exchange, former)
    local label = "dead-" .. former.dead.at
    if self.sim.profiles then Journal.archive(self.sim.profiles.store, former, label) end
    self.exchange.tenancy.cupboards:archive(former.name, label)
end

-- The decision of the player: a question, and the one answer to it. Whoever answers too early or too late has to be asked
-- again.
local function decide(self, player, answer)
    local faint, tick = player.faint, self.sim.tick
    if not faint or player.economy.rest == 0 or player.dead then return end
    if answer == "ask" then
        faint.asked = tick
    elseif answer == "no" then
        faint.asked = nil
    elseif answer == "yes" then
        local waited = tick - (faint.asked or tick)
        faint.asked = nil
        if waited >= Fate.pause and waited <= Fate.patience and self:die(player, "consent") then return end
        self.send(player.id, "fate failed")
    end
end

function Fate:receive(player, data)
    if self.sim.players[player.id] ~= player or not player.phone then return end
    local answer = data:match("^end (%a+)$")
    if answer then return decide(self, player, answer) end
    if player.economy.rest == 0 then Office.receive(self, player, data) end
end

return Fate
