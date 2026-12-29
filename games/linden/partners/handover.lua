local Bags = require("games.linden.economy.bags")
local Goods = require("games.linden.economy.goods")
local Record = require("games.linden.economy.record")
local Economy = require("games.linden.economy.service")
local Handover = {}

-- A specific revision and carried stack identify the single article being offered.
function Handover.check(sim, pair)
    if not sim.profiles or not pair.from.created or not pair.to.created or pair.from.name == pair.to.name then
        return "unavailable"
    end
    local source, bag = pair.from.economy, pair.bag
    if bag ~= "pocket" and bag ~= "pack" or not Goods[pair.action] then return "invalid" end
    if tostring(source.revision) ~= pair.revision or not source[bag] or not source[bag][pair.action] then
        return "changed"
    end
end

-- Check capacity only after consent. Rebuild both drafts from the live records at hand contact.
function Handover.try(sim, pair, commit)
    local reason = Handover.check(sim, pair)
    if reason then return reason end
    local target = Record.decode(Record.encode(pair.to.economy))
    if not target then return "error" end
    if not Bags.stow(target, pair.action) then return "full" end
    if not commit then return end
    local source = Record.decode(Record.encode(pair.from.economy))
    if not source then return "error" end
    Bags.take(source[pair.bag], pair.action)
    if not Economy.commit(sim, pair.from, source, pair.to, target) then return "error" end
end

return Handover
