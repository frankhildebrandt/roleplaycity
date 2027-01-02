-- What the F key does at this spot. The key and its hint on the screen ask here.
local Access = require("games.linden.klint.kcpd.access")
local Loudspeaker = require("games.linden.klint.kcpd.lobby.loudspeaker")
local Homes = require("games.linden.klint.homes.access")
local Computers = require("games.linden.duty.computers")
local Own = require("games.linden.jobs.own")
local Hands = {}

-- Returns "speaker" with its desk, "computer", "lock" with the door, or nothing.
function Hands.at(world, player, inbox)
    local job = inbox and inbox.job
    local desk = Loudspeaker.near(player)
    if desk then return "speaker", desk end
    if job and job.rights.apps and Own.working({me = player, inbox = inbox}) and Computers.near(world, player) == job.base then return "computer" end
    local keys = inbox and inbox.homes and inbox.homes.keys
    local flat = keys and next(keys) and Homes.entrance(world, player)
    if flat and keys[flat.unit.id] then return "lock", flat end
    local door = job and Access.door(world, player)
    if door and job.doors[door.id] then return "lock", door end
end

return Hands
