local Money = require("games.linden.economy.money")

-- A fresh owner reply replaces every toggle. No permission is inferred from a name or public pose.
return function(inbox, data)
    if data == "off" then
        inbox.admin = nil
        return
    end
    local status, guard, mode, debug, revision, cash, version =
        data:match("^(%a+) ([01]) (%a+) ([01]) (%d+) (%d+) ([%w.%-]+)$")
    if not status or #revision > 12 or not Money.valid(tonumber(cash)) or #version > 40 then return end
    if mode ~= "off" and mode ~= "fly" and mode ~= "noclip" then return end
    if inbox.keyRevision then inbox.keyRevision = tonumber(revision) end
    inbox.admin = {
        status = status, immortal = guard == "1", mode = mode, debug = debug == "1",
        revision = revision, cash = tonumber(cash), version = version,
    }
end
