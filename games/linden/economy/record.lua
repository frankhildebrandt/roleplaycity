local Bags = require("games.linden.economy.bags")
local Goods = require("games.linden.economy.goods")
local Money = require("games.linden.economy.money")
local Needs = require("games.linden.economy.needs")
local Slots = require("games.linden.economy.slots")
local Tuning = require("games.linden.vehicles.tuning")
local Tariff = require("games.linden.klint.rental.tariff")
local Record = {}

-- Replacing a character preserves balances and accrued online time without a second welcome payment.
function Record.new(previous)
    return {
        lease = previous and previous.lease,
        cash = previous and previous.cash or Money.cash, bank = previous and previous.bank or Money.bank,
        pocket = {water = 1, bread = 1}, order = {}, quick = {}, hunger = 0, thirst = 0,
        remaining = 0, risk = 0, rest = 0,
        online = previous and previous.online or 0, ticks = previous and previous.ticks or 0,
        revision = previous and Record.next(previous) or 0,
    }
end

function Record.next(e)
    return (e.revision + 1) % 1000000000000
end

local function within(n, maximum)
    return type(n) == "number" and n % 1 == 0 and n >= 0 and n <= maximum
end

local function valid(e)
    if type(e) ~= "table" or not Money.valid(e.cash) or not Money.valid(e.bank) then return false end
    if not within(e.revision, 999999999999) or not within(e.hunger, Needs.hunger)
        or not within(e.thirst, Needs.thirst) then return false end
    if not within(e.ticks, 59) or not within(e.online, 2147483647)
        or not within(e.rest, Needs.recovery) or not within(e.risk, Needs.delay) then return false end
    if e.effect == nil then return e.remaining == 0 and e.risk == 0 end
    local good = type(e.effect) == "string" and Goods[e.effect]
    return good and good.seconds and within(e.remaining, good.seconds) and e.remaining > 0
        and e.risk <= e.remaining and e.rest == 0
end

-- Keep the original eleven digits byte-for-byte. Extend each bag only up to its last new article.
local baseArticles = 11
local function encodeBag(e, kind)
    local bag = e[kind]
    if bag == nil and kind ~= "pocket" then return "-" end
    if not Bags.valid(bag, kind) then return end
    local counts = {}
    local last = baseArticles
    for i, good in ipairs(Goods) do
        counts[i] = bag[good.id] or 0
        if i > last and counts[i] > 0 then last = i end
    end
    return table.concat(counts, "", 1, last)
end

function Record.encode(e)
    if not valid(e) then return end
    local pocket, pack, locker = encodeBag(e, "pocket"), encodeBag(e, "pack"), encodeBag(e, "locker")
    local garage = Tuning.save(e.garage)
    if not pocket or not pack or not locker or not garage then return end
    local positions = Slots.save(e)
    local lease = Tariff.save(e.lease)
    if not positions or not lease then return end
    return ("%d:%d:%d:%d:%d:%s:%d:%d:%d:%d:%d:%s:%s:%s"):format(e.revision, e.cash, e.bank,
        e.hunger, e.thirst, e.effect or "-", e.remaining, e.risk, e.rest, e.online, e.ticks, pocket, pack, locker)
        .. positions .. garage .. lease
end

local function decodeBag(code)
    if code == "-" then return end
    if #code < baseArticles or #code > #Goods or code:find("%D") then return false end
    local bag = {}
    for i = 1, #code do
        local count = code:byte(i) - 48
        if count > 0 then bag[Goods[i].id] = count end
    end
    return bag
end

-- A malformed balance or stack must fail the whole record, never overwrite it with starter money.
function Record.decode(data)
    if type(data) ~= "string" or #data > 1024 + Slots.bytes then return end
    local base, rental = data:match("^(.*):R([%d,]+)$")
    local front, tails = (base or data):match("^(.*):T([%w_%-]+)$")
    local body, rows = (front or base or data):match("^(.*):G([%w_%-]+)$")
    local main, positions = (body or front or base or data):match("^(.*):S([0A-Za-z]+)$")
    local revision, cash, bank, hunger, thirst, effect, remaining, risk, rest, online, ticks, pocket, pack, locker =
        (main or body or front or base or data):match("^(%d+):(%d+):(%d+):(%d+):(%d+):([%a%-]+):(%d+):(%d+):(%d+):(%d+):(%d+):([%d%-]+):([%d%-]+):([%d%-]+)$")
    if not cash then return end
    local e = {
        lease = rental and Tariff.read(rental),
        garage = Tuning.read(rows, tails),
        revision = tonumber(revision), cash = tonumber(cash), bank = tonumber(bank),
        hunger = tonumber(hunger), thirst = tonumber(thirst),
        remaining = tonumber(remaining), risk = tonumber(risk), rest = tonumber(rest),
        online = tonumber(online), ticks = tonumber(ticks),
        pocket = decodeBag(pocket), pack = decodeBag(pack), locker = decodeBag(locker),
    }
    if effect ~= "-" then e.effect = effect end
    if Slots.read(e, positions) and Record.encode(e) == data then return e end
end

return Record
