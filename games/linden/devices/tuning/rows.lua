-- Words and rows that the pages of the workshop share.
local Tuning = require("games.linden.vehicles.tuning")
local Names = require("games.linden.vehicles.workshop.names")
local Tabs = require("games.linden.vehicles.workshop.tabs")
local Power = require("games.linden.vehicles.power")
local models = require("games.linden.vehicles.catalog")
local Icons = require("games.linden.devices.icons")
local Widgets = require("games.linden.devices.widgets")
local Registration = require("games.linden.vehicles.registration")
local Logbook = require("games.linden.garage.logbook")
local Rows = {plate = Registration.read, actions = {fit = "Umbau", fuel = "Tankstand", repair = "Reparatur"}}
local roles = {admin = "Serverleitung", tuner = "Werkstatt", ["local"] = "Lokales Spiel"}

function Rows.role(entry) return roles[entry.role] or entry.role end
function Rows.date(at) return os.date("%d.%m.%Y, %H:%M", at) .. " Uhr" end
function Rows.model(entry) return models[entry.kind] and models[entry.kind].name or "Unbekanntes Modell" end

-- Only the own contacts have a name on this tablet. The log of the server always knows the figure.
function Rows.driver(car, view)
    if not car.driver then return "Niemand am Steuer" end
    if car.driver == view.me.id then return "Du sitzt am Steuer" end
    for _, contact in pairs(view.inbox.contacts) do
        if contact.id == car.driver then return contact.name .. " sitzt am Steuer" end
    end
    return "Jemand sitzt am Steuer"
end

function Rows.condition(car, view)
    local words = {Rows.driver(car, view)}
    if Power.spec(car).kind ~= "pedal" then words[#words + 1] = ("Tank %d %%"):format(100 * car.energy + 0.5) end
    words[#words + 1] = car.damage > 0 and ("Schaden %d %%"):format(math.max(1, 100 * car.damage + 0.5)) or "Kein Schaden"
    return table.concat(words, "  ·  ")
end

-- What an entry changed, one line for each part or number, in the order of the workshop.
function Rows.changes(entry)
    if entry.action == "fuel" then return {{"Tank", entry.before .. " %", entry.after .. " %"}} end
    if entry.action == "repair" then return {{"Schaden", entry.before .. " %", "0 %"}} end
    local spec, list = models[entry.kind], {}
    local before, after = Tuning.decode(spec, entry.before), Tuning.decode(spec, entry.after)
    if not before or not after then return {{"Umbau", entry.before, entry.after}} end
    for _, key in ipairs(Tabs.fields) do
        if before[key] ~= after[key] then
            list[#list + 1] = {Names.field(key), Names.choice(key, before[key]), Names.choice(key, after[key])}
        end
    end
    return list
end

-- As many changes as fit one line of the list, and how many are left.
local function summary(entry, w)
    entry.changes = entry.changes or Rows.changes(entry)
    local words, changes = {}, entry.changes
    local most = math.min(#changes, math.max(1, math.floor(w / 260)))
    for i = 1, most do words[i] = ("%s: %s > %s"):format(unpack(changes[i])) end
    if #changes > most then words[#words + 1] = "und " .. #changes - most .. " weitere" end
    return table.concat(words, ", ")
end

-- A list of entries with buttons for the next and the newest page. In the history of one car the plate goes without
-- saying.
function Rows.log(ui, a, c, log, plate)
    local foot = (log.more or c.page.before) and 44 or 0
    Widgets.list(ui, c.hud, log.rows, a.y, a.y + a.h - foot, 58, function(entry, x, y, w)
        Widgets.row(ui, "@entry " .. entry.id, x, y, w, 58)
        ui:text(summary(entry, w), x + 10, y + 19, 16, ui.theme.ink, w - 20, nil, "bold")
        local about = {entry.name, Rows.role(entry), Rows.date(entry.at)}
        if plate then table.insert(about, 1, Logbook.plate(entry) .. " " .. Rows.model(entry)) end
        ui:text(table.concat(about, "  ·  "), x + 10, y + 41, 14, ui.theme.soft, w - 20)
    end, a.x, a.w)
    local y = a.y + a.h - 36
    if c.page.before then Widgets.quiet(ui, "@newest", "Neueste", a.x, y, 130, 32) end
    if log.more then Widgets.quiet(ui, "@older " .. log.rows[#log.rows].id, "Ältere", a.x + a.w - 130, y, 130, 32) end
end

-- What to ask for: entries older than the last one on screen, or the newest.
function Rows.before(c) return c.page.before or 999999999 end

return Rows
