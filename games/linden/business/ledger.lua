local identity = require("games.linden.life.identity")
local Money = require("games.linden.economy.money")
local Record = require("games.linden.economy.record")
local Text = require("games.linden.social.text")
local Rules = require("games.linden.business.rules")
local Ledger = {}
Ledger.__index = Ledger

local function key(value)
    return type(value) == "string" and #value > 0 and #value <= 64
end

local function validFirm(firm, members)
    if type(firm) ~= "table" or not Rules.title(firm.name) or not Money.valid(firm.bank)
        or type(firm.stock) ~= "table" or type(firm.staff) ~= "table" then return false end
    for id, count in pairs(firm.stock) do
        if type(id) ~= "string" or not Rules.goods[id] or not Rules.integer(count, Rules.capacity) then return false end
    end
    local slots = {}
    for id, job in pairs(firm.staff) do
        if not key(id) or members[id] or type(job) ~= "table" or not Rules.roles[job.role]
            or not Money.valid(job.wage) or job.wage == 0 or type(job.name) ~= "string"
            or #job.name > 64 or not Text.valid(job.name)
            or not Rules.integer(job.slot, Rules.team) or slots[job.slot] then return false end
        slots[job.slot], members[id] = true, true
    end
    return true
end

-- Reject the whole file on a broken relation, including duplicate jobs or owner identities.
local function valid(data)
    if type(data) ~= "table" or data.version ~= 1 or type(data.firms) ~= "table"
        or not Rules.integer(data.sequence, 999999999999) then return false end
    local members, names = {}, {}
    for owner, firm in pairs(data.firms) do
        if not key(owner) or members[owner] then return false end
        members[owner] = true
        if not validFirm(firm, members) or names[Rules.key(firm.name)] then return false end
        names[Rules.key(firm.name)] = true
    end
    return true
end

function Ledger.open(archive)
    local data, err = archive:get("firms")
    if err then return end
    if data == nil then data = {version = 1, sequence = 1, firms = {}} end
    if valid(data) then
        return setmetatable({archive = archive, data = data, firms = data.firms, changes = {}}, Ledger)
    end
end

function Ledger:find(id)
    if self.firms[id] then return self.firms[id], nil, id end
    for owner, firm in pairs(self.firms) do
        if firm.staff[id] then return firm, firm.staff[id], owner end
    end
end

function Ledger:account(player)
    local draft = Record.decode(Record.encode(player.economy))
    self.changes[#self.changes+1] = {player = player, before = player.economy, draft = draft}
    return draft
end

-- Publish balances, bags and stock in one journal entry or restore every live profile.
function Ledger:save()
    self.data.sequence = self.data.sequence + 1
    if not valid(self.data) then return false end
    local players = {}
    for i, change in ipairs(self.changes) do
        change.draft.revision = Record.next(change.before)
        change.player.economy, players[i] = change.draft, change.player
    end
    self.committed = self.archive:write({firms = self.data}, players)
    if self.committed then return true end
    for _, change in ipairs(self.changes) do change.player.economy = change.before end
    return false
end

-- A character reset keeps owned assets, but no contracts or former employees.
function Ledger:reset(player)
    local old, current = identity({name = player.name}), identity(player)
    local firm, job, owner = self:find(old)
    if not firm or old == current then return {} end
    if self:find(current) then return end
    local affected = {}
    if job then
        firm.staff[old], affected[owner] = nil, true
    else
        affected, firm.staff = firm.staff, {}
        self.firms[old], self.firms[current] = nil, firm
    end
    if self:save() then return affected end
end

return Ledger
