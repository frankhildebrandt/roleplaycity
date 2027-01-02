-- What the own client knows about a trade: the request that waits for an answer, and then the table with both sides. The
-- server decides everything, and "inbox.trade" only repeats what it said.
local Goods = require("games.linden.economy.goods")
local Wire = require("games.linden.records.wire")
local remark = require("games.linden.trade.remark")
-- Seconds: how long a changed table rests before anybody can confirm it, and how long a change of the other side stands out.
local Inbox = {settle = 1, flash = 3}

local refusals = {
    wait = "Warte einen Moment und versuche es noch einmal.", offline = "Die Person ist nicht mehr da.",
    busy = "Gerade nicht möglich. Ihr braucht beide freie Hände.", far = "Geh näher heran. Ihr müsst euch sehen können.",
    invalid = "Das geht hier nicht.", changed = "Da hat sich gerade etwas geändert. Schau noch einmal hin.",
    inside = "Eine Tasche und ihr Inhalt gehen nur zusammen auf den Tisch.",
    many = "Mehr als 12 Sachen passen nicht auf deine Seite.", funds = "So viel Bargeld hast du nicht dabei.",
    empty = "Der Tisch ist noch leer.",
}
local ends = {
    done = "Handel abgeschlossen.", closed = "Handel abgebrochen. Nichts getauscht.",
    timeout = "Keine Antwort. Die Anfrage ist abgelaufen.", declined = "Handel abgelehnt.",
    far = "Ihr steht zu weit auseinander. Handel abgebrochen.", busy = "Handel abgebrochen. Ihr braucht beide freie Hände.",
    offline = "Die andere Person ist nicht mehr da. Handel abgebrochen.",
}
local actions = {}

local function request(inbox, data, asked)
    local id, seconds = data:match("^(%d+) (%d+)$")
    if id then inbox.trade = {id = tonumber(id), asked = asked, ends = clock.now() + tonumber(seconds)} end
end

function actions.sent(inbox, data) request(inbox, data, false) end
function actions.asked(inbox, data) request(inbox, data, true) end

function actions.open(inbox, data)
    local id = tonumber(data)
    if not id then return end
    local empty = {rows = {}, cash = 0, ready = false}
    inbox.trade = {id = id, open = true, stamp = 0, changed = clock.now(), mine = empty, theirs = empty}
end

local function read(lines, side)
    local rows = {}
    for i = 2, #lines do
        local kind, good, count, title, key, slot = unpack(Wire.split(lines[i], "\t"))
        if kind == side then
            rows[#rows + 1] = {
                id = Goods[good] and good, count = tonumber(count), title = title, key = key, slot = tonumber(slot),
            }
        end
    end
    return rows
end

-- Mark what has come to the other side since the last table, and remember what has gone. "at" is the last change.
local function compare(before, after, now)
    local known = {}
    for _, row in ipairs(before.rows) do
        known[row.title] = known[row.title] or {}
        table.insert(known[row.title], row)
    end
    for _, row in ipairs(after.rows) do
        local old = table.remove(known[row.title] or {})
        row.fresh = old and old.fresh or not old and now or nil
        if not old then after.at = now end
    end
    for title, rows in pairs(known) do
        if #rows > 0 and not after.at then after.at, after.gone = now, title end
    end
    after.paid = after.cash ~= before.cash and now or before.paid
    if after.paid == now then after.at = now end
    if not after.at then after.at, after.gone = before.at, before.gone end
end

function actions.table(inbox, data)
    local trade, now, lines = inbox.trade, clock.now(), Wire.split(data, "\n")
    local stamp, mine, theirs, cash, credit = lines[1]:match("^(%d+) ([01]) ([01]) (%d+) (%d+)$")
    if not stamp or not trade or not trade.open then return end
    local before, lifted = trade.theirs, trade.mine.ready and mine == "0"
    if tonumber(stamp) ~= trade.stamp then trade.stamp, trade.changed = tonumber(stamp), now end
    trade.mine = {rows = read(lines, "mine"), cash = tonumber(cash), ready = mine == "1"}
    trade.theirs = {rows = read(lines, "theirs"), cash = tonumber(credit), ready = theirs == "1"}
    compare(before, trade.theirs, now)
    if lifted and trade.theirs.at == now then
        remark(inbox, "Die andere Seite hat etwas geändert. Prüfe alles und bestätige noch einmal.", 5)
    end
end

-- Only the person without enough room is named, zero stands for nobody.
function actions.failed(inbox, data)
    local reason, id = data:match("^(%l+) (%d+)$")
    if reason == "full" then
        local other = inbox.trade and inbox.trade.id == tonumber(id)
        remark(inbox, (other and "Die andere Person hat" or "Du hast") .. " nicht genug Platz. Nichts getauscht.", 6)
    elseif reason then
        remark(inbox, "Speichern fehlgeschlagen. Nichts getauscht.", 6)
    end
end

function actions.refused(inbox, reason)
    if inbox.trade then inbox.trade.answered = nil else inbox.bait = nil end
    remark(inbox, refusals[reason])
end

actions["end"] = function(inbox, reason)
    local request = inbox.trade and not inbox.trade.open
    inbox.trade, inbox.bait = nil, nil
    remark(inbox, request and reason == "closed" and "Die Anfrage zum Handeln ist zurückgezogen." or ends[reason])
end

function Inbox.receive(inbox, data)
    local action, detail = data:match("^(%l+) ?(.*)$")
    if actions[action] then actions[action](inbox, detail) end
end

-- Whether the table has rested long enough for a confirmation.
function Inbox.settled(trade)
    return clock.now() - trade.changed >= Inbox.settle
end

return Inbox
