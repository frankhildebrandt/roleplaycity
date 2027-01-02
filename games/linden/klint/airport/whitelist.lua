local Clearance = require("games.linden.klint.airport.clearance")
local Custody = require("games.linden.klint.airport.custody")
local Scanner = require("games.linden.klint.airport.scanner")
local Permissions = require("engine.permissions")
local Whitelist = {}

-- The profile remembers the last confirmed role. A withdrawal therefore also takes effect after a logout.
-- Players read nothing about any of this. The alarm, the doors and the cell tell the story. Whoever has to be rescued in
-- time stays where the clinic can reach them.
local function check(exchange, player)
    if Clearance.listed(player) then
        player.whitelisted = true
        return
    end
    local sim = exchange.sim
    if not player.whitelisted or sim.tick < (player.nextCustody or 0) then return end
    player.nextCustody = sim.tick + 60
    if player.faint and player.faint.doomed then return end
    if not Custody.detain(exchange, player) then return end
    player.whitelisted = nil
    if sim.profiles then sim.profiles:save(player) end
end

-- Everyone entering the lane is measured, also beside the frame. Officers and admitted guests pass silently.
local function scan(exchange, player)
    local before = player.scanned
    local inside = not player.flight and math.abs(player.x - Clearance.lane) < 2.4
        and math.abs(player.z - Clearance.detector) < 1.7
    player.scanned = inside and player.z or nil
    if not before or not inside or before <= Clearance.detector or player.z > Clearance.detector then return end
    if Clearance.listed(player) or Clearance.staff(player) then return end
    Scanner.trigger(exchange.sim)
end

-- Only the team learns who is missing, over its own reliable channel. Public snapshots stay unchanged.
local function report(exchange, missing)
    table.sort(missing)
    local list = "marks " .. (#missing > 0 and table.concat(missing, " ") or "-")
    for _, player in pairs(exchange.sim.players) do
        local text = player.created and Permissions.allows(player, "whitelistMarks") and list or nil
        if text ~= player.marks then
            player.marks = text
            exchange.send(player.id, text or "marks off")
        end
    end
end

-- Without a gateway there are no verified roles, so nobody can lose one.
function Whitelist.update(exchange)
    local missing = {}
    for _, player in pairs(exchange.sim.players) do
        if player.created then
            scan(exchange, player)
            if player.teamRoles and not player.dead then
                check(exchange, player)
                if not Clearance.listed(player) then missing[#missing+1] = player.id end
            end
        end
    end
    Scanner.expire(exchange.sim)
    report(exchange, missing)
end

return Whitelist
