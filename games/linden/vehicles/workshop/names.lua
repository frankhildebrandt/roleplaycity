local Custom = require("games.linden.vehicles.custom")
local Palette = require("games.linden.palette")
local Parts = require("games.linden.vehicles.tuning.parts")
local Setting = require("games.linden.vehicles.tuning.setting")
local Names = {}
local labels = {
    paint = "Lack", accent = "Akzent", trim = "Details", rim = "Felgen", wrap = "Folie", service = "Dienst",
    motor = "Motor", chip = "Chip-Tuning", charger = "Aufladung", exhaust = "Auspuff", gearbox = "Getriebe",
    gearing = "Übersetzung", nitro = "NOS", brakes = "Bremsen", tyres = "Reifen", strut = "Federung",
    spoiler = "Spoiler", kit = "Karosseriekit", pulse = "Unterbodenlicht", glow = "Lichtfarbe",
}
local lists = {rim = Custom.rims, wrap = Custom.wraps, service = Custom.services}

-- The names of all choices of a field, or nothing for a colour of the palette. A car with a wing from the factory keeps
-- it until it gets another spoiler.
function Names.list(field, spec)
    local list = lists[field] or Parts[field] and Parts.names(field)
    if field == "spoiler" and spec.coach and spec.coach.wing then list[1] = "Serie" end
    return list
end

function Names.choice(field, value, spec)
    local list, setting = Names.list(field, spec), Setting.field(field)
    if setting then return setting.show(value) end
    if list then return list[value+1] end
    return Palette.colors[value] or "Werksfarbe"
end

function Names.field(field)
    return labels[field] or Setting.field(field).name
end

-- Weight that presses on the road at 200 km/h for each square metre of downforce area, in kilograms.
local press = 0.5 * 1.225 * (200/3.6)^2 / 9.81

local function share(text)
    return function(value) return ("%+.0f %% %s"):format(100*value, text) end
end

local effects = {
    {"torque", share("Kraft")}, {"top", share("Kraft oben")}, {"boost", share("Ladedruck")},
    {"lag", function(value) return ("%.1f s Turboloch"):format(value) end},
    {"shift", share("Schaltzeit")}, {"final", share("Übersetzung")},
    {"charge", function(value) return ("%d s"):format(value) end},
    {"watts", function(value) return ("+%.0f kW"):format(value/1000) end},
    {"brake", share("Bremskraft")}, {"grip", share("Haftung")}, {"bite", share("Haftung hinten")}, {"wet", share("bei Regen")},
    {"stiff", share("Härte")}, {"drop", function(value) return ("%.0f mm tiefer"):format(1000*value) end},
    {"front", function(value) return ("%.0f kg Abtrieb vorn"):format(press*value) end},
    {"rear", function(value) return ("%.0f kg hinten"):format(press*value) end},
    {"mass", function(value) return ("%+.0f kg"):format(value) end},
}

-- What a part does, in a few words.
function Names.effect(field, value)
    local part, words = Parts[field][value+1], {}
    for _, effect in ipairs(effects) do
        local amount = part[effect[1]]
        if amount then words[#words+1] = effect[2](amount) end
    end
    return (table.concat(words, "  ·  "):gsub("(%d)%.(%d)", "%1,%2"))
end

return Names
