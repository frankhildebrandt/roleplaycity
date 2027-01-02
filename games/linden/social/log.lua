-- Calls and what they leave behind: the running call, the list of past calls from the server and the note in the conversation.
local Phonebook = require("games.linden.social.phonebook")
local Notices = require("games.linden.social.notices")
local Booth = require("games.linden.payphone.inbox")
local Log = {most = 64}

-- The latest call comes first, older ones make room.
local function record(inbox, line)
    local number, out, missed, seconds, age = line:match("^(%d+) ([01]) ([01]) (%-?%d+) (%d+)$")
    if not number then return end
    seconds = tonumber(seconds)
    table.insert(inbox.calls, 1, {number = number, out = out == "1", missed = missed == "1",
        at = clock.now() - tonumber(age), seconds = seconds >= 0 and seconds or nil})
    inbox.calls[Log.most + 1] = nil
    return missed == "1"
end

local states = {}

local function ring(inbox, key, contact, slot, out)
    inbox.call = {key = key, contact = contact, slot = slot, state = out and "outgoing" or "incoming", out = out, at = clock.now()}
    if not out then inbox:notify(contact.name, "Ruft an", "call", contact.number) end
end

function states.incoming(inbox, key, contact, slot) ring(inbox, key, contact, slot, false) end
function states.outgoing(inbox, key, contact, slot) ring(inbox, key, contact, slot, true) end

function states.live(inbox, key)
    local call = inbox.call
    if not call or call.key ~= key then return end
    inbox.line, call.state, call.live, call.at = key, "live", true, clock.now()
    inbox.speaker, inbox.alert = call.slot, nil
end

local function change(field, value)
    return function(inbox, key)
        if inbox.line == key then inbox.call[field] = value end
    end
end

states.speaker, states.ear = change("speaker", true), change("speaker", false)
states.public, states.private = change("public", true), change("public", false)

Log.actions = {
    calls = function(inbox, detail)
        inbox.calls = {}
        for line in detail:gmatch("[^\n]+") do record(inbox, line) end
    end,
    called = function(inbox, detail)
        if record(inbox, detail) then inbox.missed = inbox.missed + 1 end
    end,
    call = function(inbox, detail)
        local key, number, slot, state, booth = detail:match("^(%d+) (%d+) (%d+) (%a+) ?(%a*)$")
        booth = booth == "booth"
        local contact = number and (Phonebook.find(inbox, number) or booth and {number = number, name = number})
        if not contact or not states[state] then return end
        states[state](inbox, key, contact, tonumber(slot))
        if booth and inbox.call then inbox.call.booth = true end
    end,
    ended = function(inbox, detail)
        local key, why = detail:match("^(%d+) (%a+)$")
        local call = inbox.call
        if not call or call.key ~= key then return end
        inbox.line, inbox.call, inbox.speaker = nil, nil, nil
        -- What happens at a booth stays there and does not show up in the own phone.
        if call.booth then return Booth.say(inbox, Notices.reasons[why] or Notices.reasons.ended) end
        local missed = call.state == "incoming" and why ~= "rejected"
        local status = missed and "Verpasster Anruf" or Notices.reasons[why] or Notices.reasons.ended
        if Phonebook.hotline(call.contact.number) then return inbox:notify(call.contact.name, status, "calls") end
        inbox:post(call.contact, {me = not missed, status = status})
        inbox:notify(call.contact.name, status, "thread", call.contact.number)
        Phonebook.touch(inbox, call.contact)
    end,
}

return Log
