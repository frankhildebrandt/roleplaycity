local Database = require("engine.database")
local Schema = require("games.linden.social.schema")
local Arrest = require("tests.database_arrest")
local Directory = require("games.linden.social.directory")
local Board = require("games.linden.social.board")
local Fate = require("tests.database_fate")
local Files = require("tests.database_records")
local Garage = require("tests.database_garage")
local Handover = require("tests.database_handover")
local Jobs = require("tests.database_jobs")
local Memberships = require("tests.database_memberships")
local Messages = require("tests.database_messages")
local Mail = require("tests.database_mail")
local Numbers = require("tests.database_numbers")
local Police = require("tests.database_police")
local Business = require("tests.database_business")
local Robbery = require("tests.database_robbery")
local Cars = require("tests.database_cars")
local Sales = require("tests.database_sales")
local Towing = require("tests.database_towing")
local Homes = require("tests.database_homes")
local Economy = require("tests.database_economy")
local Creations = require("tests.database_creations")
local Payphone = require("tests.database_payphone")
local Reset = require("tests.database_reset")
local History = require("games.linden.social.history")
local Consent = require("games.linden.character.consent")
local Profile = require("games.linden.social.profile")

-- A link that answers from a script and records what reaches the database.
local function link(answers)
    local self = {sent = {}}
    function self:open() return self.down and "offline" or "ready" end
    function self:send(sql, values)
        self.sent[#self.sent + 1] = {sql = sql, values = values}
        return true
    end
    function self:poll() return table.remove(answers, 1) or "done" end
    function self:error() return "scripted" end
    return self
end

local stderr = io.stderr
io.stderr = {write = function() end}
local now, real = 100, clock.now
clock.now = function() return now end

-- The order stays, a refused change is dropped and a lost answer repeats the same statement.
local wire = link({"pending", "done", "refused", "offline", "done"})
local database = Database.new(wire)
for i = 1, 4 do database:write("INSERT " .. i, i, true) end
database:update()
assert(#wire.sent == 1 and database:waiting() == 4 and wire.sent[1].values[2] == "true")
database:update()
assert(#wire.sent == 3 and database:waiting() == 2)
database:update()
assert(#wire.sent == 3, "A lost connection must not be hammered")
now = now + 1.1
database:update()
assert(wire.sent[4].sql == "INSERT 3" and wire.sent[5].sql == "INSERT 4" and database:waiting() == 0)
wire.down = true
database:write("LATER")
database:update()
now = now + 5
database:update()
assert(database:waiting() == 1)
wire.down = false
now = now + 1.1
database:update()
assert(database:waiting() == 0)
clock.now, io.stderr = real, stderr
assert(not pcall(Database.new(link({"offline"})).read, Database.new(link({"offline"})), "SELECT 1"))

local address = net.database and os.getenv("RPC_TEST_DATABASE")
if not address then return print("PostgreSQL not tested, set RPC_TEST_DATABASE") end

-- Every connection works inside a schema of its own, so the test never touches other tables.
local function connect()
    return Database.new(net.database(address .. " options=-csearch_path=roleplaycity_test"))
end

local setup = connect()
setup:read("SET client_min_messages TO warning; DROP SCHEMA IF EXISTS roleplaycity_test CASCADE; "
    .. "CREATE SCHEMA roleplaycity_test")

local function start()
    local connection = connect()
    connection:migrate(Schema)
    local sent = {}
    local board = Board.new(function(id, message) sent[#sent + 1] = {id, message} end, connection)
    return connection, Directory.new(connection), board, sent
end

local database, directory, board = start()
local history, consent = History.new(database), Consent.new(database)
local quiet = function() end
local profile = Profile.new(quiet, database)
assert(not consent:has("Mira"))
local mira = {id = 1, name = "Mira", characterName = "Mira Möwe"}
local emil = {id = 2, name = "Emil"}
for _, player in ipairs({mira, emil}) do
    player.phone = directory:claim(player)
    player.number = player.phone.number
end
directory:keep(mira.phone, emil.number, "Emil's \"Kutter\" \\ $1", false)
directory:keep(mira.phone, "123456", "Unbekannt", true)
directory:keep(mira.phone, emil.number, "Emil", false)
directory:keep(emil.phone, mira.number, "Mira", false)
local players = {mira, emil}
assert(not board:write(mira, players, 0, "news", "Möwen am Kai; DROP TABLE posts; --"))
assert(not board:write(emil, players, 0, "ads", "Boot abzugeben"))
board:like(emil, 1, true)
board:like(emil, 1, true)
for i = 1, History.most + 1 do history:keep(emil.number, mira.number, false, i % 2 == 0, i) end
history:keep(mira.number, emil.number, true, false, -1)
consent:keep("Mira")
profile:keep(mira, "Mi")
profile:keep(mira, "")
profile:keep(emil, "O'Emil \\ $1")
assert(database:flush(5) and database:waiting() == 0)

-- A new server run finds everything again.
local later, again, posts = start()
assert(again.figures["Mira:0"].number == mira.number and again.numbers[emil.number].figure == "Emil:0")
local book = again.numbers[mira.number]
local calls = History.new(later).lists
local names = Profile.new(quiet, later)
assert(not names:name(mira) and names:name(emil) == "O'Emil \\ $1")
assert(Consent.new(later):has("Mira") and not Consent.new(later):has("Emil"))
assert(#calls[emil.number] == History.most and calls[emil.number][1].seconds == 2 and calls[emil.number][1].missed)
assert(calls[mira.number][1].out and calls[mira.number][1].seconds == -1 and calls[mira.number][1].number == emil.number)
assert(book.count == 2 and book.contacts[emil.number].name == "Emil" and book.contacts["123456"].blocked)
assert(posts.lists.news[1].text == "Möwen am Kai; DROP TABLE posts; --" and posts.lists.news[1].count == 1)
assert(posts.lists.news[1].name == "Mira Möwe" and posts.lists.ads[1].number == emil.number and posts.serial == 2)
assert(math.abs(posts.lists.ads[1].at - clock.unix()) < 60)

-- A reset figure gets another number. Everything of the old one is gone for good.
emil.resetUsed = true
local fresh, retired = again:claim(emil)
assert(retired == emil.number and fresh.number ~= retired)
posts:purge(retired)
posts:delete(mira, 1)
assert(not next(posts.posts) and later:flush(5))
local last = connect()
local function count(from) return tonumber(last:read("SELECT count(*) FROM " .. from)[1][1]) end
assert(count("phones") == 2 and again.numbers[fresh.number].name == "Emil" and count("posts") == 0 and count("likes") == 0 and count("calls") == 1 and count("contacts") == 2)
assert(count("phone_profiles") == 1, "The name leaves together with the old number")

Files(last)
Garage(last)
Cars(last)
Jobs(last)
Police.keep(last)

-- A step that fails leaves no trace, and an older server still works with a newer database.
local steps = {unpack(Schema)}
steps[#steps + 1] = "CREATE TABLE half (id integer); SELECT nonsense"
assert(not pcall(last.migrate, last, steps))
last = connect()
assert(last:read("SELECT to_regclass('half') IS NULL")[1][1] == "t" and count("schema_steps") == #Schema)
last:read("INSERT INTO schema_steps VALUES (99)")
last:migrate(Schema)
assert(count("phones") == 4)

-- An idle connection that the database closed comes back without losing the change.
local victim = connect()
local id = victim:read("SELECT pg_backend_pid()")[1][1]
last:read("SELECT pg_terminate_backend(" .. id .. ")")
victim:write("INSERT INTO phones (number, figure) VALUES ($1, $2) ON CONFLICT DO NOTHING", 777777, "Nora:0")
io.stderr = {write = function() end}
assert(victim:flush(5))
io.stderr = stderr
assert(count("phones WHERE figure = 'Nora:0'") == 1)
last:read("DROP SCHEMA roleplaycity_test CASCADE; CREATE SCHEMA roleplaycity_test")
Police.migrate(connect())
last:read("DROP SCHEMA roleplaycity_test CASCADE; CREATE SCHEMA roleplaycity_test")
Police.restart(connect)
last:read("DROP SCHEMA roleplaycity_test CASCADE; CREATE SCHEMA roleplaycity_test")
Arrest(connect)
last:read("DROP SCHEMA roleplaycity_test CASCADE; CREATE SCHEMA roleplaycity_test")
Handover(connect)
last:read("DROP SCHEMA roleplaycity_test CASCADE; CREATE SCHEMA roleplaycity_test")
Robbery(connect)
last:read("DROP SCHEMA roleplaycity_test CASCADE; CREATE SCHEMA roleplaycity_test")
Towing(connect)
last:read("DROP SCHEMA roleplaycity_test CASCADE; CREATE SCHEMA roleplaycity_test")
Messages(connect)
last:read("DROP SCHEMA roleplaycity_test CASCADE; CREATE SCHEMA roleplaycity_test")
Mail(connect)
last:read("DROP SCHEMA roleplaycity_test CASCADE; CREATE SCHEMA roleplaycity_test")
Numbers(connect)
last:read("DROP SCHEMA roleplaycity_test CASCADE; CREATE SCHEMA roleplaycity_test")
Homes(connect)
last:read("DROP SCHEMA roleplaycity_test CASCADE; CREATE SCHEMA roleplaycity_test")
Creations(connect)
last:read("DROP SCHEMA roleplaycity_test CASCADE; CREATE SCHEMA roleplaycity_test")
Payphone(connect)
last:read("DROP SCHEMA roleplaycity_test CASCADE; CREATE SCHEMA roleplaycity_test")
Memberships(connect)
last:read("DROP SCHEMA roleplaycity_test CASCADE; CREATE SCHEMA roleplaycity_test")
Business(connect)
last:read("DROP SCHEMA roleplaycity_test CASCADE; CREATE SCHEMA roleplaycity_test")
Reset(connect)
last:read("DROP SCHEMA roleplaycity_test CASCADE; CREATE SCHEMA roleplaycity_test")
Sales.migrate(connect())
last:read("DROP SCHEMA roleplaycity_test CASCADE; CREATE SCHEMA roleplaycity_test")
Sales.crash(function()
    local database = connect()
    database:migrate(Schema)
    return database
end)
local function clear()
    last:read("DROP SCHEMA roleplaycity_test CASCADE; CREATE SCHEMA roleplaycity_test")
end
clear()
Fate(connect)
clear()
Economy(connect, clear)
last:read("DROP SCHEMA roleplaycity_test CASCADE")
print("PostgreSQL: restart, contacts, profiles, messages, mail, numbers, posts, files, workshop, jobs, memberships, police, car sales, flats, deaths, economy, created goods, reset, migration and lost connection passed")
