local Cells = require("games.linden.ground.cells")
local Fixture = require("tests.economy.fixture")
local Game = require("games.linden")
local Ground = require("games.linden.ground")
local Profiles = require("engine.profiles")
local legacy = require("tests.legacy")
-- What the store keeps for an older server, and how it treats a damaged square.
local directory = os.tmpname()
os.remove(directory)
assert(os.ensureDirectory(directory))
local store = Profiles.new(directory)
local path = store:path("Nora") .. ".2027.01.2"

local function content(name)
    local file = io.open(name, "rb")
    if not file then return end
    local data = file:read("*a")
    file:close()
    return data
end
local function join()
    local f = Fixture.new(Profiles.new(directory))
    return f, f.sim:join(1, "Nora")
end

-- A figure of the current format needs no copy, neither new nor on its return.
local f = Fixture.new(Profiles.new(directory))
f:join(1, "Nora")
f.sim:leave(1)
assert(join() and not content(path))
local current = assert(store:read("Nora"))
assert(not Game.profile.former(current) and Game.profile.former(legacy(current, 5)) == "2027.01.2")

-- The record before bags became objects, in the layout of 2027.01.2.
local old, count = current:gsub(":B[^: ]*", ":10100000000:-:-", 1)
assert(count == 1 and Game.profile.former(old) == "2027.01.2")

-- Without a copy nobody gets in and the old record stays as it is.
assert(store:write("Nora", old))
local replace = os.replace
os.replace = function(from, to) return not to:find("%.2027%.01%.2$") and replace(from, to) end
local _, refused = join()
os.replace = replace
assert(not refused and store:read("Nora") == old and not content(path))

-- A crash between copy and first save leaves both readable. The next visit goes on from there.
os.replace = function(from, to)
    if to:find("%.txt$") then error("KILLED", 0) end
    return replace(from, to)
end
assert(not pcall(join))
os.replace = replace
assert(store:read("Nora") == old and content(path) == old)
local _, player = join()
assert(player and not Game.profile.former(store:read("Nora")) and content(path) == old)

-- The first copy stays, even if an old record with other content returns later.
assert(store:write("Nora", (old:gsub(":10100000000:", ":00100000000:", 1))))
_, player = join()
assert(player and content(path) == old)

-- What a power cut leaves of a copy is replaced: nothing, zeros, half a line or only some of the lines.
for _, rest in ipairs({"", ("\0"):rep(#old), old:sub(1, 40), old:match("^[^\n]*\n"), old:sub(1, -2)}) do
    assert(store:write("Nora", old))
    local file = assert(io.open(path, "wb"))
    file:write(rest)
    file:close()
    _, player = join()
    assert(player and content(path) == old, #rest)
end

-- A damaged square is read once, reported once and tried again after a while. Repaired, it opens by itself.
local name, now, reads, real = "@0:0", 100, 0, clock.now
assert(store:write(name, "ground1\nbroken\n"))
local watched = setmetatable({read = function(_, ...)
    reads = reads + 1
    return store:read(...)
end}, {__index = store})
local ground = Ground.new({store = watched})
clock.now = function() return now end
for _ = 1, 50 do assert(not ground:cell(0, 0)) end
assert(reads == 1)
now = now + Ground.patience - 1
assert(not ground:cell(0, 0) and reads == 1)
now = now + 1
assert(not ground:cell(0, 0) and not ground:cell(0, 0) and reads == 2)
assert(store:read(name) == "ground1\nbroken\n" and store:write(name, Cells.encode({})))
now = now + Ground.patience
assert(ground:cell(0, 0) and reads == 3)
clock.now = real
for _, file in ipairs({path, store:path("Nora"), store:path(name)}) do assert(os.remove(file)) end
os.remove(directory)
