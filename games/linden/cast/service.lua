-- The figures of one account. Each has a profile of its own, and with it everything a figure owns, knows and is. The main
-- figure is the one the account starts with. The verified Discord role "Team" opens the choice. Everybody else only ever
-- has the main figure, and nothing is kept for them here.
local Alias = require("games.linden.cast.alias")
local Flows = require("games.linden.treasury.flows")
local Permissions = require("engine.permissions")
local Swap = require("games.linden.cast.swap")
local Wire = require("games.linden.records.wire")
-- "pause" lies between two requests of one person, in ticks.
local Cast = {pause = 60}
Cast.__index = Cast

function Cast.new(exchange, database)
    local self = setmetatable({exchange = exchange, sim = exchange.sim, send = exchange.send, database = database,
                               accounts = {}, owners = {}}, Cast)
    for _, row in ipairs(database and database:read(
        "SELECT account, number, key, name, main FROM characters ORDER BY account, number") or {}) do
        local account, number, key, name, main = unpack(row)
        local list = self.accounts[account] or {}
        self.accounts[account], self.owners[key] = list, account
        list[#list + 1] = {number = tonumber(number), key = key, name = name}
        if main == "t" or not list.main then list.main = list[#list] end
    end
    return self
end

-- The profile an account starts with.
function Cast:lead(account)
    local list = self.accounts[account]
    return list and list.main.key or account
end

-- The account behind a profile or a figure.
function Cast:owner(figure)
    local key = figure:match("^[^:]+")
    return self.owners[key] or key
end

local function find(list, field, value)
    for _, entry in ipairs(list or {}) do
        if entry[field] == value then return entry end
    end
end

-- The number of the next figure. An operator may have deleted one in between.
local function following(list)
    return #list > 0 and list[#list].number + 1 or 1
end

local function keep(self, account, entry)
    if not self.database then return end
    self.database:write([[INSERT INTO characters (account, number, key, name, main) VALUES ($1, $2, $3, $4, $5)
        ON CONFLICT (account, number) DO UPDATE SET name = excluded.name]],
        account, entry.number, entry.key, entry.name, entry == self.accounts[account].main and "t" or "f")
end

-- A figure enters the list once it has a name, and a new name replaces the old one.
local function note(self, player)
    local list = self.accounts[player.account]
    local entry = find(list, "key", player.name)
    if not entry then
        entry = {number = following(list), key = player.name}
        list[#list + 1], self.owners[entry.key] = entry, player.account
        list.main = list.main or entry
    end
    if entry.name == player.characterName then return end
    entry.name = player.characterName
    keep(self, player.account, entry)
end

local function allowed(player)
    return not player.consentDue and Permissions.allows(player, "playCast")
end

-- Tell the owner about all figures, or that the choice is closed.
local function tell(self, player)
    local open = allowed(player) or nil
    if not open and not player.casting then return end
    player.casting = open
    if not open then return self.send(player.id, "figure off") end
    local own = {number = 1, key = player.name, name = player.characterName}
    local list = self.accounts[player.account] or {main = own, own}
    self.send(player.id, "figure list")
    for _, entry in ipairs(list) do
        if entry.name then
            self.send(player.id, "figure more " .. Wire.row(entry.number, entry.name, entry == list.main and 1 or 0,
                entry.key == player.name and 1 or 0))
        end
    end
end

-- Reserve the profile of a figure. The books expect the welcome money with every new one, so tell them that there is none.
local function open(sim, fresh, player, new)
    local function join() return sim.profiles:join(sim, fresh, player) end
    if not new then return join() end
    return Flows.during({welcome = 0}, join)
end

-- Go on with the figure of this profile. A new one begins without money, because an account may have any number of them. An
-- error in between reserves neither of the two, so the account can still connect.
local function play(self, player, key, new)
    local sim = self.sim
    local reason = Swap.refusal(self.exchange, player)
    if reason then return reason end
    if not sim.profiles or not sim.profiles:save(player) then return "error" end
    local fresh = sim.game.spawn(player.id, key)
    if new then fresh.economy.cash, fresh.economy.bank = 0, 0 end
    if not open(sim, fresh, player, new) then return "place" end
    local done, trace = xpcall(function() Swap.hand(sim, player, fresh, "figure") end, debug.traceback)
    sim.profiles:release(player.name)
    if done then return end
    sim.profiles:release(key)
    error(trace, 0)
end

-- Each returns the status for the person who asked, or nothing if the figure changed.
local verbs = {}

-- The new figure gets its name, age and look like the first one of every player.
function verbs.new(self, player)
    local account = player.account
    if not player.created then return "denied" end
    self.accounts[account] = self.accounts[account] or {}
    note(self, player)
    return play(self, player, Alias.figure(account, following(self.accounts[account])), true)
end

local function chosen(self, player, number)
    return find(self.accounts[player.account], "number", tonumber(number))
end

function verbs.play(self, player, number)
    local entry = chosen(self, player, number)
    if not entry or entry.key == player.name then return "gone" end
    return play(self, player, entry.key)
end

-- Leave a figure without a name. A new one goes back to the main figure. The successor of a dead one goes on to the next
-- of the list, so several of them in a row lead to every other.
function verbs.back(self, player)
    local list = self.accounts[player.account]
    if player.created or not list then return "gone" end
    local entry = list.main
    for i, own in ipairs(list) do
        if own.key == player.name then entry = list[i % #list + 1] end
    end
    if entry.key == player.name then return "gone" end
    return play(self, player, entry.key)
end

function verbs.main(self, player, number)
    local entry = chosen(self, player, number)
    if not entry then return "gone" end
    self.accounts[player.account].main = entry
    if self.database then
        self.database:write("UPDATE characters SET main = (number = $2) WHERE account = $1", player.account, entry.number)
    end
    tell(self, player)
    return "main"
end

-- Whoever has no right gets no answer at all. The pause goes along with the connection to the next figure.
function Cast:receive(player, data)
    if not allowed(player) then return end
    local verb, detail = data:match("^(%l+) ?(%d*)$")
    if not verbs[verb] then return end
    local status = "wait"
    if self.sim.tick >= (player.nextEdit or 0) then
        player.nextEdit = self.sim.tick + Cast.pause
        status = verbs[verb](self, player, detail)
    end
    if status then self.send(player.id, "figure note " .. status) end
end

function Cast:join(player)
    if player.created and not player.guest and self.accounts[player.account] then note(self, player) end
    tell(self, player)
end

function Cast:update()
    for _, player in pairs(self.sim.players) do
        if player.casting ~= (allowed(player) or nil) then tell(self, player) end
    end
end

return Cast
