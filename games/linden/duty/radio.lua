local Ranks = require("games.linden.duty.ranks")
local KCPD = require("games.linden.duty.kcpd")
local Own = require("games.linden.jobs.own")
local Shift = require("games.linden.jobs.shift")
local Radio = {}

-- Every department shares one channel across both islands while its members are on duty. A client does not know the
-- ranks and asks its inbox for the own job.
function Radio.channel(player, inbox)
    if not player or player.economy and player.economy.rest > 0 then return end
    return Shift.desk(player) or Own.desk({me = player, inbox = inbox}) or Ranks.department(player.state.duty)
end

-- The armoured KCPD vests carry the set on the right side of the chest. Every other uniform has a headset
-- on the left, so a call on the right ear stays apart. Angles are relative to the wearer's head.
local chest = {tone = "radio", azimuth = math.rad(38), elevation = math.rad(-40), gain = 0.8}
local headset = {tone = "radio", left = 1, right = 0, gain = 0.8}

function Radio.place(player)
    return (KCPD.kit(player) or 0) >= 2 and chest or headset
end

return Radio
