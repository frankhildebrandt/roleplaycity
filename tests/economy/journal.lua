local Profiles = require("engine.profiles")
local directory = os.tmpname()
os.remove(directory)
assert(os.ensureDirectory(directory))
local store = Profiles.new(directory)
local journal = directory .. "/profile-pair.txn"
local left, right = "Nora", "nora"

assert(store:write(left, "L") and store:write(right, "R"))
assert(not store:writePair(left, "L2", left, "R2"))
assert(not store:writePair(left, "", right, "R2"))
assert(not store:writePair(left, "L2", right, ("x"):rep(Profiles.limit + 1)))
assert(not store:writePair("../x", "L2", right, "R2"))

-- Failure before publication leaves the old pair. Failure between profile replacements is recoverable.
local replace = os.replace
local fail = journal
os.replace = function(from, to)
    if to == fail then return false end
    return replace(from, to)
end
assert(not store:writePair(left, "L2", right, "R2"))
assert(store:read(left) == "L" and store:read(right) == "R")
fail = store:path(right)
local first, second = ("a\n"):rep(Profiles.limit / 2), ("b\n"):rep(Profiles.limit / 2)
assert(store:writePair(left, first, right, second))
assert(not store:write(left, "partial") and not store:writePair(left, "L3", right, "R3"))
local record, err = Profiles.new(directory):read(left)
assert(not record and err)
os.replace = replace
store = Profiles.new(directory)
assert(store:read(right) == second and store:read(left) == first)
assert(store:write(left, "L3") and Profiles.new(directory):read(left) == "L3")

-- The transferred money must not reappear after a crash between both replacements and cleanup.
local remove = os.remove
os.remove = function(path)
    if path == journal then return false end
    return remove(path)
end
assert(store:writePair(left, "L4", right, "R4"))
assert(not store:write(left, "L5"))
os.remove = remove
store = Profiles.new(directory)
assert(store:read(left) == "L4" and store:read(right) == "R4")

-- Refuse a damaged record instead of handing out two new characters.
for _, bad in ipairs({"", "pair1 Nora 1 nora 2\nX", "pair1 Nora 1 Nora 1\nXY",
                      "pair1 ../x 1 nora 1\nXY", ("x"):rep(8192)}) do
    local file = assert(io.open(journal, "wb"))
    assert(file:write(bad) and file:close())
    store = Profiles.new(directory)
    record, err = store:read(left)
    assert(not record and err and not store:write(left, "L5"))
end
assert(os.remove(journal))
assert(store:read(left) == "L4" and store:read(right) == "R4")
assert(os.remove(store:path(left)) and os.remove(store:path(right)))
os.remove(directory)
