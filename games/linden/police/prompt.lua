-- What the work of the police and a robbery say while the menu is closed: a task that goes on, a short answer, how to get
-- out of a robbery, or what Z would offer here.
local Breach = require("games.linden.doors.breach")
local Locksmith = require("games.linden.police.locksmith")
local Menu = require("games.linden.police.menu")
local Money = require("games.linden.economy.money")
local Own = require("games.linden.jobs.own")
local Panel = require("games.linden.ui.panel")
local Robbery = require("games.linden.robbery.prompt")
local Surroundings = require("games.linden.police.surroundings")

-- What everybody can do here with E.
local function deed(view)
    local me = view.me
    if me.state.cuffs and not me.state.tie and not me.state.sitting and Locksmith.near(me) then
        return "E    ·    Handschellen knacken lassen   /   " .. Money.format(Locksmith.price)
    end
    if Breach.at(view.world, me) then return "E    ·    Tür aufbrechen" end
end

local function guidance(view)
    if not Surroundings.ready(view) then return end
    if Own.may(view, "arrest") and Surroundings.found(view) then return "Z    ·    Spur sichern" end
    for _, other in ipairs(Surroundings.people(view)) do
        if other.state.ragdoll and Own.base(view) == 1 then return "Z    ·    Bewusstlose Person" end
        if other.state.cuffs and Own.may(view, "arrest") then
            return other.state.tie and "Z    ·    Gefesselte Person" or "Z    ·    Festgenommene Person"
        end
    end
    if Own.may(view, "arrest") and Surroundings.door(view) then return "Z    ·    Aufgebrochene Tür" end
    if Own.may(view, "tow") and Surroundings.barrier(view) then return "Z    ·    Absperrung" end
end

local function strip(font, text, y, color)
    local w = window.size()
    local width = math.min(w - 24, font:width(text, 15, 0) + 36)
    overlay.rect((w - width) / 2, y, width, 38, 10, 0xee142127)
    Panel.label(font, text, w / 2, y + 19, 15, color, width - 16, "center")
end

-- The way out of a robbery has a line of its own, so no answer covers it.
return function(view, fonts)
    local police = view.inbox and view.inbox.police
    if not police or not view.me or not view.me.state then return end
    local w, h = window.size()
    local escape, note = Robbery.own(view), police:current()
    if escape then strip(fonts.bold, escape, h - 204, 0xffdc92) end
    if police.task then
        overlay.rect(w / 2 - 170, h - 164, 340, 50, 10, 0xf0132735)
        return Menu.progress(fonts.bold, police.task, w / 2 - 154, h - 150, 308)
    end
    local text = note or deed(view) or not escape and (guidance(view) or Robbery.guidance(view))
    if text then strip(fonts.bold, text, h - 156, note and 0xffc399 or 0xffdc92) end
end
