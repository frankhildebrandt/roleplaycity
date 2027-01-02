local book = require("games.linden.economy.booking")
local Record = require("games.linden.accounts.record")
-- The accounts of organisations, each in a record next to the profiles. `book` is the only way to move money between a
-- figure and an organisation: both sides reach the disk together and exactly once, or not at all.
-- A damaged account stays closed and is tried again after "patience" seconds. Worked time is saved every "interval" seconds.
local Accounts = {patience = 60, interval = 30}
Accounts.__index = Accounts

function Accounts.new(sessions)
    return setmetatable({sessions = sessions, list = {}, earned = {}, unreadable = {}, saving = 0}, Accounts)
end

-- The name of the account that belongs to a job.
function Accounts.key(job)
    return "$" .. job.id
end

local function load(self, key)
    local data, err
    if self.sessions then data, err = self.sessions.store:read(key) end
    local account = not err and (data and Record.decode(data) or not data and Record.new())
    if account then return account end
    if not self.unreadable[key] then io.stderr:write("Could not load an account\n") end
    self.unreadable[key] = clock.now() + Accounts.patience
end

-- The account with this key, see Accounts.key, or "$" and a word. Only to look at, see `book` for changes.
function Accounts:open(key)
    if not self.list[key] and clock.now() >= (self.unreadable[key] or 0) then self.list[key] = load(self, key) end
    return self.list[key]
end

local function store(self, key, data)
    return not self.sessions or self.sessions.store:write(key, data)
end

-- Let `change` work on a copy of the account. Returns the copy with its record, or nothing and why it failed, which is also
-- what `change` returns to refuse.
local function propose(self, key, change)
    local account = self:open(key)
    if not account then return nil, "error" end
    local copy = Record.copy(account)
    local reason = change(copy)
    if reason then return nil, reason end
    copy.revision = account.revision + 1
    local data = Record.fit(copy)
    if not data then return nil, "full" end
    assert(Record.decode(data), "An account would be unreadable")
    return {account = copy, data = data}
end

-- Change an account and save it, with a player together with the draft of the own economy. The new state only counts
-- afterwards. Returns why it failed.
function Accounts:book(key, change, player, draft)
    local proposal, reason = propose(self, key, change)
    if not proposal then return reason end
    local saved
    if player then
        saved = book({[player] = draft}, function()
            return not self.sessions or self.sessions:saveWith(player, key, proposal.data)
        end)
    else
        saved = store(self, key, proposal.data)
    end
    if not saved then return "error" end
    self.list[key], self.earned[key] = proposal.account, nil
end

-- Change two accounts together, each with its own function. Returns why it failed.
function Accounts:pair(first, change, second, other)
    local drafts = {}
    for key, edit in pairs({[first] = change, [second] = other}) do
        local draft, reason = propose(self, key, edit)
        if not draft then return reason end
        drafts[key] = draft
    end
    if self.sessions and not self.sessions.store:writePair(first, drafts[first].data, second, drafts[second].data) then
        return "error"
    end
    self.list[first], self.list[second] = drafts[first].account, drafts[second].account
    self.earned[first], self.earned[second] = nil, nil
end

-- Count work that an account owes somebody, see Record.earn. That happens every second, so it is saved only now and then.
function Accounts:earn(key, owner, name, sum)
    local account = self:open(key)
    if not account then return end
    Record.earn(account, owner, name, sum)
    self.earned[key] = true
end

-- Save the work counted since the last time. Returns whether everything is on the disk.
function Accounts:flush()
    local ok = true
    for key in pairs(self.earned) do
        local data = Record.fit(self.list[key])
        if data and store(self, key, data) then self.earned[key] = nil else ok = false end
    end
    if not ok then io.stderr:write("Could not save the wages of an account\n") end
    return ok
end

-- Strike what an account still owes somebody, with a line in the cash book if there is a purpose. If the disk fails, the
-- next save makes up for it.
function Accounts:forfeit(key, owner, by, purpose)
    local account = self:open(key)
    if not account or not account.wages[owner] then return end
    if purpose then Record.post(account, 0, by, purpose) end
    account.wages[owner], self.earned[key] = nil, true
    self:flush()
end

function Accounts:update(tick)
    if tick < self.saving then return end
    self.saving = tick + Accounts.interval * 60
    self:flush()
end

return Accounts
