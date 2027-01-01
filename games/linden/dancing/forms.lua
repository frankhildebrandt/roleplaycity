local Emotes = require("games.linden.character.animation.emotes")
local Links = require("games.linden.character.animation.dances").links

-- Every dance belongs to a form: "open" upright with free arms, "low" in the knees, "high" with both arms up, "hold"
-- in the hold of a couple, "pole" at the pole. Dances of the same form follow each other directly. Between two forms the
-- links fill in, as short moves that play once.
local Forms = {accents = {}}
local ways = {}

for _, link in ipairs(Links) do
    if link.from == "any" then
        Forms.accents[#Forms.accents + 1] = link.id
    else
        ways[link.from] = ways[link.from] or {}
        ways[link.from][#ways[link.from] + 1] = link
    end
end

-- Search outwards from the first form, so the shortest way is found first.
local function search(from, to)
    local queue, seen = {{form = from}}, {[from] = true}
    for _, stop in ipairs(queue) do
        if stop.form == to then return stop end
        for _, link in ipairs(ways[stop.form] or {}) do
            if not seen[link.to] then
                seen[link.to] = true
                queue[#queue + 1] = {form = link.to, link = link, before = stop}
            end
        end
    end
end

-- The IDs of the links that lead from one form to another, none if they are the same or nothing connects them.
function Forms.route(from, to)
    local ids, stop = {}, search(from, to)
    while stop and stop.link do
        table.insert(ids, 1, stop.link.id)
        stop = stop.before
    end
    return ids
end

-- The form somebody has reached after a move. An accent leads back to the one before.
function Forms.after(id, before)
    local form = Emotes[id].form
    return form == "any" and (before and Emotes[before].form or "open") or form
end

return Forms
