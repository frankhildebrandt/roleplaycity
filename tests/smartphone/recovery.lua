local Fixture = require("tests.smartphone.fixture")
local disk = require("tests.smartphone.storage").new()
local function restart()
    return Fixture.new({store = disk:open()})
end
local f = restart()
local a, one = f:join(1, "A", "Alma Nord")
local b, two = f:join(2, "B", "Ben West")
local first, second = a.number, b.number
local replace = os.replace
local journal = disk.path .. "/profile-pair.txn"

-- A failed journal publication leaves both address books unchanged, including on disk.
f:send(a, "offer 2")
os.replace = function(from, to)
    if to == journal then return false end
    return replace(from, to)
end
f:send(b, "agree " .. two.invite.number)
os.replace = replace
assert(not next(one.contacts) and not next(two.contacts))
f = restart()
a, one = f:join(2, "A")
b, two = f:join(1, "B")
assert(a.number == first and b.number == second and not next(one.contacts) and not next(two.contacts))

-- Interrupt the installation of a committed pair after exactly one file replacement.
local replacements = 0
os.replace = function(from, to)
    if to:find(disk.path .. "/world-phone-", 1, true) then
        replacements = replacements+1
        if replacements > 1 then return false end
    end
    return replace(from, to)
end
f:exchange(a, b)
assert(replacements == 2 and not f.store.clean)
f:send(b, "text " .. first .. " Nicht gespeichert")
assert(two.alert.failed and #one.contacts[second].history == 0)
os.replace = replace
f = restart()
b, two = f:join(2, "B")
a, one = f:join(1, "A")
assert(a.contacts[second] == b and b.contacts[first] == a and #two.contacts[first].history == 0)
f:send(a, "text " .. second .. " Wieder erreichbar")
assert(two.contacts[first].history[1].text == "Wieder erreichbar")
disk:close({"priv_A", "priv_B"})
