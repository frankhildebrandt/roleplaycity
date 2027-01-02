-- Injuries, the permadeath flag and two deaths over the network and four runs of the server. `connect` opens another
-- connection to the same empty schema for every run.
local Aid = require("games.linden.aid")
local Cars = require("games.linden.ownership.inbox")
local Dealers = require("games.linden.ownership.dealers")
local Economy = require("games.linden.economy.service")
local Extras = require("games.linden.character.extras")
local Game = require("games.linden")
local Holdings = require("tests.holdings")
local Kit = require("tests.luggage")
local Lineage = require("games.linden.character.lineage")
local Needs = require("games.linden.economy.needs")
local Profiles = require("engine.profiles")
local Record = require("games.linden.economy.record")
local Register = require("games.linden.fate.register")
local Schema = require("games.linden.social.schema")
local Server = require("engine.server")
local Session = require("engine.client.session")
local Wounds = require("games.linden.combat.wounds")
local shift = require("tests.shift")
local address, street = "127.0.0.1", {x = -108, z = 80}
local reason, excuse = "Öffentlich vereinbart: »Über den Kai«, O'Neil \\ $1; --", "Mißverständnis, tut uns leid"
local Run = {}
Run.__index = Run

local function start(store, database)
    local server = Server.new(Game, {host = address, port = 0, characters = true, profiles = store, database = database})
    return setmetatable({server = server, sim = server.sim, database = database, clients = {}}, Run)
end

function Run:await(condition, label)
    local deadline = clock.now() + 10
    repeat
        self.server:poll(1)
        self.server:update()
        for _, client in ipairs(self.clients) do client:poll() end
        if condition() then return end
    until clock.now() > deadline
    error("Timeout: " .. label)
end

