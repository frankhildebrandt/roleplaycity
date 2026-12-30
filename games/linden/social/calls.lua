local Calls = {}
Calls.__index = Calls

local function other(call, player)
    return call.caller == player and call.callee or call.caller
end

local function tell(self, call, player, state)
    self.send(player.id, ("call %s %s %s"):format(call.key, other(call, player).number, state))
end

function Calls.new(send)
    return setmetatable({send = send, sequence = 0}, Calls)
end

function Calls:dial(player, peer, tick)
    if player.call or peer.call then return self.send(player.id, "error busy") end
    self.sequence = self.sequence + 1
    local call = {caller = player, callee = peer, key = tostring(self.sequence), expires = tick + 25 * 60}
    player.call, peer.call = call, call
    tell(self, call, player, "outgoing")
    tell(self, call, peer, "incoming")
end

function Calls:accept(player, key)
    local call = player.call
    if not call or call.callee ~= player or call.key ~= key or call.live then return end
    call.live, call.expires = true, nil
    for _, member in ipairs({call.caller, call.callee}) do
        member.state.device = 3
        tell(self, call, member, "live")
    end
end

-- On loudspeaker the phone moves from the ear in front of the face.
function Calls:loud(player, on)
    local call = player.call
    if not call or not call.live then return end
    player.state.device = on and 1 or 3
    tell(self, call, player, on and "speaker" or "ear")
end

function Calls:finish(player, reason)
    local call = player.call
    if not call then return end
    for _, member in ipairs({call.caller, call.callee}) do
        member.call, member.state.device = nil, member.device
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
