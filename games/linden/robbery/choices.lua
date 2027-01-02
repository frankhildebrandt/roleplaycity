-- The rows of the menu for everybody without the rights of the police: what is possible with somebody who cannot or does
-- not want to resist, and what the person in such a scene can do. The server checks everything again.
local Carried = require("games.linden.economy.carried")
local Goods = require("games.linden.economy.goods")
local Own = require("games.linden.jobs.own")
local People = require("games.linden.trade.people")
local Raid = require("games.linden.robbery.inbox")
local Reach = require("games.linden.aid.reach")
local Surrender = require("games.linden.robbery.surrender")
local Ties = require("games.linden.robbery.ties")
local found = require("games.linden.police.found")
local Choices = {}

-- How one sees somebody who can be tied or searched, or nothing for everybody else.
function Choices.sight(state)
    if state.ragdoll then return "Bewusstlose Person" end
    if state.tie then return "Gefesselte Person" end
    if Surrender.is(state) then return "Person ergibt sich" end
end

-- Whether there is anything to do with somebody else here. The police has its own ways.
function Choices.open(view, person)
    local state = person.state
    return not Own.may(view, "arrest") and Reach.free(view.me) and not (state.car or state.bed or state.depth)
        and Choices.sight(state) ~= nil
end

-- The person somebody means among those in reach: a bystander who stands closer does not hide the one in the scene.
function Choices.first(view, people)
    for _, other in ipairs(people) do if Choices.open(view, other) then return other end end
end

-- Only what is carried can tie somebody up.
local function ties(list, view, id)
    local belongings = view.inbox.economy and view.inbox.economy.state
    for kind, good in ipairs(belongings and Ties.goods or {}) do
        local count = Carried.count(belongings, good)
        if count > 0 then
            list[#list + 1] = {text = "Fesseln mit " .. Goods[good].name, note = count .. " dabei", app = "raid",
                               send = ("tie %d %d"):format(id, kind)}
        end
    end
end

-- The name of a saved contact. Strangers have none.
function Choices.name(view, person)
    return (People.call(view.inbox, view.me, person))
end

function Choices.person(list, view, person)
    if not Choices.open(view, person) then return end
    local state, id = person.state, person.id
    if not state.cuffs then ties(list, view, id) end
    local _, bags = view.inbox.police:about(id)
    if bags then list[#list + 1] = {text = "Sachen nehmen", page = "loot"} end
    list[#list + 1] = {text = bags and "Nochmals durchsuchen" or "Durchsuchen", app = "raid", send = "search " .. id,
                       page = "loot"}
    if state.tie then list[#list + 1] = {text = "Fesseln lösen", send = "cut " .. id, app = "raid"} end
end

-- What the person in the scene can do. Both end the menu, so the screen is free for what happens next.
function Choices.own(list, view)
    local state = view.me.state
    if not Raid.concerns(view.inbox, state) then return end
    local plight = state.tie and "Du bist gefesselt" or Surrender.is(state) and "Du ergibst dich" or "Überfall"
    list[#list + 1] = {text = plight, caption = true}
    list[#list + 1] = {text = "Stopp, Szene beenden", send = "stop", app = "raid", close = true, urgent = true}
    if state.tie and not state.car then
        list[#list + 1] = {text = "Fesseln lösen (30 s)", send = "loose", app = "raid", close = true}
    end
end

-- What the person carries. Choosing a row takes it.
function Choices.loot(view, person)
    local _, bags = view.inbox.police:about(person.id)
    return found(bags, "Enter nimmt an dich", "take " .. person.id, "raid")
end

return Choices
