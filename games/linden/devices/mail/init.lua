-- Packet Row, the mail on phone and tablet. A page draws itself with draw(ui, top, c) and may offer press(verb, value, c),
-- submit(c) and next(c). The context c holds what Stack needs, the drafts and the address they belong to.
local Field = require("games.linden.devices.field")
local Inbox = require("games.linden.social.mail.inbox")
local Stack = require("games.linden.devices.stack")
local Widgets = require("games.linden.devices.widgets")
local Mail = {title = "Packet Row", kind = "E-Mail", icon = "mail", color = 0x8f2f2a, ink = 0xf4e1c4}

local pages = {}
for _, name in ipairs({"claim", "list", "letter", "write", "account"}) do
    pages[name] = require("games.linden.devices.mail." .. name)
end

local names = {"Eingang", "Gesendet", "Konto"}
local function start(c, tab)
    c.tab = tab
    Stack.open(c, tab == 3 and {name = "account"} or {name = "list", folder = tab == 1 and "in" or "out"})
end

-- A sent draft is gone. All others wait here until the game ends, or until the figure begins anew with another address.
local function tidy(c)
    for key, draft in pairs(c.drafts) do
        if draft.sent then
            c.drafts[key] = nil
            if c.pages and c.pages[#c.pages].draft == draft then Stack.back(c) end
        end
    end
end

local function context(view, hud, time)
    local c = hud:sheet("mail")
    c.view, c.hud, c.time, c.store, c.prefix = view, hud, time, view.inbox.mail, "mail"
    local address = c.store.address
    if address == nil then return end
    if c.owner ~= address then c.owner, c.drafts, c.pages = address, {}, nil end
    Inbox.expire(view.inbox)
    tidy(c)
    if not address then
        if not c.pages then Stack.open(c, {name = "claim"}) end
    elseif not c.pages then start(c, 1) end
    c.page = c.pages[#c.pages]
    return c
end

function Mail.badge(inbox) return inbox.mail.unread end

function Mail.open(_, hud, from)
    if from.app ~= "mail" then hud:sheet("mail").pages = nil end
end

function Mail.back(hud, view)
    local c = context(view, hud)
    return c and Stack.back(c) and "mail" or "home"
end

-- While a mail is on its way its draft is locked. The keyboard still belongs to it, otherwise a letter would be a shortcut.
local locked = Field.new(0)
function Mail.field(hud, view)
    local c = context(view, hud)
    if not c then return end
    return c.page.draft and c.store.pending == c.page.draft and locked or c.page.focus
end

function Mail.draw(ui, view, hud, time)
    local c, top = context(view, hud, time), 97
    if not c then return Widgets.empty(ui, "Einen Moment", "Dein Postfach wird geladen.", 220) end
    if #c.pages == 1 and c.store.address then top = Widgets.tabs(ui, names, c.tab, top) end
    pages[c.page.name].draw(ui, top, c)
end

function Mail.press(action, view, hud)
    local c = context(view, hud)
    if not c then return end
    local verb, value = action:match("^(%l+) ?(.*)$")
    if verb == "tab" then return start(c, tonumber(value)) end
    pages[c.page.name].press(verb, value, c)
end

function Mail.submit(view, hud)
    local c = context(view, hud)
    if c and pages[c.page.name].submit then pages[c.page.name].submit(c) end
end

function Mail.next(view, hud)
    local c = context(view, hud)
    if c and pages[c.page.name].next then pages[c.page.name].next(c) end
end

return Mail
