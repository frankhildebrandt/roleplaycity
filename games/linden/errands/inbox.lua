-- What the server told about deliveries: the recipients of the parcels somebody carries and what hangs on the board.
local Goals = require("games.linden.errands.goals")
local Money = require("games.linden.economy.money")
local Actions = require("games.linden.economy.actions")
local Errands = {actions = {}, title = "Bulkhead Freight"}
Errands.__index = Errands

Errands.reasons = {
    far = "Dafür musst du am Brett stehen.",
    quota = "Mehr Pakete gibt es für dich gerade nicht.",
    closed = "Dort ist gerade abgeschlossen.",
    hands = "Mach eine Hand frei oder nimm einen Rucksack.",
    busy = "Das geht gerade nicht.",
    recipient = "Hier wartet niemand auf dein Paket.",
    missing = "Du hast kein Paket dabei.",
    limit = "Schaffe erst Platz in deinem Geldbeutel.",
    travel = "Leg es ab oder gib es am Brett zurück.",
    gone = "Das hängt hier nicht mehr. Wähle ein anderes.",
    wait = "Bitte kurz warten.", cuffed = "Mit Handschellen geht das nicht.",
    error = "Das hat nicht geklappt. Versuch es noch einmal.", invalid = "Das geht gerade nicht.",
}

-- A refusal away from the board names its reason first and then the way out.
Errands.titles = {travel = "Mit Paket zu Fuß oder im Auto"}

function Errands.new()
    return setmetatable({carried = {}, goals = {}, known = {}}, Errands)
end

-- The recipient somebody stands in front of with the parcel for them.
function Errands:at(world, me)
    if #self.goals == 0 or Actions.busy(me) then return end
    return Goals.at(world, me, self.goals)
end

-- The closest recipient, for the pin on the map.
function Errands:nearest(me)
    local best, distance
    for _, goal in ipairs(self.goals) do
        local d = (goal.x - me.x)^2 + (goal.z - me.z)^2
        if not best or d < distance then best, distance = goal, d end
    end
    return best
end

local actions = {}

-- "goals" names each recipient once, "carried" counts the parcels for them. "known" keeps the recipient of every parcel
-- somebody had in their hands, so they still tell them apart on the ground.
function actions.carry(errands, detail)
    errands.carried, errands.goals = {}, {}
    for id, key in detail:gmatch("(%l+):([%w_%-]+)") do
        local goal = Goals[id]
        if type(goal) == "table" then
            errands.known[key] = goal
            if not errands.carried[id] then errands.goals[#errands.goals + 1] = goal end
            errands.carried[id] = (errands.carried[id] or 0) + 1
        end
    end
end

function actions.offers(errands, detail)
    local left, names = detail:match("^(%d) (.*)$")
    if not left then return end
    local offers = {left = tonumber(left)}
    for id, crew in names:gmatch("(%l+)(%+?)") do
        if type(Goals[id]) == "table" then offers[#offers + 1] = {goal = Goals[id], crew = crew == "+"} end
    end
    errands.offers, errands.reply = offers, {}
end

function actions.taken(_, id, inbox)
    local goal = Goals[id]
    if type(goal) ~= "table" then return end
    inbox:notify(Errands.title, "Paket für " .. goal.name, "map")
end

function actions.paid(_, detail, inbox)
    local id, count, cents = detail:match("^(%l+) (%d+) (%d+)$")
    local goal, amount = Goals[id], Money.read(cents)
    if type(goal) ~= "table" or not amount then return end
    local what = count == "1" and "Paket übergeben" or count .. " Pakete übergeben"
    inbox:notify(what, Money.format(amount) .. " bar von " .. goal.name, "home")
end

function actions.void(_, count, inbox)
    inbox:notify(Errands.title, (count == "1" and "Dein Paket ist" or "Deine Pakete sind") .. " zurück im Lager", "home")
end

function actions.coming(_, id, inbox)
    if type(Goals[id]) == "table" then inbox:notify(Errands.title, "Ein Paket ist auf dem Weg zu euch", "jobs") end
end

function actions.invite(_, _, inbox)
    inbox:notify("Arbeit bei " .. Errands.title, "Pakete austragen · Brett am Vorplatz", "map")
end

-- The board shows its own refusals. Anywhere else they come as a message.
function actions.refused(errands, reason, inbox)
    local text = Errands.reasons[reason] or Errands.reasons.invalid
    errands.reply = {reason = text}
    if clock.now() - (errands.seen or -1) >= 1 then inbox:notify(Errands.titles[reason] or Errands.title, text, "home") end
end

function Errands.actions.errand(inbox, detail)
    local verb, rest = detail:match("^(%l+) ?(.*)$")
    if actions[verb] then actions[verb](inbox.errands, rest, inbox) end
end

return Errands
