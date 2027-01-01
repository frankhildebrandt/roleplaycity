local Client = require("engine.client")
local CrashReport = require("engine.client.crash_report")
local Game = require("games.linden")
local world = require("engine.simulation").new(Game).world

local function swap(owner, field, value)
    local previous = owner[field]
    owner[field] = value
    return function() owner[field] = previous end
end

-- Run a client that fails in the given way, with the disk replaced by a table.
local function crash(disk, fail, hidden)
    local players = {[3] = Game.spawn(3, "U_private"), [4] = Game.spawn(4, "U_other")}
    players[3].x, players[3].z = 831, 12746
    local client = {game = Game, world = world, session = {id = 3, players = players, profile = {characterName = "Jule Weiß-Müller"}},
                    connect = function() end, poll = fail}
    local restore = {
        swap(Client, "new", function() return client end), swap(window, "closing", function() return false end),
        swap(storage, "read", function(key) return disk[key] end),
        swap(storage, "write", function(key, text)
            assert(#text <= 4096 and key:match("^[a-z0-9-]+$"))
            if disk.broken then error("disk") end
            disk[key] = text
            return true
        end),
    }
    local ok, err = pcall(Client.run, {name = "U_private", host = "127.0.0.1", port = 9, hidden = hidden})
    for _, undo in ipairs(restore) do undo() end
    assert(not ok)
    return err
end

local function compare() return 22 <= ("x"):rep(1) end

-- The report names the error, the line, the version and the place. The launcher still finds the traceback on stderr.
local function written()
    local disk = {}
    local err = crash(disk, compare)
    local report = assert(disk["crash-1"], "A crash leaves no report")
    for _, text in ipairs({"^%d+%-%d%d%-%d%d %d%d:%d%d:%d%d UTC\n", "\nVersion: local, protocol %d+, ", "\nPlace: [^\n]+ %(831%.0 / 12746%.0, floor 0%)\n",
                           "tests/crash_report%.lua:%d+: attempt to compare", "\nstack traceback:\n.*engine/client/init%.lua:%d+"}) do
        assert(report:find(text), text .. "\n" .. report)
    end
    assert(err:find("attempt to compare", 1, true) and err:find("\nstack traceback:\n", 1, true))
end

local function private()
    local disk = {}
    local secrets = {"Jule Weiß-Müller", "U_private", "U_other", "Hallo zusammen", "127.0.0.1", "Frank Muster", "0123456789abcdef0123456789abcdef"}
    crash(disk, function()
        error('Jule Weiß-Müller and U_other said "Hallo zusammen" to U_private at 127.0.0.1 with 0123456789abcdef0123456789abcdef in '
            .. "/Users/Frank Muster/Library/x and C:\\Users\\Frank Muster\\x")
    end)
    for _, secret in ipairs(secrets) do assert(not disk["crash-1"]:find(secret, 1, true), secret) end
    assert(disk["crash-1"]:find("/Users/…/Library/x", 1, true))
end

-- Three files at most, each new report in place of the oldest. Neither a full disk nor an automated client matters.
local function bounded()
    local disk = {["crash-1"] = "2026-03-01 UTC\n", ["crash-2"] = "2026-01-01 UTC\n", ["crash-3"] = "2026-02-01 UTC\n"}
    crash(disk, function() error(("x"):rep(9000)) end)
    assert(disk["crash-1"] == "2026-03-01 UTC\n" and #disk["crash-2"] > 1000 and disk["crash-3"] == "2026-02-01 UTC\n" and not disk["crash-4"])
    assert(crash({broken = true}, compare):find("attempt to compare", 1, true))
    disk = {}
    crash(disk, compare, true)
    assert(not next(disk))
end

local function version()
    local path = os.tmpname()
    local file = assert(io.open(path, "wb"))
    assert(file:write('{"payload":"eyJwbGF0Zm9ybSI6ImRhcndpbi1hcm02NCIsInJldmlzaW9uIjoiMDEyMzQ1Njc4OWFiY2RlZjAxMjM0NTY3ODlhYmNkZWYwMTIzNDU2NyIsInNlcXVlbmNlIjoxfQ=="}'))
    file:close()
    assert(CrashReport.revision(path) == "0123456789abcdef0123456789abcdef01234567")
    assert(os.remove(path) and CrashReport.revision(path) == "local")
end

written()
private()
bounded()
version()
