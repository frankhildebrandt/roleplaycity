-- What the server tells about public telephones: why a call did not work, where a caller stands and whether the own
-- number can be reached from there.
local Money = require("games.linden.economy.money")
local Notices = require("games.linden.social.notices")
local Terms = require("games.linden.payphone.terms")
local Inbox = {actions = {}, patience = 4}

local reasons = {
    far = "Geh näher an das Telefon.", taken = "Hier telefoniert schon jemand.", busy = "Der Anschluss ist besetzt.",
    offline = "Unter dieser Nummer ist niemand erreichbar.", invalid = "Diese Nummer gibt es nicht.",
}

-- Keep a short text for whoever stands at the telephone.
function Inbox.say(inbox, text)
    inbox.payphone = {text = text, at = clock.now()}
end

-- The text, as long as it is fresh.
function Inbox.said(inbox)
    local said = inbox.payphone
    return said and clock.now() - said.at < Inbox.patience and said.text or nil
end

local actions = {}

function actions.refused(inbox, reason)
    if reason == "storage" then return inbox:notify("Telefon", Notices.reasons.storage, "calls") end
    if reason == "coins" then return Inbox.say(inbox, "Dafür brauchst du " .. Money.format(Terms.price) .. " in bar.") end
    Inbox.say(inbox, reasons[reason] or Notices.reasons[reason] or "Das geht gerade nicht.")
end

function actions.allow(inbox, on) inbox.boothless = on == "0" end

-- Only whoever answers a hotline hears about the place.
function actions.spot(inbox, detail)
    local key, x, z, name = detail:match("^(%d+) (%-?%d+) (%-?%d+) (.+)$")
    if not key or not inbox.call or inbox.call.key ~= key then return end
    inbox.call.spot = {x = tonumber(x), z = tonumber(z), name = name}
    inbox:notify(Terms.name, name, "calls")
end

function Inbox.actions.booth(inbox, detail)
    local verb, rest = detail:match("^(%l+) (.+)$")
    if actions[verb] then actions[verb](inbox, rest) end
end

return Inbox
