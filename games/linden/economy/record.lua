local Bags = require("games.linden.economy.bags")
local Codec = require("games.linden.economy.codec")
local Goods = require("games.linden.economy.goods")
local Legacy = require("games.linden.economy.legacy")
local Money = require("games.linden.economy.money")
local Needs = require("games.linden.economy.needs")
local Slots = require("games.linden.economy.slots")
local Tuning = require("games.linden.vehicles.tuning")
local Tariff = require("games.linden.klint.rental.tariff")
local symbols = require("games.linden.symbols")
-- Twice the text of a person and a locker filled to the last field.
local Record = {limit = 32768}

local function provisions()
    local pocket = Bags.new("pocket")
    Bags.stow(pocket, Bags.article("water"))
    Bags.stow(pocket, Bags.article("bread"))
    return pocket
end

-- Replacing a character preserves balances and accrued online time without a second welcome payment.
function Record.new(previous)
    return {
        lease = previous and previous.lease,
        cash = previous and previous.cash or Money.cash, bank = previous and previous.bank or Money.bank,
        pocket = provisions(), worn = Bags.new("worn"), quick = {}, hunger = 0, thirst = 0,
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

local function shortcuts(quick)
    local codes = {}
    for key = 1, Slots.keys do
        local index = quick[key] and Goods[quick[key]].index
        codes[key] = index and symbols[math.floor(index / 64)] .. symbols[index % 64] or "00"
    end
    return table.concat(codes)
end

-- Pockets, worn places, locker and quick bar, separated by dots.
local function belongings(e)
    if not e.pocket or Bags.fault(e.pocket) or Bags.fault(e.worn) or e.locker and Bags.fault(e.locker)
        or not Slots.valid(e.quick) then return end
    return table.concat({Codec.content(e.pocket), Codec.content(e.worn),
        e.locker and "+" .. Codec.content(e.locker) or "", shortcuts(e.quick)}, ".")
end

function Record.encode(e)
    if not valid(e) then return end
    local bags, garage, lease = belongings(e), Tuning.save(e.garage), Tariff.save(e.lease)
    if not bags or not garage or not lease then return end
    return ("%d:%d:%d:%d:%d:%s:%d:%d:%d:%d:%d:B%s"):format(e.revision, e.cash, e.bank,
        e.hunger, e.thirst, e.effect or "-", e.remaining, e.risk, e.rest, e.online, e.ticks, bags) .. garage .. lease
end

local function readShortcuts(e, code)
    e.quick = {}
    for key = 1, Slots.keys do
        local index = symbols.index[code:byte(2*key - 1)] * 64 + symbols.index[code:byte(2*key)]
        if index > 0 then
            if not Goods[index] then return false end
            e.quick[key] = Goods[index].id
        end
    end
    return true
end

local function readBags(e, code)
    local pocket, worn, locker, quick = code:match("^([^.]*)%.([^.]*)%.([^.]*)%.([%w_%-]+)$")
    if not pocket or #quick ~= 2*Slots.keys or locker ~= "" and locker:sub(1, 1) ~= "+" then return false end
    e.pocket, e.worn = Codec.fill("pocket", pocket), Codec.fill("worn", worn)
    if locker ~= "" then
        e.locker = Codec.fill("locker", locker:sub(2))
        if not e.locker then return false end
    end
    return e.pocket and e.worn and readShortcuts(e, quick)
end

-- Return the text the record has to encode to again. Old bags are rewritten, everything around them must match.
local function contents(e, main, rest)
    local head, code = main:match("^(.*):B([^:]*)$")
    if head then return readBags(e, code) and main .. rest end
    local front, positions = main:match("^(.*):S([0A-Za-z]+)$")
    local pocket, pack, locker
    head, pocket, pack, locker = (front or main):match("^(.*):(%d+):([%d%-]+):([%d%-]+)$")
    if head and Legacy.read(e, {pocket, pack, locker}, positions) then
        local bags = belongings(e)
        return bags and head .. ":B" .. bags .. rest
    end
end

local pattern = "^(%d+):(%d+):(%d+):(%d+):(%d+):([%a%-]+):(%d+):(%d+):(%d+):(%d+):(%d+):"

-- A malformed balance or stack must fail the whole record, never overwrite it with starter money.
function Record.decode(data)
    if type(data) ~= "string" or #data > Record.limit then return end
    local base, rental = data:match("^(.*):R([%d,]+)$")
    local front, tails = (base or data):match("^(.*):T([%w_%-]+)$")
    local body, rows = (front or base or data):match("^(.*):G([%w_%-]+)$")
    local main = body or front or base or data
    local revision, cash, bank, hunger, thirst, effect, remaining, risk, rest, online, ticks = main:match(pattern)
    if not cash then return end
    local e = {
        lease = rental and Tariff.read(rental),
        garage = Tuning.read(rows, tails),
        revision = tonumber(revision), cash = tonumber(cash), bank = tonumber(bank),
        hunger = tonumber(hunger), thirst = tonumber(thirst),
        remaining = tonumber(remaining), risk = tonumber(risk), rest = tonumber(rest),
        online = tonumber(online), ticks = tonumber(ticks),
    }
    if effect ~= "-" then e.effect = effect end
    local expected = contents(e, main, data:sub(#main + 1))
    if expected and Record.encode(e) == expected then return e end
end

return Record
