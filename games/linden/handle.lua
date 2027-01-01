-- What F does right here. The key and every hint on the screen ask this one place. The first match wins: stop the work that
-- is going on, get out of the car, operate something of the own job, pick up the bag in front, get into a car, and in the
-- end pick up or put down a thing. Without a free hand the car comes before the bag.
local Hands = require("games.linden.jobs.hands")
local front = require("games.linden.ground.front")
local Handle = {}

-- Returns "stop", "ride", "speaker", "computer" or "lock" with the thing, "lift" with the bag in front and whether there is
-- room to carry it, or "take". Somebody with a load in their hands finds neither bag nor car and puts it down.
function Handle.at(view)
    local me, world, inbox = view.me, view.world, view.inbox
    if inbox and inbox.police and inbox.police.task then return "stop" end
    local state = me and me.state
    if not state or not world then return "take" end
    if state.car then return "ride" end
    local deed, thing = Hands.at(world, me, inbox)
    if deed then return deed, thing end
    local item, room = front(world, me, inbox)
    if room then return "lift", item, room end
    if world.vehicles and world.vehicles:nearest(me) then return "ride" end
    if item then return "lift", item, room end
    return "take"
end

return Handle
