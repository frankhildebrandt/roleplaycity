-- Private cars for the police: those around the officer, which can be towed, and those in the yard of Hookline Recovery.
local Impound = require("games.linden.ownership.impound")
local Money = require("games.linden.economy.money")
local Parts = require("games.linden.devices.files.parts")
local Widgets = require("games.linden.devices.widgets")
local models = require("games.linden.vehicles.catalog")
local Yard = {pause = 2}

function Yard.request() return "yard" end
function Yard.place() return "yard" end

local function about(car)
    local owner = car.owner ~= "" and "Halter " .. car.owner or "Halter unbekannt"
    local reason = Impound.reasons[car.reason]
    return reason and reason.name .. "  ·  " .. Money.format(reason.fee) .. "  ·  " .. owner or owner .. "  ·  " .. car.meters .. " m"
end

local function row(ui, c, car, x, y, w)
    Widgets.row(ui, car.number ~= "" and "@person " .. car.number or nil, x, y, w, 58)
    ui:text(car.plate .. "  ·  " .. models[car.kind].name, x + 10, y + 19, 18, ui.theme.ink, w - 150, nil, "bold")
    ui:text(about(car), x + 10, y + 41, 14, ui.theme.soft, w - 150)
    if car.reason == "" then
        if c:may("ticket") then ui:button("@tow " .. car.plate, "Abschleppen", x + w - 122, y + 12, 114, 34) end
    elseif not car.locked then ui:text("auslösbar", x + w - 8, y + 29, 15, ui.theme.soft, 110, "right")
    elseif c:may("release") then Parts.confirm(ui, c, "free " .. car.plate, "Freigeben", x + w - 122, y + 12, 114, 34)
    else ui:text("gesperrt", x + w - 8, y + 29, 15, ui.theme.warn, 110, "right", "bold") end
end

local function group(ui, c, a, y, title, list, none)
    Parts.title(ui, title, a.x + 4, y + 10, a.w)
    y = y + 26
    if #list == 0 then
        ui:text(none, a.x + 10, y + 16, 16, ui.theme.soft, a.w - 20)
        return y + 46
    end
    for _, car in ipairs(list) do
        row(ui, c, car, a.x, y, a.w)
        y = y + 58
    end
    return y + 14
end

-- People and cars move, so the list around the officer is asked for again and again.
function Yard.draw(ui, a, c)
    local data = c.data
    if not data then return Parts.loading(ui, a) end
    if clock.now() - data.at > Yard.pause then data.stale = true end
    Parts.scroll(ui, a, c, function(y)
        y = group(ui, c, a, y, "In deiner Nähe", data.near, "Keine Privatwagen in Sichtweite.")
        return group(ui, c, a, y, Impound.name, data.held, "Der Hof ist leer.")
    end)
end

function Yard.press(verb, value, c, action)
    if verb == "tow" then c:go({name = "tow", plate = value})
    elseif verb == "free" and c:sure(action) then c:send("free " .. value) end
end

return Yard
