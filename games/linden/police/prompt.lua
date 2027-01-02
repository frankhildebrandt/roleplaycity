-- What the police work says while its menu is closed: a task that goes on, a short answer, or what Z would offer here.
local Breach = require("games.linden.doors.breach")
local Direction = require("games.linden.gamemaster.inbox")
local Locksmith = require("games.linden.police.locksmith")
local Menu = require("games.linden.police.menu")
local Money = require("games.linden.economy.money")
local Own = require("games.linden.jobs.own")
local Panel = require("games.linden.ui.panel")
local Surroundings = require("games.linden.police.surroundings")

-- What everybody can do here with E, except somebody hidden.
local function deed(view)
    if Direction.hidden(view.inbox) then return end
    local me = view.me
    if me.state.cuffs and not me.state.sitting and Locksmith.near(me) then
        return "E    ·    Handschellen knacken lassen   /   " .. Money.format(Locksmith.price)
    end
    if Breach.at(view.world, me) then return "E    ·    Tür aufbrechen" end
end

local function guidance(view)
    if not Surroundings.ready(view) then return end
    if Own.may(view, "arrest") and Surroundings.found(view) then return "Z    ·    Spur sichern" end
    for _, other in ipairs(Surroundings.people(view)) do
        if other.state.ragdoll and Own.base(view) == 1 then return "Z    ·    Bewusstlose Person" end
        if other.state.cuffs and Own.may(view, "arrest") then return "Z    ·    Festgenommene Person" end
    end
    if Own.may(view, "arrest") and Surroundings.door(view) then return "Z    ·    Aufgebrochene Tür" end
    if Own.may(view, "tow") and Surroundings.barrier(view) then return "Z    ·    Absperrung" end
end

return function(view, fonts)
    local police = view.inbox and view.inbox.police
    if not police or not view.me or not view.me.state then return end
    local w, h = window.size()
    if police.task then
        overlay.rect(w / 2 - 170, h - 164, 340, 50, 10, 0xf0132735)
        return Menu.progress(fonts.bold, police.task, w / 2 - 154, h - 150, 308)
    end
    local note = police:current()
    local text = note or deed(view) or guidance(view)
    if not text then return end
    local width = math.min(w - 24, fonts.bold:width(text, 15, 0) + 36)
    overlay.rect((w - width) / 2, h - 156, width, 38, 10, 0xee142127)
    Panel.label(fonts.bold, text, w / 2, h - 137, 15, note and 0xffc399 or 0xffdc92, width - 16, "center")
end
