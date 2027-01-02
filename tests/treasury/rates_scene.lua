-- A server with a faked gateway for everything about the amounts of the game: roles can change at any time, the clock stands
-- still until a test moves it, and a small database outlives the server.
local Book = require("games.linden.treasury.book")
local City = require("games.linden.treasury.city")
local Fixture = require("tests.economy.fixture")
local Game = require("games.linden")
local Protocol = require("engine.protocol")
local Roster = require("games.linden.jobs.roster")
local Server = require("engine.server")
local Wire = require("games.linden.records.wire")
-- Noon leaves room for a whole test on the same day.
local Scene = {now = os.time({year = 2027, month = 3, day = 10, hour = 12})}
Scene.__index = Scene

-- The first one joins as the project lead.
function Scene.new(store, database)
    local f, records = Fixture.new(store, database), {}
    local admissions = {}
    function admissions:name(_, id)
        if records[id] then return records[id].name, false, records[id].roles end
    end
    local self = setmetatable({f = f, sim = f.sim, service = f.sim.service, records = records}, Scene)
    self.server = setmetatable({sim = f.sim, admissions = admissions, admin = Game.admin, pending = {}}, Server)
    self.lead = self:join(1, "Ada", {leadership = true})
    return self
end

function Scene:join(id, name, roles, draft)
    local player = self.f:join(id, name, draft)
    self:roles(player, roles or {})
    return player
end

function Scene:roles(player, roles)
    self.records[player.id] = {name = player.name, roles = roles}
    player.teamRoles = roles
    Game.admin.sync(self.server, player)
end

-- Everything that one player gets to hear while something happens.
function Scene:heard(player, action)
    local from, list = #self.f.sent, {}
    action()
    for i = from + 1, #self.f.sent do
        if self.f.sent[i][1] == player.id then list[#list + 1] = self.f.sent[i][2] end
    end
    return list
end

-- Send a request about the money the way a client does. The budget of requests is full again each time.
function Scene:send(player, request)
    self.sim.tick = self.sim.tick + 15
    self.server:receive(player.id, Protocol.events, "app admin money " .. request)
end

local function reply(list, start)
    for _, text in ipairs(list) do if text:sub(1, #start) == start then return text:sub(#start + 1) end end
end

-- The project lead changes something and gets this result.
function Scene:ask(request, expected, player)
    player = player or self.lead
    local verb = request:match("^%l+")
    local result = reply(self:heard(player, function() self:send(player, request) end), "money result " .. verb .. " ")
    assert(result == expected, ("%s returned %s instead of %s"):format(request, tostring(result), expected))
end

-- The rows of a page, each cut into its fields.
function Scene:page(request, player)
    player = player or self.lead
    local heard = self:heard(player, function() self:send(player, request) end)
    local text = reply(heard, "money " .. request:match("^%l+") .. "\n")
    local rows = {}
    for i, line in ipairs(Wire.split(assert(text, request), "\n")) do rows[i] = Wire.split(line, "\t") end
    return rows
end

-- The fields after the kind of a row in the overview, and after its name if there is one.
function Scene:row(kind, name)
    for _, row in ipairs(self:page("view")) do
        if row[1] == kind and (not name or row[2] == name) then return {unpack(row, name and 3 or 2)} end
    end
end

function Scene:city()
    return self.service.accounts:open(City.key)
end

-- Add money to the till of the city or take some out.
function Scene:grant(cents, expected)
    self:ask(("grant %d %.0f"):format(City.mark(self:city()), cents), expected or "done")
end

-- Put somebody on duty with a rank that may pay something.
function Scene:work(player, rank)
    local roster = self.sim.world.roster
    player.rank, player.state.duty = rank, rank:dress()
    roster:shift(Roster.figure(player), rank)
    roster:check(player)
    assert(player.rank == rank and player.state.duty)
end

function Scene:hire(player, rank)
    self.sim.world.roster:assign(Roster.figure(player), rank, player.name, {name = "Ada", account = "Ada"})
    self:work(player, rank)
end

-- Let the service look after everything once.
function Scene:pass()
    self.sim.tick = math.ceil((self.sim.tick + 1) / 30) * 30
    self.service:update()
end

-- Every cent is in the books, and none came from nowhere.
function Scene:balanced()
    local store = self.sim.profiles.store
    local sum, all = store:circulation(), store:books().all
    assert(sum.cash + sum.bank + sum.till == Book.net(all), "The books differ from the records")
    assert(not all.unknown, "Money without a source")
    return all
end

-- Stands in for PostgreSQL where there is none. It only knows the tables that matter here. A statement that matches `lost`
-- never arrives, like after a crash.
function Scene.database()
    local tables = {economy_rates = {}, economy_log = {}, tickets = {}, phones = {}}
    local self = {tables = tables, migrate = function() end}
    local apply = {
        ["WITH along AS (INSERT INTO economy_rates"] = function(...)
            local id, _, _, _, rate, _, value = ...
            tables.economy_rates[rate], tables.economy_log[tonumber(id)] = {rate, value}, {...}
        end,
        ["INSERT INTO phones"] = function(number, figure, name) tables.phones[figure] = {figure, number, name} end,
        ["INSERT INTO tickets"] = function(...) tables.tickets[tonumber((...))] = {...} end,
        ["UPDATE tickets SET paid"] = function(id) tables.tickets[tonumber(id)][9] = "t" end,
    }
    function self:read(sql)
        local rows = {}
        for _, row in pairs(tables[sql:match("FROM ([%w_]+)[^()]*$")] or {}) do rows[#rows + 1] = {unpack(row)} end
        table.sort(rows, function(a, b) return (tonumber(a[1]) or a[1]) < (tonumber(b[1]) or b[1]) end)
        return rows
    end
    function self:write(sql, ...)
        local values = {...}
        for i, value in ipairs(values) do values[i] = tostring(value) end
        if self.lost and sql:find(self.lost, 1, true) then return end
        for start, change in pairs(apply) do if sql:sub(1, #start) == start then change(unpack(values)) end end
    end
    return self
end

return Scene
