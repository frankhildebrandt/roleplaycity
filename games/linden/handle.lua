-- What F does right here. The key and every hint on the screen ask this one place. The first match wins: stop the work or
-- the first aid that is going on, get out of the car, hand a parcel to its recipient, operate something of the own job, let
-- go of a stretcher, help somebody hurt, pick up the bag in front, lock the own flat, get into a car, and in the end pick up
-- or put down a thing. Without a free hand the flat and the car come before the bag. Somebody
-- tied up only works at the ties.
local Hands = require("games.linden.jobs.hands")
local Numbers = require("games.linden.aid.litter.numbers")
local Reach = require("games.linden.aid.reach")
local front = require("games.linden.ground.front")
local Handle = {}

-- Returns "stop" for the work of the police, "cancel" for first aid, "ride", "loose" for the own tie, "deliver" with the recipient,
-- "speaker", "computer" or "lock" with the thing, "aid" with the person, "lift" with the bag in front and whether there is
-- room to carry it, or "take". Somebody with a load in their hands finds neither bag nor car and puts it down.
function Handle.at(view)
    local me, world, inbox = view.me, view.world, view.inbox
    if inbox and inbox.police and inbox.police.task then return "stop" end
    if inbox and inbox.aid and not inbox.aid.patient then return "cancel" end
    local state = me and me.state
    if not state or not world then return "take" end
    if state.car then return "ride" end
    if state.tie then return "loose" end
    local goal = inbox and inbox.errands and inbox.errands:at(world, me)
    if goal then return "deliver", goal end
    local deed, thing = Hands.at(world, me, inbox)
    local flat = deed == "lock" and thing.unit
    if deed and not flat then return deed, thing end
    if Numbers.pushing(state) then return "take" end
    local patient = view.players and Reach.find(world, me, view.players)
    if patient then return "aid", patient end
    local item, room = front(world, me, inbox)
    if room then return "lift", item, room end
    if flat then return deed, thing end
    if world.vehicles and world.vehicles:nearest(me) then return "ride" end
    if item then return "lift", item, room end
    return "take"
end

return Handle
