-- The end of a figure and the one that comes after it. `player.dead` names the cause and the time. Such a figure never
-- plays again: its record is put aside, and the account goes on with a new figure that inherits nothing.
local Economy = require("games.linden.economy.record")
local Lineage = require("games.linden.character.lineage")
local Succession = {causes = {consent = true, wound = true}}

function Succession.encode(player)
    local dead = player.dead
    return dead and ("%s %.0f"):format(dead.cause, dead.at) or nil
end

-- The dead lie where they died.
function Succession.decode(player, text)
    local cause, at = text:match("^(%a+) (%d+)$")
    if not Succession.causes[cause] or #at > 12 or not player.created or player.economy.rest == 0 then return false end
    player.dead = {cause = cause, at = tonumber(at)}
    return true
end

-- The label under which the record of a dead figure is put aside, or nothing for the living.
function Succession.label(record)
    local at = record:match("\n@dead %a+ (%d+)\n")
    return at and "dead-" .. at
end

-- Turn somebody who has just been spawned into the next figure of the account. Number, money, things, cars, job and
-- tattoos stay behind. Only the count of bookings goes on, because it tells for an account whether a sale was paid.
-- `player.former` is whom this figure follows, until the server has settled what remains.
function Succession.follow(player, former)
    Lineage.follow(player, former)
    player.economy.revision = Economy.next(former.economy)
    player.created, player.former = false, former
end

return Succession
