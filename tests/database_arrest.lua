-- An arrest over the network and three runs of the server: a pistol in the holster and a knife in the suitcase are found,
-- seized with their bags, still there after a restart and handed back unchanged. `connect` opens another connection to
-- the same empty schema for every run.
local Bags = require("games.linden.economy.bags")
local Economy = require("games.linden.economy.service")
local Firearms = require("games.linden.police.firearms")
local Game = require("games.linden")
local Holdings = require("tests.holdings")
local Kit = require("tests.luggage")
local Profiles = require("engine.profiles")
local Record = require("games.linden.economy.record")
local Server = require("engine.server")
local Session = require("engine.client.session")
local shift = require("tests.shift")
local address = "127.0.0.1"
local Run = {}
Run.__index = Run

local function start(store, database)
    return setmetatable({server = Server.new(Game, {host = address, port = 0, characters = true, profiles = store, database = database}),
                         database = database, clients = {}}, Run)
end

function Run:await(condition, label)
    local deadline = clock.now() + 5
    repeat
        self.server:poll(1)
        self.server:update()
        for _, client in ipairs(self.clients) do client:poll() end
        if condition() then return end
    until clock.now() > deadline
    error("Timeout: " .. label)
end

-- Returns the client and the figure on the server. The first visit creates it.
function Run:join(name, x, z)
    local client = Session.new(Game, {host = address, port = self.server.host:port(), name = name})
    self.clients[#self.clients + 1] = client
    self:await(function() return client.profile and client.players[client.id] end, name .. " joins")
    if not client.profile.created then
        client:action("start 24 " .. Holdings.basic(client.profile.code) .. " " .. name .. " West")
        self:await(function() return client.profile.created end, name .. " is created")
    end
    local player = self.server.sim.players[client.id]
    player.x, player.z, player.yaw, player.state.floor = x, z, 0, 0
    self.server.sim.interest:update(player)
    return client, player
end

-- The officer asks for something and waits for what follows from it.
function Run:ask(client, message, condition)
    for _ = 1, 15 do self.server:update() end
    client:action("app " .. message)
    self:await(condition, message)
end

function Run:stop()
    for _, client in ipairs(self.clients) do client:close("Test complete") end
    for _ = 1, 20 do
        self.server:poll(1)
        self.server:update()
    end
    assert(self.server.sim:flush() and self.database:flush(5) and self.database:waiting() == 0)
end

-- The cuffs of somebody as this client sees them.
local function cuffs(client, player)
    local seen = client.players[player.id]
    return seen and (seen.state.cuffs or 0)
end

local function belongings(player)
    return Record.encode(player.economy):match(":B([^:]+)")
end

local function outfit(run, player)
    local draft = Record.decode(Record.encode(player.economy))
    draft.pocket, draft.worn = Kit.fill("pocket", {water = 1}), Bags.new("worn")
    Kit.wear(draft, "hip", Kit.fill("holster", {pistol = 1}))
    Kit.wear(draft, "left", Kit.fill("suitcase", {knife = 1}))
    assert(Economy.commit(run.server.sim, player, draft))
end

local function seize(store, database)
    local run = start(store, database)
    local officer, mira = run:join("Mira", -108, 81.2)
    local _, ben = run:join("Ben", -108, 80)
    local police = run.server.sim.service.police
    shift(mira, 5)
    run:await(function() return mira.unit end, "the officer on duty")
    outfit(run, ben)
    local before, holster, suitcase = belongings(ben), Kit.worn(ben.economy, "hip").key, Kit.worn(ben.economy, "left").key
    run:ask(officer, "police cuff " .. ben.id .. " 2", function() return cuffs(officer, ben) == 2 end)
    run:ask(officer, "police search " .. ben.id, function() return officer.inbox.police.bags end)
    local rows = {}
    for _, row in ipairs(officer.inbox.police.bags.rows) do rows[row.good] = row end
    local serial = police.firearms:of(ben.number)[1].serial
    assert(rows.pistol.serials == serial and rows.pistol.bag == holster and rows.knife.bag == suitcase and rows.knife.depth == 1)
    for i, goal in ipairs({holster, suitcase, "pocket water"}) do
        run:ask(officer, "police seize " .. ben.id .. " " .. goal, function() return #police.exhibits.list == i end)
    end
    run:await(function() return #officer.inbox.police.bags.rows == 0 end, "the empty search")
    assert(not next(ben.economy.worn.slots) and not next(ben.economy.pocket.slots))
    run:stop()
    return before, serial
end

local function giveback(store, database, before, serial)
    local run = start(store, database)
    local officer, mira = run:join("Mira", -108, 81.2)
    local client, ben = run:join("Ben", -108, 80)
    local police = run.server.sim.service.police
    shift(mira, 5)
    run:await(function() return mira.unit end, "the officer on duty")
    assert(#police.exhibits.list == 3 and police.firearms.bySerial[serial].state == Firearms.seized)
    run:await(function() return cuffs(client, ben) == 2 end, "the cuffs after the restart")
    assert(not next(ben.economy.worn.slots) and not next(ben.economy.pocket.slots))
    run:ask(officer, "police cuff " .. ben.id .. " 0", function() return cuffs(client, ben) == 0 end)
    for left = 2, 0, -1 do
        local id = police.exhibits.list[1].id
        run:ask(officer, "file giveback " .. id, function() return #police.exhibits.list == left end)
    end
    run:await(function()
        local state = client.inbox.economy and client.inbox.economy.state
        return state and state.revision == ben.economy.revision
    end, "the owner sees everything again")
    assert(belongings(ben) == before and belongings({economy = client.inbox.economy.state}) == before)
    run:stop()
end

return function(connect)
    local store = Profiles.temporary(Game.capacity)
    local before, serial = seize(store, connect())
    giveback(store, connect(), before, serial)

    local run = start(store, connect())
    local _, ben = run:join("Ben", -108, 80)
    local police = run.server.sim.service.police
    assert(#police.exhibits.list == 0 and belongings(ben) == before and not ben.state.cuffs)
    assert(#police.firearms:of(ben.number) == 1 and police.firearms:of(ben.number)[1].serial == serial)
    run:stop()
end
