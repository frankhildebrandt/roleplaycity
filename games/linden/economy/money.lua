-- Balances and pay are in cents, the pay interval is in online seconds.
local Money = {limit = 99999999, cash = 50000, bank = 500000, salary = 10000, interval = 30 * 60}

function Money.valid(cents)
    return type(cents) == "number" and cents >= 0 and cents <= Money.limit and cents % 1 == 0
end

assert(Money.valid(Money.cash) and Money.valid(Money.bank) and Money.valid(Money.salary) and Money.salary > 0)
assert(Money.interval > 0 and Money.interval % 1 == 0)

function Money.format(cents)
    return ("%d,%02d EUR"):format(math.floor(cents / 100), cents % 100)
end

-- Never round a floating point price. Only the editor accepts a decimal separator.
function Money.parse(text)
    if type(text) ~= "string" or #text > 9 then return end
    local whole, fraction = text:match("^(%d+)[,.](%d%d?)$")
    whole = whole or text:match("^%d+$")
    if not whole or #whole > 6 then return end
    local cents = tonumber(whole) * 100 + tonumber(((fraction or "") .. "00"):sub(1, 2))
    if cents > 0 and Money.valid(cents) then return cents end
end

-- The wire format is a positive, canonical count of cents.
function Money.read(text)
    if type(text) == "string" and #text <= 8 and text:match("^[1-9]%d*$") then return tonumber(text) end
end

function Money.move(from, debit, to, credit, cents)
    if not Money.valid(cents) or cents == 0 or from == to and debit == credit then return "invalid" end
    if from[debit] < cents then return "funds" end
    if to[credit] + cents > Money.limit then return "limit" end
    from[debit], to[credit] = from[debit] - cents, to[credit] + cents
    return "paid"
end

return Money
