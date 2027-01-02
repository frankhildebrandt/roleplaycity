-- What the server tells about the economy: the amounts of the game for everybody, and the pages of the project lead.
local Rates = require("games.linden.treasury.rates")
local Wire = require("games.linden.records.wire")
local Inbox = {actions = {}}

Inbox.reasons = {
    changed = "Inzwischen hat sich etwas geändert. Bitte erneut prüfen.", same = "Dieser Wert gilt schon.",
    invalid = "Dieser Wert ist nicht erlaubt.", offline = "Die Datenbank ist gerade nicht erreichbar. Nichts wurde geändert.",
    gone = "Diese Änderung lässt sich nicht mehr zurücknehmen.", funds = "So viel liegt nicht in der Stadtkasse.",
    limit = "Die Stadtkasse ist voll.", error = "Speichern fehlgeschlagen. Nichts wurde geändert.",
}

function Inbox.new()
    return {pages = {}, replies = 0}
end

function Inbox.actions.rates(_, detail)
    for line in detail:gmatch("[^\n]+") do
        local id, value = unpack(Wire.split(line, "\t"))
        Rates.apply(id, tonumber(value))
    end
end

local function rows(lines)
    local list = {}
    for i = 2, #lines do if lines[i] ~= "" then list[#list + 1] = Wire.split(lines[i], "\t") end end
    return list
end

local function numbers(row, from)
    local list = {}
    for i = from, #row do list[#list + 1] = tonumber(row[i]) end
    return list
end

local kinds = {}

function kinds.now(view, row)
    view.day, view.cash, view.bank, view.till, view.difference = unpack(numbers(row, 2))
end

function kinds.city(view, row)
    local mark, balance, owed = unpack(numbers(row, 2))
    view.city = {mark = mark, balance = balance, owed = owed, missing = math.max(0, owed - balance)}
end

function kinds.alert(view, row)
    if row[2] == "unknown" then
        view.alerts[#view.alerts + 1] = {kind = "unknown", day = tonumber(row[3]), came = tonumber(row[4]), went = tonumber(row[5])}
    else
        view.alerts[#view.alerts + 1] = {kind = row[2], source = row[3], cents = tonumber(row[4]), usual = tonumber(row[5])}
    end
end

function kinds.flow(view, row) view.flows[#view.flows + 1] = {source = row[2], sums = numbers(row, 3)} end

function kinds.day(view, row)
    local day, came, went = unpack(numbers(row, 2))
    view.days[day] = {came = came, went = went}
end

local pages = {}

function pages.view(lines)
    local view = {alerts = {}, flows = {}, days = {}}
    for _, row in ipairs(rows(lines)) do if kinds[row[1]] then kinds[row[1]](view, row) end end
    return view.day and view
end

-- A long list arrives in parts, each below the last number of the one before.
local function list(read)
    return function(lines, previous)
        local part = rows(lines)
        local items = part[1] and part[1][2] and previous and previous.items or {}
        for i = 2, #part do
            local item = read(part[i])
            if #items == 0 or item.id < items[#items].id then items[#items + 1] = item end
        end
        return {items = items, more = part[1] and part[1][1] == "1"}
    end
end

pages.log = list(function(row)
    return {id = tonumber(row[1]), at = tonumber(row[2]), name = row[3], account = row[4], rate = row[5], before = tonumber(row[6]),
            after = tonumber(row[7]), reverts = tonumber(row[8])}
end)
pages.book = list(function(row)
    return {id = tonumber(row[1]), at = tonumber(row[2]), cents = tonumber(row[3]), balance = tonumber(row[4]), name = row[5],
            purpose = row[6]}
end)
pages.phones = list(function(row)
    return {id = tonumber(row[1]), at = tonumber(row[2]), place = row[3], name = row[4], account = row[5], number = row[6],
            dialled = row[7], reached = row[8], seconds = tonumber(row[9])}
end)

local function euros(cents)
    return require("games.linden.treasury.ui.style").euros(cents)
end

function Inbox.actions.money(inbox, detail)
    local lines = Wire.split(detail, "\n")
    local money, page = inbox.money, lines[1]
    if pages[page] then
        money.pages[page] = pages[page](lines, money.pages[page])
        return
    end
    local day, came, went = detail:match("^alarm (%d+) (%d+) (%d+)$")
    if day then
        money.alarm = true
        return inbox:notify("Geld ohne Quelle", ("+%s und -%s. F5 und Wirtschaft"):format(euros(tonumber(came)), euros(tonumber(went))), "home")
    end
    local verb, result = detail:match("^result (%l+) (%l+)$")
    if verb then money.replies, money.reply = money.replies + 1, {verb = verb, result = result} end
end

return Inbox
