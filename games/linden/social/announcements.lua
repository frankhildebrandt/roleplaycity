-- The announcements a phone has received and that are still valid. The notice only names the sender, the page behind it
-- shows the whole text.
local Notices = require("games.linden.social.notices")
local Text = require("games.linden.social.text")
local Wire = require("games.linden.records.wire")
local Announcements = {app = "announcement", actions = {}}

local function open(inbox, detail)
    local head, sender, text = unpack(Wire.split(detail, "\t"))
    local id, age = head:match("^(%d+) (%d+)$")
    if not id or not sender or not text or not Text.valid(sender) or not Text.valid(text) then return end
    inbox.announcements[id] = {sender = sender, text = text, at = clock.now() - tonumber(age)}
    inbox:notify(sender, "Durchsage", Announcements.app, id)
end

function Announcements.actions.announce(inbox, detail)
    local verb, data = detail:match("^(%l+) (.+)$")
    if verb == "open" then return open(inbox, data) end
    if verb ~= "drop" then return end
    inbox.announcements[data] = nil
    Notices.drop(inbox, Announcements.app, data)
end

-- The server repeats whatever is still valid, so old entries must not stay behind.
function Announcements.forget(inbox)
    Notices.drop(inbox, Announcements.app)
end

return Announcements
