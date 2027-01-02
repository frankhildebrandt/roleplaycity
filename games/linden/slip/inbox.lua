-- The answers to somebody who slipped a thing into the bags of somebody else. The receiver never gets a message.
local remark = require("games.linden.trade.remark")
local Inbox = {}
local refusals = {
    wait = "Warte einen Moment, bevor du es wieder versuchst.", offline = "Die Person ist nicht mehr da.",
    far = "Geh näher heran.", busy = "Das geht gerade nicht.", changed = "Das hast du dort nicht mehr.",
    bag = "Ganze Taschen gehen nur über den Handel.", full = "Da passt nichts mehr hinein.",
    seen = "Steck es zuerst in eine Tasche. So sieht es jeder.",
    error = "Speichern fehlgeschlagen. Nichts zugesteckt.", invalid = "Das geht hier nicht.",
}

-- An open inventory reads the own bags again after every new "inbox.slipped".
function Inbox.receive(inbox, data)
    local action, detail = data:match("^(%l+) (.+)$")
    if action == "done" then
        inbox.slipped = {}
        remark(inbox, "Zugesteckt: " .. detail)
    elseif action == "refused" then
        remark(inbox, refusals[detail])
    end
end

return Inbox
