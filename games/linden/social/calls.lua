local Terms = require("games.linden.payphone.terms")
local Calls = {}
Calls.__index = Calls

local function other(call, player)
    return call.caller == player and call.callee or call.caller
end

-- The number a member sees. Whoever calls a hotline never learns the number of the person who answers, and nobody learns
-- the one of somebody in a booth.
local function number(call, player)
    if call.booth and player == call.callee then return Terms.number end
    return player == call.caller and call.hotline or other(call, player).number
end

-- The phone of a person who uses a booth has nothing to do with the call, so their client hears that it is none of its.
local function tell(self, call, player, state)
    local booth = call.booth and player == call.caller
    self.send(player.id, ("call %s %s %d %s%s"):format(call.key, number(call, player),
        call.booth and not booth and 0 or other(call, player).id, state, booth and " booth" or ""))
end

-- `ended(member, number, out, missed, seconds)` hears about both sides of every finished call.
function Calls.new(send, ended)
    return setmetatable({send = send, ended = ended, sequence = 0}, Calls)
end

-- `hotline` is the number that was dialled instead of the one of the peer. `booth` belongs to a call from a public
-- telephone, its `ended(seconds)` hears about the end in place of the own phone.
function Calls:dial(player, peer, tick, hotline, booth)
    if player.call or peer.call then return self.send(player.id, "error busy") end
    self.sequence = self.sequence + 1
    local call = {caller = player, callee = peer, hotline = hotline, booth = booth, key = tostring(self.sequence), expires = tick + 25 * 60}
    player.call, peer.call = call, call
    tell(self, call, player, "outgoing")
    tell(self, call, peer, "incoming")
end

function Calls:accept(player, key)
    local call = player.call
    if not call or call.callee ~= player or call.key ~= key or call.live then return end
    call.live, call.expires, call.since = true, nil, clock.unix()
    for _, member in ipairs({call.caller, call.callee}) do
        member.state.device = 3
        tell(self, call, member, "live")
    end
end

-- On loudspeaker the phone moves from the ear in front of the face.
function Calls:loud(player, on)
    local call = player.call
    if not call or not call.live or call.booth and player == call.caller then return end
    player.state.device = on and 1 or 3
    call.loud = call.loud or {}
    call.loud[player] = on or nil
    tell(self, call, player, on and "speaker" or "ear")
    tell(self, call, other(call, player), on and "public" or "private")
end

-- People around a phone on loudspeaker hear both sides of the call.
function Calls.public(player)
    local call = player.call
    return call and call.live and call.loud and call.loud[player] or false
end

function Calls:finish(player, reason)
    local call = player.call
    if not call then return end
    local seconds = call.live and math.max(0, math.floor(clock.unix() - call.since)) or -1
    for _, member in ipairs({call.caller, call.callee}) do
        member.call, member.state.device = nil, member.device
        local out = member == call.caller
        if out and call.booth then call.booth.ended(seconds)
        else self.ended(member, number(call, member), out, not out and not call.live and reason ~= "rejected", seconds) end
        self.send(member.id, "ended " .. call.key .. " " .. reason)
    end
end

function Calls:hang(player, key)
    local call = player.call
    if not call or call.key ~= key then return end
    self:finish(player, not call.live and player == call.callee and "rejected" or "ended")
end

function Calls.line(player)
    local call = player.call
    if call and call.live then return call.key, other(call, player).id end
end

return Calls
