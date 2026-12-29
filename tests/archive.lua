local Archive = require("engine.archive")
local Codec = require("engine.archive.codec")
local Game = require("games.linden")
local Profiles = require("engine.profiles")
local Simulation = require("engine.simulation")
local identity = require("games.linden.life.identity")

local binary = ("Möwenhof\0{}:1;\n"):rep(1000)
local sample = {name = binary, signed = -0.5, codes = {[0] = false, ["3"] = true}}
local packet = assert(Codec.encode(sample, 32768))
local copy = assert(Codec.decode(packet, #packet))
assert(copy.codes[0] == false and copy.codes["3"] and copy.signed == -0.5 and copy.name == binary)
assert(not Codec.encode(sample, #packet-1) and not Codec.decode(packet, #packet-1))
assert(not Codec.decode(packet .. "x", #packet+1))
assert(not Codec.decode("RPC1\n{1:ay1:ax}", 128))
assert(not Codec.decode("RPC1\n{1:a10:test}", 128))
assert(not Codec.encode({math.huge}, 128))
assert(not Codec.encode({print}, 128))
sample.back = sample
assert(not Codec.encode(sample, 32768))
sample.back = nil

local function setup(store)
    local sim = Simulation.new(Game, store)
    local a, b = assert(sim:join(1, "Nora")), assert(sim:join(2, "nora"))
    assert(identity(a) ~= identity(b) and identity(a) ~= identity({name = "Nora", resetUsed = true}))
    local archive = Archive.new(sim, "test")
    return sim, a, b, archive
end

local function payment(store)
    local sim, a, b, archive = setup(store)
    assert(not archive:write({["../bad"] = sample}))
    assert(not archive:write({id = {body = ("x"):rep(1024*1024)}}))
    assert(not archive:write({k = sample}, {a, a}))
    assert(not archive:get("k"))
    a.economy.bank, b.economy.bank = 401, 602
    assert(archive:write({k = sample, K = {owner = identity(b)}}, {a, b}))
    local first = assert(archive:get("k"))
    first.name = nil
    assert(archive:get("k").name == binary and archive:get("K").owner == identity(b))
    assert(not Archive.new(sim, "other"):get("k"))
    local saved = sim.profiles.saved
    assert(saved[a.name] == store:read(a.name) and saved[b.name] == store:read(b.name))
    sim:leave(1)
    assert(not archive:write({k = {}}, {a}))
    local _, x, y, after = setup(store)
    assert(x.economy.bank == 401 and y.economy.bank == 602 and after:get("k").name == binary)
end

payment(Profiles.temporary(2))
local dir = os.tmpname()
os.remove(dir)
assert(os.ensureDirectory(dir))
local store = Profiles.new(dir)
payment(store)
local sim, a, b, archive = setup(store)
local rename = os.replace
local journal = dir .. "/profile-pair.txn"
local fail = journal
os.replace = function(from, to)
    if to == fail then return false end
    return rename(from, to)
end
a.economy.bank, b.economy.bank = 400, 603
assert(not archive:write({k = {exchanged = true}}, {a, b}))
assert(archive:get("k").name == binary and sim.profiles.saved[a.name] == store:read(a.name))

-- A crash after the commit marker cannot leave the ledger separated from the account.
fail = store:path(b.name)
assert(archive:write({k = {exchanged = true}}, {a, b}))
assert(not store:write("Nora", "partial"))
local value, err = archive:get("k")
assert(not value and err)
os.replace = rename
local _, x, y, recovered = setup(Profiles.new(dir))
assert(x.economy.bank == 400 and y.economy.bank == 603 and recovered:get("k").exchanged)
local old = assert(io.open(journal, "wb"))
assert(old:write("pair1 Nora 3 nora 4\nolddata") and old:close())
local reopened = Profiles.new(dir)
assert(reopened:read("Nora") == "old" and reopened:read("nora") == "data")
assert(os.remove(store:path("Nora")) and os.remove(store:path("nora")))
for _, id in ipairs({"6b", "4b"}) do assert(os.remove(dir .. "/world-test-" .. id .. ".dat")) end
os.remove(dir)
print("PASS bounded binary data, generation, account and world journal recovery")
