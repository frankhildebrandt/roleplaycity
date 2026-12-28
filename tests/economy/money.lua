local Money = require("games.linden.economy.money")

for text, cents in pairs({["0,01"] = 1, ["0.9"] = 90, ["123"] = 12300, ["999999,99"] = Money.limit}) do
    assert(Money.parse(text) == cents and Money.read(tostring(cents)) == cents)
end
assert(Money.format(1) == "0,01 EUR" and Money.format(305) == "3,05 EUR")
for _, invalid in ipairs({"0", "0,00", "-1", "+1", "1.111", ".4", "2,", "1e2", "0x1", " ", "0/1", "1 0",
                          "0\000", "1000000,00", ("9"):rep(100), "nan", "inf"}) do
    assert(not Money.parse(invalid) and not Money.read(invalid))
end
assert(not Money.read("01") and not Money.read("1.1") and not Money.read("100000000"))
for _, invalid in ipairs({0/0, math.huge, -math.huge, 1.01, -1, Money.limit + 1, false}) do
    assert(not Money.valid(invalid))
end

local a, b = {cash = 20, bank = 0}, {cash = Money.limit - 5}
assert(Money.move(a, "cash", a, "bank", 0) == "invalid")
assert(Money.move(a, "cash", a, "bank", 21) == "funds")
assert(Money.move(a, "cash", b, "cash", 6) == "limit")
assert(a.cash == 20 and a.bank == 0 and b.cash == Money.limit - 5)
assert(Money.move(a, "cash", b, "cash", 5) == "paid" and b.cash == Money.limit)
assert(Money.move(a, "cash", a, "bank", 15) == "paid" and a.bank == 15 and a.cash == 0)
