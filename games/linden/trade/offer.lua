-- How a trade begins and how somebody gets slipped a thing, from the menu of a carried thing or from the button next to the
-- bags. With several people around a second menu asks who is meant.
local follow = require("games.linden.economy.ui.follow")
local units = require("games.linden.economy.ui.units")
local Offer = {}

-- "people" are those the menu opened with. The server refuses whoever has gone since then, and nobody takes their place.
local function choose(ui, people, id, caption, act)
    if #people == 1 then return act(people[1].id) end
    local choices = {}
    for i, person in ipairs(people) do
        choices[i] = {name = person.name, action = function() act(person.id) end}
    end
    follow(ui, id, caption, choices)
end

local function free(ui)
    return not (ui.inbox and ui.inbox.trade)
end

-- Whether somebody stands close enough and no other request waits.
function Offer.open(ui)
    return free(ui) and ui.partners ~= nil and #ui.partners > 0
end

-- Ask for a trade. The chosen thing lies on the table with this person first, see trade/window.lua.
function Offer.ask(ui, people, r)
    choose(ui, people, r and r.id, "Mit wem handeln?", function(id)
        ui.inbox.bait = r and {peer = id, kind = r.kind, slot = r.slot, id = r.id}
        ui:tell("trade ask " .. id)
    end)
end

-- The server gets the number on the screen, because a stack may have grown without a word.
local function slip(ui, people, r)
    local function send(count)
        choose(ui, people, r.id, "Wem zustecken?", function(id)
            ui:tell(("slip %d %s %d %d"):format(id, r.kind, r.slot, count))
        end)
    end
    if r.count == 1 then return send(1) end
    follow(ui, r.id, "Wie viel zustecken?", units(r.count, send))
end

function Offer.entries(ui, r, add)
    local partners, targets = ui.partners, ui.targets
    if Offer.open(ui) then add("Handeln ...", function() Offer.ask(ui, partners, r) end) end
    if not r.key and targets and #targets > 0 then add("Zustecken ...", function() slip(ui, targets, r) end) end
end

return Offer
