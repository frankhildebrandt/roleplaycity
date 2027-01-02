-- The mailbox as the phone knows it: the own address, new mails and the answers to what a page asked for.
local Address = require("games.linden.social.mail.address")
local Wire = require("games.linden.records.wire")
local Mail = {}

Mail.reasons = {
    taken = "Diese Adresse ist schon vergeben", invalid = "Eingabe ungültig", gone = "Die Mail gibt es nicht mehr",
    unknown = "Diese Adresse nimmt keine Post an", blocked = "Du hast diese Adresse blockiert",
    self = "Das ist deine eigene Adresse", pause = "Zwischen zwei Mails liegen 20 Sekunden", wait = "Bitte kurz warten",
    storage = "Der Server kann gerade nichts speichern", cuffed = "Mit Handschellen geht das nicht",
}

-- Without an address yet the server sends a dash. `pending` is the draft on its way. A server that refuses a mail does so
-- within five seconds, after ten there will be no answer.
Mail.patience = 10

function Mail.new()
    return {answers = {}, unread = 0}
end

local pages = {}

function pages.list(lines)
    local list = {}
    for _, line in ipairs(lines) do
        local id, unread, address, age, subject = unpack(Wire.split(line, "\t"))
        if subject then
            list[#list + 1] = {id = tonumber(id), unread = unread == "1", address = address, subject = subject,
                               at = clock.now() - tonumber(age)}
        end
    end
    return list
end

function pages.open(lines)
    local out, blocked, address, age, subject = unpack(Wire.split(lines[1] or "", "\t"))
    if not subject then return {gone = true} end
    return {out = out == "1", blocked = blocked == "1", address = address, at = clock.now() - tonumber(age),
            subject = subject, body = table.concat(lines, "\n", 2)}
end

function pages.blocks(lines)
    return lines[1] ~= "" and lines or {}
end

local actions = {}

function actions.account(mail, detail)
    local address, unread = detail:match("^(%S+) (%d+)$")
    if not address then return end
    mail.address, mail.unread, mail.answers = address ~= "-" and address, tonumber(unread), {}
end

function actions.answer(mail, detail)
    local place, text = detail:match("^([^\n]+)\n(.*)$")
    local page = place and pages[place:match("^%l+")]
    if page then mail.answers[place] = page(Wire.split(text, "\n")) end
end

function actions.new(_, detail, inbox)
    local address, subject = detail:match("^(%S+)\t(.+)$")
    if address then inbox:notify(address .. Address.domain, subject, "mail") end
end

-- The draft itself belongs to the phone, which drops it now.
function actions.sent(mail, _, inbox)
    if mail.pending then mail.pending.sent = true end
    mail.pending = nil
    inbox:notify("Packet Row", "Mail gesendet", "mail")
end

local function complain(inbox, text)
    inbox:notify("Packet Row", text, "mail")
    inbox.alert.failed = true
end

-- A page that came too early asks again by itself, everything else needs an explanation. The draft stays.
function actions.refused(mail, detail, inbox)
    local verb, reason = detail:match("^(%l*) (%l+)$")
    if pages[verb] and reason == "wait" then return end
    if verb == "send" then mail.pending = nil end
    complain(inbox, Mail.reasons[reason] or Mail.reasons.invalid)
end

function Mail.expire(inbox)
    local draft = inbox.mail.pending
    if not draft or clock.now() - draft.at < Mail.patience then return end
    inbox.mail.pending = nil
    complain(inbox, "Keine Antwort vom Server")
end

Mail.actions = {}

function Mail.actions.mail(inbox, detail)
    local verb, rest = detail:match("^(%l+) ?(.*)$")
    if actions[verb] then actions[verb](inbox.mail, rest, inbox) end
end

return Mail
