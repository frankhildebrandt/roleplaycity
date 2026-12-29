-- Cent amounts. The tariff version stays with the contract across balance changes and reconnects.
local Tariff = {}
local rates = {
    [2] = {deposit=10000, daily=2500, km=30},
    [3] = {deposit=15000, daily=4000, km=40},
    [4] = {deposit=20000, daily=5000, km=50},
}

function Tariff.rate(kind)
    return rates[kind]
end

-- Round once for the whole trip. Day one has already been paid at the desk.
function Tariff.bill(lease, now)
    local rate = rates[lease.kind]
    local days = 1 + math.floor(math.max(0, now - lease.start) / 86400)
    local mileage = math.floor(lease.meters * rate.km / 1000 + 0.5)
    return {days=days, mileage=mileage, total=days*rate.daily + mileage,
        credit=rate.deposit - (days-1)*rate.daily - mileage}
end

function Tariff.save(lease)
    if not lease then return "" end
    if type(lease) ~= "table" or not rates[lease.kind] or type(lease.start) ~= "number"
        or lease.start%1 ~= 0 or lease.start < 1 or lease.start > 9999999999
        or type(lease.meters) ~= "number" or not (lease.meters >= 0 and lease.meters <= 1e9) then return end
    return (":R1,%d,%d,%.0f"):format(lease.kind, lease.start, lease.meters*1000)
end

function Tariff.read(data)
    local kind, start, mm = data:match("^1,([234]),(%d+),(%d+)$")
    if kind then return {kind=tonumber(kind), start=tonumber(start), meters=tonumber(mm)/1000} end
end

return Tariff
