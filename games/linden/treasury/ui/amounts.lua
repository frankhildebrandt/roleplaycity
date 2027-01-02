-- The amounts of the game, the log of their changes and the till of the city. Each section lists rows, and the chosen row
-- or a typed sum decides what the button at the bottom does.
local List = require("games.linden.treasury.ui.list")
local Overview = require("games.linden.treasury.ui.overview")
local Rates = require("games.linden.treasury.rates")
local Style = require("games.linden.treasury.ui.style")
local Amounts = {title = "Beträge", field = true}

function Amounts.rows()
    local list, group = {}, nil
    for _, rate in ipairs(Rates.list) do
        if rate.group ~= group then
            group = rate.group
            list[#list + 1] = {head = true, title = group}
        end
        local value = Rates.value(rate)
        list[#list + 1] = {rate = rate, title = rate.title, value = Style.amount(rate, value),
                           note = value ~= rate.default and "Anfangs " .. Style.amount(rate, rate.default) or nil}
    end
    return list
end

-- What the button does with the chosen row: its text, the request and a hint.
function Amounts.action(page, row)
    if not row then return nil, nil, "Wähle einen Betrag und tippe den neuen Wert." end
    local rate = row.rate
    local value = Style.parse(rate, page.amount)
    local range = ("%s bis %s"):format(Style.amount(rate, rate.least), Style.amount(rate, rate.most))
    if page.amount == "" then return "Ändern", nil, rate.title .. ": neuen Wert tippen, " .. range end
    if not value or not Rates.valid(rate, value) then return "Ändern", nil, "Erlaubt sind " .. range .. "." end
    local before = Rates.value(rate)
    if value == before then return "Ändern", nil, "Dieser Wert gilt schon." end
    return "Ändern", ("set %s %d %d"):format(rate.id, before, value), ("%s: %s statt %s. Gilt sofort für alle."):format(rate.title,
        Style.amount(rate, value), Style.amount(rate, before)), Rates.far(before, value)
end

local Log = {title = "Protokoll", page = "log"}

function Log.rows(_, log)
    local list = {}
    for i, item in ipairs(log.items) do
        local rate = Rates.byID[item.rate]
        local function amount(value) return rate and Style.amount(rate, value) or tostring(value) end
        list[i] = {item = item, title = rate and rate.title or item.rate, value = amount(item.after),
                   detail = ("Nr. %d · %s · %s (%s)%s"):format(item.id, Style.time(item.at), item.name, item.account,
                       item.reverts > 0 and " · nimmt Nr. " .. item.reverts .. " zurück" or ""),
                   note = "vorher " .. amount(item.before)}
    end
    return list
end

-- Only the latest change of a rate can be taken back.
function Log.action(_, row)
    if not row then return nil, nil, "Wähle eine Änderung, um sie zurückzunehmen." end
    local item = row.item
    local rate = Rates.byID[item.rate]
    if item.reverts > 0 then return "Zurücknehmen", nil, "Das ist schon eine Rücknahme. Ändere den Betrag bei Bedarf neu." end
    if not rate or Rates.value(rate) ~= item.after then return "Zurücknehmen", nil, "Der Betrag wurde seitdem wieder geändert." end
    return "Zurücknehmen", "undo " .. item.id, ("%s: wieder %s statt %s."):format(rate.title, Style.amount(rate, item.before),
        Style.amount(rate, item.after)), true
end

local Till = {title = "Stadtkasse", page = "book", field = true}

function Till.rows(_, book)
    local list = {}
    for i, item in ipairs(book.items) do
        list[i] = {item = item, title = item.purpose, detail = ("%s · %s"):format(Style.time(item.at), item.name),
                   value = (item.cents > 0 and "+ " or "") .. Style.euros(item.cents), tone = item.cents > 0 and Style.mint or Style.paper,
                   note = "Guthaben " .. Style.euros(item.balance)}
    end
    return list
end

function Till.header(fonts, area, view, small)
    local city = view and view.city
    if not city then return area end
    return Overview.tiles(fonts, area, {
        {title = "Guthaben", value = Style.euros(city.balance), detail = "Bußgelder, Gebühren, Mieten"},
        {title = "Offene Löhne", value = Style.euros(city.owed), detail = "seit dem letzten Zahltag"},
        {title = "Fehlbetrag", value = Style.euros(city.missing), warning = city.missing > 0,
         detail = city.missing > 0 and "nur Mindestlohn möglich" or "Alle Löhne sind gedeckt"},
    }, small)
end

-- A sum adds money, with a minus it takes some out.
function Till.action(page, _, view)
    local city = view and view.city
    if not city then return end
    local sign, text = page.amount:match("^(%-?)(.*)$")
    local cents = require("games.linden.economy.money").parse(text)
    local most = require("games.linden.treasury.city").grant
    if page.amount == "" then return "Zuschuss", nil, "Betrag tippen für einen Zuschuss, mit Minus davor für eine Entnahme." end
    if not cents or cents == 0 or cents > most then return "Zuschuss", nil, "Erlaubt sind Beträge bis " .. Style.euros(most) .. "." end
    if sign == "-" and cents > city.balance then return "Entnahme", nil, "So viel liegt nicht in der Stadtkasse." end
    local after = city.balance + (sign == "-" and -cents or cents)
    return sign == "-" and "Entnahme" or "Zuschuss", ("grant %d %s%d"):format(city.revision, sign, cents),
        "Danach liegen " .. Style.euros(after) .. " in der Stadtkasse.", true
end

Amounts.log, Amounts.till = Log, Till
return Amounts