-- Returns the client and the figure on the server just as its profile describes it. The time of the server stands still
-- until the next call.
function Run:arrive(name)
    local client, player = Session.new(Game, {host = address, port = self.server.host:port(), name = name}), nil
    self.clients[#self.clients + 1] = client
    local deadline = clock.now() + 10
    repeat
        assert(clock.now() < deadline, name .. " does not arrive")
        self.server:poll(1)
        client:poll()
        for _, other in pairs(self.sim.players) do if other.name == name then player = other end end
    until player
    return client, player
end

-- The registration of a new figure, or with the Discord role that of its successor.
function Run:register(client, action, name)
    self:await(function() return client.profile and client.players[client.id] end, name .. " is connected")
    self:skip(0.1)
    client:action(("%s 24 %s %s"):format(action, Holdings.basic(client.profile.code), name))
    self:await(function() return client.profile.name == name and client.inbox.number end, name .. " is registered")
    return self.sim.players[client.id]
end

-- Somebody comes to the street, and only the first visit needs a registration.
function Run:join(name, z)
    local client, player = self:arrive(name)
    if not player.created then player = self:register(client, "start", name .. " West") end
    self:await(function() return client.inbox.number end, name .. " has a phone")
    self:put(player, z)
    return client, player
end

function Run:put(player, z)
    player.x, player.z, player.yaw, player.state.floor = street.x, z, 0, 0
    self.sim.interest:update(player)
    self.sim.world.occupants:update(player)
end

function Run:skip(seconds)
    for _ = 1, math.ceil(seconds * 60) do self.sim:step() end
end

-- Let the time of a single figure pass.
function Run:pass(player, seconds)
    for _ = 1, seconds * 60 do Economy.step(self.sim.service, player) end
end

-- Send a request and wait for what follows from it. The pause fills up the budget of requests.
function Run:ask(client, message, condition)
    self:skip(0.5)
    client:action("app " .. message)
    self:await(condition, message)
end

function Run:leave(client, player)
    client:close("Test complete")
    self:await(function() return self.sim.players[player.id] ~= player end, player.name .. " leaves")
end

-- End the server as the operator does, with everybody still connected.
function Run:stop()
    self.server:serve(function() return false end)
    assert(self.database:waiting() == 0)
    self:crash()
end

function Run:crash()
    for _, client in ipairs(self.clients) do client:close("Test complete") end
end

-- What a figure keeps of its injuries, and how everybody else sees it.
local function condition(player)
    return ("%s%s %s %s"):format(Extras.encode(player), player.economy.rest, tostring(player.state.influence),
        tostring(player.state.ragdoll))
end

-- The clinic examines somebody. Returns the findings as text.
function Run:findings(medic, nora, patient)
    medic.inbox.findings = nil
    self:put(nora, patient.z + 1.2)
    medic:action("app aid look " .. patient.id)
    self:await(function() return nora.care end, patient.name .. " is examined")
    self:skip(2.1)
    self:await(function() return medic.inbox.findings end, "the findings of " .. patient.name)
    local found, words = medic.inbox.findings, {}
    assert(found.id == patient.id)
    for _, key in ipairs({"awake", "level", "bleeding", "dressed", "lasting", "cause", "shot", "stab", "blow"}) do
        words[#words + 1] = key .. "=" .. tostring(found[key])
    end
    for _, offer in ipairs(found.offers) do words[#words + 1] = offer.measure.id .. ":" .. offer.state end
    return table.concat(words, " ")
end

-- The whole log as the project leadership reads it.
function Run:log(client)
    client.inbox.fates = nil
    self:ask(client, "fate log 0", function() return client.inbox.fates end)
    local lines = {}
    for i, row in ipairs(client.inbox.fates.rows) do lines[i] = Register:row(row) end
    return table.concat(lines, "\n")
end

-- Everything an officer reads about a number, and whether that figure has died.
function Run:dossier(client, number)
    local answers, lines = client.inbox.files.answers, {}
    answers.person, answers.exhibits, answers.calls = nil, nil, nil
    self:ask(client, "file person " .. number, function() return answers.person end)
    self:ask(client, "file exhibits ", function() return answers.exhibits end)
    self:ask(client, "file calls " .. number, function() return answers.calls end)
    local person = answers.person
    lines[1] = person.name .. " " .. person.marks .. " " .. person.notes
    for _, row in ipairs(person.rows) do
        if row.ticket then lines[#lines + 1] = ("ticket %d %s"):format(row.ticket.id, row.ticket.offences) end
        if row.arm then lines[#lines + 1] = "arm " .. row.arm.serial end
    end
    for _, row in ipairs(answers.exhibits.rows) do
        if row.person == number then lines[#lines + 1] = ("exhibit %d %s %s"):format(row.id, row.title, row.serial) end
    end
    for _, row in ipairs(answers.calls.rows) do lines[#lines + 1] = "call " .. row.number .. " " .. tostring(row.missed) end
    assert(#lines == 5, table.concat(lines, "\n"))
    return table.concat(lines, "\n"), person.died ~= nil
end

-- A car of this figure with a key for a friend, and a key for the car of the friend.
local function garage(run, player, friend)
    local deeds, figure, other = run.sim.world.deeds, Lineage.figure(player), Lineage.figure(friend)
    local function issue(owner) return deeds:issue(owner, 1, "-", Dealers.condition(Dealers[1]), Dealers[1].id) end
    local own, borrowed = issue(figure), issue(other)
    deeds:grant(own, other)
    deeds:grant(borrowed, figure)
    return own.plate
end

-- A fine, a note, a registered weapon, an exhibit and a call.
local function history(run, player, officer)
    local service, number = run.sim.service, player.number
    local draft = Record.copy(player.economy)
    draft.bank, draft.pocket = 7654321, Kit.fill("pocket", {pistol = 1})
    assert(Economy.commit(run.sim, player, draft))
    service.police.firearms:follow(player)
    local serial = service.police.firearms:of(number)[1].serial
    service.records.tickets:issue(number, {raub = 1}, 0, "Ida", officer.number)
    service.records.store:note(1, number, "Zeuge", "Kennt den Müller vom Kai")
    service.police.exhibits:add({kind = "casing", amount = 3, serial = serial, person = number, origin = "Kai", officer = "Ida"})
    service.history:keep(number, officer.number, false, true, -1)
end

-- The leadership, the clinic and the police, always in the same order.
local function staff(run)
    local ada, leader = run:join("Ada", 64)
    local nora, medic = run:join("Nora", 72)
    local ida, officer = run:join("Ida", 80)
    leader.teamRoles = {leadership = true}
    shift(medic, 10)
    shift(officer, 5)
    run:await(function() return medic.unit and officer.unit end, "the shifts")
    return ada, leader, nora, medic, ida, officer
end

local names = {"Ben", "Jule", "Kai", "Emil"}

-- Somebody bleeds, somebody has a bandage, somebody has taken too much, and somebody may die.
local function injure(store, database)
    local run, kept = start(store, database), {conditions = {}, findings = {}, files = {}, numbers = {}, plates = {}}
    local ada, leader, nora, medic, ida, officer = staff(run)
    local clients, players = {}, {}
    for i, name in ipairs(names) do clients[name], players[name] = run:join(name, 80 + 8 * i) end
    local ben, jule, kai, emil = players.Ben, players.Jule, players.Kai, players.Emil
    for _, name in ipairs({"Ben", "Emil"}) do
        history(run, players[name], officer)
        kept.numbers[name], kept.plates[name] = players[name].number, garage(run, players[name], leader)
        kept.files[name] = run:dossier(ida, kept.numbers[name])
    end
    for _, change in ipairs({{"flag", emil, reason}, {"flag", jule, reason}, {"lift", jule, excuse}}) do
        local verb, player, text = unpack(change)
        ada.inbox.verdict = nil
        run:ask(ada, ("fate %s %s %s"):format(verb, player.number, text), function() return ada.inbox.verdict end)
        assert(ada.inbox.verdict.done, ada.inbox.verdict.text)
    end
    kept.log = run:log(ada)
    assert(select(2, kept.log:gsub("\n", "")) == 2 and kept.log:find(reason, 1, true) and kept.log:find(excuse, 1, true))
    run:await(function() return clients.Emil.inbox.permadeath and not clients.Jule.inbox.permadeath end, "the notes")

    local service = run.sim.service
    Wounds.inflict(service, ben, 70, "stab")
    Wounds.inflict(service, jule, 99, "shot")
    Aid.effects.bandage(service, jule)
    kai.economy.effect, kai.economy.remaining, kai.economy.risk = "haze", 100, 1
    run:pass(kai, 1)
    Wounds.inflict(service, emil, 100, "shot")
    assert(ben.injury.bleeding and jule.injury.dressed and kai.faint.cause == "overdose" and emil.faint.doomed)
    for _, name in ipairs(names) do kept.findings[name] = run:findings(nora, medic, players[name]) end
    run:pass(emil, 400)
    run:leave(clients.Emil, emil)
    run:stop()
    for _, name in ipairs(names) do kept.conditions[name] = condition(players[name]) end
    assert(emil.economy.rest < Needs.rescue - 400 and emil.economy.rest > 2)
    return kept
end

-- The next run finds all of it unchanged, and the time that was left kills once.
local function expire(store, database, kept)
    local run, players, emil = start(store, database), {}, nil
    for _, name in ipairs(names) do
        emil, players[name] = run:arrive(name)
        local now = condition(players[name])
        assert(now == kept.conditions[name], name .. ": " .. kept.conditions[name] .. " became " .. now)
    end
    local ada, _, nora, medic, ida = staff(run)
    assert(run:log(ada) == kept.log, "The log has changed")
    for _, name in ipairs(names) do
        local found = run:findings(nora, medic, players[name])
        assert(found == kept.findings[name], name .. ": " .. kept.findings[name] .. " became " .. found)
    end
    local patient = players.Emil
    assert(emil.inbox.permadeath and emil.inbox.doomed and not emil.inbox.rise)
    run:pass(patient, patient.economy.rest - 1)
    assert(not patient.dead and patient.economy.rest == 1)
    run:await(function() return emil.inbox.dead end, "the death")
    local files, died = run:dossier(ida, kept.numbers.Emil)
    assert(files == kept.files.Emil and died)
    run:stop()
end

-- Nobody gets the car of a dead figure, whoever had a key.
function Run:sealed(client, plate)
    client.inbox.cars.reply = nil
    self:ask(client, "cars fetch " .. plate, function() return client.inbox.cars.reply end)
    return client.inbox.cars.reply.reason == Cars.reasons.rights and not client.inbox.cars.keys[plate]
end

-- The next figure inherits nothing and may start over without touching the dead. Then somebody dies while the server
-- cannot write anything down any more.
local function succeed(store, database, kept)
    local run = start(store, database)
    local ada, _, _, _, ida = staff(run)
    local emil, fresh = run:arrive("Emil")
    assert(not fresh.created and not fresh.dead and Lineage.figure(fresh) == "Emil:1")
    fresh = run:register(emil, "start", "Mika Ost")
    local normal, second = Record.new(), fresh.number
    assert(second ~= kept.numbers.Emil and fresh.economy.bank == normal.bank and fresh.economy.cash == normal.cash)
    assert(not next(fresh.keys) and #run.sim.service.police.firearms:of(second) == 0 and condition(fresh) == "@line 1\n0 nil nil")
    assert(run.sim.world.deeds.plates[kept.plates.Emil].owner == "Emil:0")
    assert(run:sealed(emil, kept.plates.Emil) and run:sealed(ada, kept.plates.Emil))
    local files, died = run:dossier(ida, kept.numbers.Emil)
    assert(files == kept.files.Emil and died)

    fresh.resetGranted = true
    fresh = run:register(emil, "reset", "Mika Nord")
    assert(Lineage.figure(fresh) == "Emil:2" and not run.sim.service.directory.numbers[second])
    files, died = run:dossier(ida, kept.numbers.Emil)
    assert(files == kept.files.Emil and died)

    local client, ben = run:join("Ben", 88)
    Wounds.inflict(run.sim.service, ben, 100, "shot")
    run:ask(client, "fate end ask", function() return ben.faint.asked end)
    run:skip(1)
    assert(database:flush(5))
    run.server.database = nil
    run:ask(client, "fate end yes", function() return client.inbox.dead end)
    assert(ben.dead and database:waiting() > 0, "The death must be lost")
    run:crash()
end

-- The profile alone still knows the second death. The next visit settles it, a further one changes nothing.
local function settle(store, database, kept)
    local run = start(store, database)
    local register, deeds = run.sim.service.fates.register, run.sim.world.deeds
    assert(not register:death("Ben:0") and next(deeds.plates[kept.plates.Ben].keys))
    local ada, _, _, _, ida = staff(run)
    for _ = 1, 2 do
        local client, fresh = run:arrive("Ben")
        assert(not fresh.created and Lineage.figure(fresh) == "Ben:1" and register:death("Ben:0").cause == "consent")
        run:leave(client, fresh)
    end
    for _, name in ipairs({"Ben", "Emil"}) do
        local files, died = run:dossier(ida, kept.numbers[name])
        assert(files == kept.files[name] and died, name)
        assert(deeds.plates[kept.plates[name]].owner == name .. ":0" and run:sealed(ada, kept.plates[name]))
    end
    run:stop()
end

-- The server can end between the entry of a death and what follows from it. The next start makes up for it, and the one after
-- that has nothing to write.
local function reconcile(store, connect, kept)
    local database = connect()
    database:read(("INSERT INTO job_members (figure, rank, shift_desk) SELECT 'Emil:0', min(id), 0 FROM job_ranks; "
        .. "INSERT INTO job_extras (figure, job, rank) SELECT 'Emil:0', max(job), max(id) FROM job_ranks; "
        .. "INSERT INTO car_keys (plate, figure) VALUES ('%s', 'Ada:0'); "
        .. "INSERT INTO rentals (tenant, unit, ends) VALUES ('Ben:0', 'slate-mason-6/2a', 9999999999), "
        .. "('Ada:0', 'slate-mason-6/2b', 9999999999); "
        .. "INSERT INTO rental_keys (tenant, unit, figure) VALUES ('Ben:0', 'slate-mason-6/2a', 'Ada:0'), "
        .. "('Ada:0', 'slate-mason-6/2b', 'Emil:0')"):format(kept.plates.Ben))
    local run = start(store, database)
    assert(#run.sim.world.roster:ranks("Emil:0") == 0 and not next(run.sim.world.deeds.plates[kept.plates.Ben].keys))
    local leases = run.sim.world.leases
    assert(not leases.tenants["Ben:0"] and not next(leases:of("Ada:0", "slate-mason-6/2b").keys))
    run:stop()
    database = connect()
    run = start(store, database)
    assert(database:waiting() == 0, "The estate was settled before")
    run:stop()
end

-- The log and the tables after all runs.
local function verify(database, kept)
    local words = {}
    for i, entry in ipairs(Register.open(database).list) do
        words[i] = table.concat({entry.figure, entry.deed, entry.cause, entry.author}, " ")
    end
    assert(table.concat(words, ", ") == "Emil:0 flagged  Ada West, Jule:0 flagged  Ada West, Jule:0 lifted  Ada West, "
        .. "Emil:0 died wound Emil West, Ben:0 died consent Ben West", table.concat(words, ", "))
    local phones = {}
    for _, row in ipairs(database:read("SELECT figure, number FROM phones")) do phones[row[1]] = row[2] end
    assert(phones["Emil:0"] == kept.numbers.Emil and phones["Ben:0"] == kept.numbers.Ben and phones["Emil:2"])
    assert(not phones["Emil:1"] and not phones["Ben:1"])
    assert(#database:read("SELECT plate FROM car_keys") == 0, "No key of or for the dead is left")
    assert(#database:read("SELECT figure FROM rental_keys") == 0 and #database:read("SELECT tenant FROM rentals") == 1)
    for _, name in ipairs({"job_members", "job_extras"}) do
        assert(#database:read("SELECT figure FROM " .. name .. " WHERE figure = 'Emil:0'") == 0, name)
    end
end

-- A database from before the log of the fates gets it without losing anything, and the previous server still starts with
-- the result.
local function migrate(database)
    local step
    for i, sql in ipairs(Schema) do if sql == require("games.linden.fate.schema") then step = i end end
    assert(step, "The log of the fates has a step")
    local previous = {unpack(Schema, 1, step - 1)}
    database:migrate(previous)
    database:read("INSERT INTO phones (number, figure, name) VALUES (100001, 'Jule:0', 'Jule West')")
    assert(database:read("SELECT to_regclass('fates') IS NULL")[1][1] == "t")
    database:migrate(Schema)
    database:migrate(previous)
    assert(tonumber(database:read("SELECT max(step) FROM schema_steps")[1][1]) == #Schema)
    assert(database:read("SELECT name FROM phones")[1][1] == "Jule West")
    local register = Register.open(database)
    assert(#register.list == 0)
    register:note({figure = "Jule:0", person = "Jule West", deed = "flagged", cause = "", reason = reason, author = "Ada",
                   account = "Ada"})
    assert(database:flush(5) and Register.open(database):flag("Jule:0").reason == reason)
    database:read("DELETE FROM phones; DELETE FROM fates")
end

return function(connect)
    migrate(connect())
    local store = Profiles.temporary(Game.capacity)
    local kept = injure(store, connect())
    expire(store, connect(), kept)
    succeed(store, connect(), kept)
    settle(store, connect(), kept)
    reconcile(store, connect, kept)
    verify(connect(), kept)
end
