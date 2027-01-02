local Actions = require("games.linden.economy.actions")
local Slots = require("games.linden.economy.slots")
local Shortcuts = {}
local actions = {"E", "F", "G", "Q", "U", "X"}

local function occupied()
    if input.command() or input.pressed(key.space) then return true end
    for _, action in ipairs(actions) do
        if input.pressed(string.byte(action)) then return true end
    end
end

-- An empty bar has no revision of its own. A weapon drawn from the bag still goes away with the one of the bag.
local function known(inbox, index)
    local state = index == 0 and inbox.economy and inbox.economy.state
    return inbox.keyRevision or state and state.revision
end

-- The digits 1 to 8 name a slot. Zero leaves the choice of the next weapon to the server. Modal screens have already
-- claimed their input, and a trade that just closed keeps the keys for a moment. A held key never repeats a use.
function Shortcuts.control(me, inbox, dispatch)
    if not me or not me.state or not inbox or inbox.paused or inbox.call or Actions.handsBusy(me, true) then return end
    if inbox.keysRest and clock.now() < inbox.keysRest then return end
    for index = 0, Slots.keys do
        if input.pressed(string.byte("0") + index) then
            local now, last = clock.now(), inbox.shortcut
            if occupied() or last and last.pending and now - last.at < 3 then return end
            local revision = known(inbox, index)
            if not revision then
                inbox.shortcut = {index = index, at = now, status = index == 0 and "unarmed" or "empty"}
                return
            end
            inbox.shortcut = {index = index, at = now, pending = true}
            return dispatch(("app econ %d %s"):format(revision, index == 0 and "draw" or "quick " .. index))
        end
    end
end

return Shortcuts
