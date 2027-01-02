-- What the server told this client about a robbery: the person it happens to and whoever does it. The short lines share
-- their place on the screen with those of the police.
local Police = require("games.linden.police.inbox")
local Surrender = require("games.linden.robbery.surrender")
local Wire = require("games.linden.records.wire")
local Words = require("games.linden.robbery.words")
-- Seconds the word "Stopp" still counts after the last step, the same as on the server.
local Raid = {scene = 120}
local touching = {tie = true, tied = true, cut = true, search = true, take = true}
local actions = {}

function actions.refused(inbox, lines)
    inbox.police:say(Words.reasons[lines[1]] or Police.reasons[lines[1]] or Police.reasons.invalid)
end

function actions.told(inbox, lines)
    local word = lines[1]
    if not Words.told[word] then return end
    if touching[word] then inbox.raided = clock.now() elseif word == "stop" then inbox.raided = nil end
    inbox.police:say(Words.told[word])
end

-- Somebody who lost the connection is back in a scene that goes on for some more seconds.
function actions.scene(inbox, lines)
    local left = tonumber(lines[1]:match("^%d+$"))
    if not left then return end
    inbox.raided = clock.now() + math.min(left, Raid.scene) - Raid.scene
    inbox.police:say(Words.scene)
end

function actions.bags(inbox, lines) inbox.police.bags = Police.contents(lines) end

-- The list in the phone keeps what is gone, also for somebody who was unconscious.
local function gone(inbox, text)
    inbox.police:say(text)
    inbox:notify("Überfall", text)
end

function actions.lost(inbox, lines)
    inbox.raided = clock.now()
    gone(inbox, "Dir wurde weggenommen: " .. lines[1])
end

-- It happened without a connection, and the scene may be over by now.
function actions.missing(inbox, lines)
    gone(inbox, "Während du weg warst, wurde dir weggenommen: " .. lines[1])
end

function actions.got(inbox, lines) inbox.police:say("Genommen: " .. lines[1]) end

function Raid.receive(inbox, data)
    local lines = Wire.split(data, "\n")
    local verb, rest = lines[1]:match("^(%l+) ?(.*)$")
    if not actions[verb] then return end
    lines[1] = rest
    actions[verb](inbox, lines)
end

-- Whether somebody is part of a scene that they can end.
function Raid.concerns(inbox, state)
    return state.tie ~= nil or Surrender.is(state)
        or inbox.raided ~= nil and clock.now() - inbox.raided < Raid.scene
end

return Raid
