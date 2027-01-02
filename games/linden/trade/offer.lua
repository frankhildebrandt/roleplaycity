-- How a trade begins and how somebody gets slipped a thing, from the menu of a carried thing or from the button next to the
-- bags. With several people around a second menu asks who is meant.
local Carried = require("games.linden.economy.carried")
local follow = require("games.linden.economy.ui.follow")
local remark = require("games.linden.trade.remark")
local units = require("games.linden.economy.ui.units")
local visible = require("games.linden.slip.visible")
local Offer = {}

-- Whether anybody of these people is still in reach. "list" names the field of the screen with everybody who is right now.
local function stays(ui, list, people)
    return function()
        for _, person in ipairs(people) do
            for _, other in ipairs(ui[list] or {}) do
                if other.id == person.id and other.who == person.who then return true end
            end
        end
        return false
    end
end

-- The server only hears a number, and somebody else may have it by now.
local function turn(ui, person, act)
    local other = ui.players[person.id]
    if not other or other.name ~= person.who then return remark(ui.inbox, "Die Person ist nicht mehr da.") end
    act(person.id)
end

-- "people" are those the menu opened with. The server refuses whoever stands too far away since then, and nobody takes the
-- place of whoever has gone.
local function choose(ui, people, id, caption, act, valid)
    if #people == 1 then return turn(ui, people[1], act) end
    local choices = {}
    for i, person in ipairs(people) do
        choices[i] = {name = person.name, action = function() turn(ui, person, act) end}
    end
    follow(ui, id, caption, choices, valid)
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
    end, stays(ui, "partners", people))
end

-- The server gets the article and the number on the screen, because both may have changed without a word.
local function slip(ui, people, r)
    local valid = stays(ui, "targets", people)
    local function send(count)
        choose(ui, people, r.id, "Wem zustecken?", function(id)
            ui:tell(("slip %d %s %d %d %s"):format(id, r.kind, r.slot, count, r.id))
        end, valid)
    end
    if r.count == 1 then return send(1) end
    follow(ui, r.id, "Wie viel zustecken?", units(r.count, send), valid)
end

-- Nobody slips what everybody sees.
local function hidden(ui, r)
    local bag = not r.key and Carried.container(ui.state, r.kind)
    return bag and not visible(ui.state, bag, r.id, ui.drawn)
end

function Offer.entries(ui, r, add)
    local partners, targets = ui.partners, ui.targets
    if Offer.open(ui) then add("Handeln ...", function() Offer.ask(ui, partners, r) end) end
    if targets and #targets > 0 and hidden(ui, r) then add("Zustecken ...", function() slip(ui, targets, r) end) end
end

return Offer
