local Homes = require("games.linden.housing.homes")
local Leases = require("games.linden.housing.leases")
local Furniture = require("games.linden.housing.furniture")

-- A phone number must still resolve both ways to the confirmed, connected character.
local function grant(service, player, draft, number)
    local peer = player.contacts[number]
    if not peer or not peer.created or not peer.characterName or peer.number ~= number or peer.contacts[player.number] ~= player
        or service.sim.players[peer.id] ~= peer then return "contact" end
    local who = service.identity(peer)
    if who == draft.tenant or draft.keys[who] then return "duplicate" end
    local count = 0
    for _ in pairs(draft.keys) do count = count+1 end
    if count >= Homes.keyLimit then return "limit" end
    draft.keys[who] = {ticket = draft.revision, name = peer.characterName}
    return "granted", draft
end

-- The ticket belongs to this grant, so revocation works offline and cannot target a recycled slot.
local function revoke(draft, ticket)
    for who, key in pairs(draft.keys) do
        if tostring(key.ticket) == ticket then
            draft.keys[who] = nil
            return "revoked", draft
        end
    end
    return "missing"
end

local function furnish(service, player, flat, draft, slot, id)
    if (player.state.floor or 0) ~= 0 or Homes.at(player.x, player.z) ~= flat then return "inside" end
    local index, piece = tonumber(slot), Furniture.byId[id]
    if not flat.slots[index] or tostring(index) ~= slot or not piece and id ~= "empty" then return "invalid" end
    local status = piece and "placed" or "removed"
    if draft.items[index] == (piece and piece.id) then return status end
    if not Furniture.clear(service.sim, flat, index, piece) then return "blocked" end
    draft.items[index] = piece and piece.id
    return status, draft
end

-- Only the server chooses the price, the duration, the tenant and the model's actual placement.
return function(service, player, flat, lease, action, now)
    local who = service.identity(player)
    local draft = Leases.draft(lease)
    if action == "rent" or action == "buy" then
        if lease.tenant then return "taken" end
        if not Homes.canSign(flat, player) then return "far" end
        for _, other in pairs(service.leases.records) do
            if other.tenant == who then return "single" end
        end
        draft.tenant = who
        if action == "buy" then
            if not flat.price then return "invalid" end
            draft.paid = flat.price
            return "bought", draft, -flat.price
        end
        draft.expires = now + Homes.duration
        return "rented", draft, -flat.rent
    end
    if lease.tenant ~= who then return "denied" end
    if action == "sell" and lease.paid then
        return "sold", Leases.vacant(draft.revision), lease.paid
    end
    if action == "extend" and lease.expires then
        draft.expires = lease.expires + Homes.duration
        return "extended", draft, -flat.rent
    end
    if action == "quit" and lease.expires then return "released", Leases.vacant(draft.revision) end
    local number = action:match("^grant (%d+)$")
    if number then return grant(service, player, draft, number) end
    local ticket = action:match("^revoke (%d+)$")
    if ticket then return revoke(draft, ticket) end
    local slot, id = action:match("^set (%d+) (%a+)$")
    if slot then return furnish(service, player, flat, draft, slot, id) end
    return "invalid"
end
