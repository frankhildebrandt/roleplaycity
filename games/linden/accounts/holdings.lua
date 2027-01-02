local Goods = require("games.linden.economy.goods")
local Money = require("games.linden.economy.money")
local Wire = require("games.linden.records.wire")
-- What the account of a business holds beside money and wages: its shops, the pieces in its store and its open bills.
-- Money and goods lie in one record, so a sale can never move just one of them.
local Holdings = {pieces = 9999, number = 1e15, kinds = {}}
local kinds = Holdings.kinds

-- Begin with nothing, and only a job with `company` is a business.
function Holdings.begin(account)
    account.company, account.shops, account.stock, account.bills = false, {}, {}, {}
end

-- A bill never changes, so the copy of an account shares it with the original.
function Holdings.copy(account, copy)
    Holdings.begin(copy)
    copy.company, copy.bills = account.company, {unpack(account.bills)}
    for id in pairs(account.shops) do copy.shops[id] = true end
    for id, count in pairs(account.stock) do copy.stock[id] = count end
end

-- Put pieces into the store or, with a negative number, take them out. Returns why that cannot be.
function Holdings.move(account, id, count)
    local left = (account.stock[id] or 0) + count
    if left < 0 then return "stock" end
    if left > Holdings.pieces then return "room" end
    account.stock[id] = left > 0 and left or nil
end

function Holdings.bill(account, id)
    for place, bill in ipairs(account.bills) do if bill.id == id then return bill, place end end
end

local function sorted(map)
    local list = {}
    for key in pairs(map) do list[#list + 1] = key end
    table.sort(list)
    return list
end

function Holdings.write(lines, account)
    if account.company then lines[#lines + 1] = "company" end
    for _, id in ipairs(sorted(account.shops)) do lines[#lines + 1] = Wire.row("shop", id) end
    for _, id in ipairs(sorted(account.stock)) do lines[#lines + 1] = Wire.row("stock", id, account.stock[id]) end
    for _, bill in ipairs(account.bills) do
        lines[#lines + 1] = Wire.row("bill", bill.id, bill.cents, bill.figure, bill.name, bill.by, bill.purpose)
    end
end

-- Each kind reads the fields of one line and returns whether they make sense.
function kinds.company(account)
    account.company = true
    return true
end

function kinds.shop(account, id)
    if not id then return false end
    account.shops[id] = true
    return true
end

function kinds.stock(account, id, count)
    count = tonumber(count)
    if not Goods[id] or account.stock[id] or not Wire.whole(count, 1, Holdings.pieces) then return false end
    account.stock[id] = count
    return true
end

function kinds.bill(account, id, cents, figure, name, by, purpose)
    local bill = {id = tonumber(id), cents = tonumber(cents), figure = figure, name = name, by = by, purpose = purpose}
    if not Wire.whole(bill.id, 1, Holdings.number) or not Wire.whole(bill.cents, 1, Money.limit) or not purpose then
        return false
    end
    table.insert(account.bills, bill)
    return true
end

return Holdings
