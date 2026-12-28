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

-- Modal screens have already claimed their input. A held key never repeats a use.
function Shortcuts.control(me, inbox, dispatch)
    if not me or not me.state or not inbox or inbox.paused or inbox.call or Actions.handsBusy(me) then return end
    for index = 1, Slots.keys do
        if input.pressed(string.byte("0") + index) then
            local now, last = clock.now(), inbox.shortcut
            if occupied() or last and last.pending and now - last.at < 3 then return end
            local revision = inbox.keyRevision
            if not revision then
                inbox.shortcut = {index = index, at = now, status = "empty"}
                return
            end
            inbox.shortcut = {index = index, at = now, pending = true}
            return dispatch(("app econ %d quick %d"):format(revision, index))
        end
    end
end

return Shortcuts
