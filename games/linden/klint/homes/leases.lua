local Leases = {}

-- A lease names the tenant, further holders of a key and invited visitors by their profile.
-- Without a lease a flat belongs to the city and stays open to everybody.
function Leases.new()
    return {}
end

function Leases.grant(list,unit,tenant)
    list[unit.id] = {tenant=tenant,keys={},visitors={}}
    return list[unit.id]
end

function Leases.revoke(list,unit)
    list[unit.id] = nil
end

function Leases.allowed(list,player,unit)
    local lease = list and list[unit.id]
    if not lease then return true end
    local who = player.profile or player.name
    return lease.tenant==who or lease.keys[who] or lease.visitors[who] or false
end

return Leases
