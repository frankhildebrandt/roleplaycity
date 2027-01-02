-- The number of a figure after a reset, after a death, and after both in either order.
local Lineage = require("games.linden.character.lineage")

local function check(player, figure, replaced, text)
    assert(Lineage.figure(player) == figure, Lineage.figure(player))
    assert(Lineage.replaced(player) == replaced, tostring(Lineage.replaced(player)))
    assert(Lineage.encode(player) == text, tostring(Lineage.encode(player)))
    local copy = {name = player.name, resetUsed = player.resetUsed}
    assert(not text or Lineage.decode(copy, text))
    assert(Lineage.figure(copy) == figure and Lineage.replaced(copy) == replaced)
    local fresh = {name = player.name}
    Lineage.keep(fresh, player)
    assert(Lineage.figure(fresh) == figure and Lineage.replaced(fresh) == replaced)
end

local function step(verb, player)
    local fresh = {name = player.name}
    Lineage[verb](fresh, player)
    return fresh
end

-- Figures from before need no number of their own.
local first = {name = "Jule"}
check(first, "Jule:0", nil, nil)
check(step("reset", first), "Jule:1", "Jule:0", nil)

-- A death never replaces anybody, and the reset stays what it was.
local second = step("follow", first)
assert(not second.resetUsed)
check(second, "Jule:1", nil, "1")
local third = step("reset", second)
assert(third.resetUsed)
check(third, "Jule:2", "Jule:1", "2 over")
check(step("follow", third), "Jule:3", nil, "3")
assert(table.concat(Lineage.past(third), " ") == "Jule:0" and table.concat(Lineage.past(second), " ") == "Jule:0")
assert(#Lineage.past(first) == 0 and #Lineage.past(step("reset", first)) == 0)
local after = step("follow", step("reset", first))
assert(after.resetUsed)
check(after, "Jule:2", nil, "2")

for _, text in ipairs({"0", "-1", "x", "", "01", "1234567"}) do assert(not Lineage.decode({}, text), text) end
