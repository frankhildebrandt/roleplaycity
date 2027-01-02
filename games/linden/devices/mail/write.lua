-- A mail in the making. Each answer has a draft of its own, and a draft stays until it is sent or thrown away.
local Address = require("games.linden.social.mail.address")
local Field = require("games.linden.devices.field")
local Limits = require("games.linden.social.mail.letter")
local Stack = require("games.linden.devices.stack")
local Text = require("games.linden.social.text")
local Widgets = require("games.linden.devices.widgets")
local Write = {}
local order = {"to", "subject", "body"}

local function blank(to, subject)
    return {
        to = Field.new(Address.most + #Address.domain, {only = "[%w@._-]", value = to}),
        subject = Field.new(Limits.subject, {value = subject}), body = Field.new(Limits.body),
        first = to .. "\n" .. subject .. "\n",
    }
end

-- Whether there is anything to continue. An untouched answer does not count.
function Write.begun(c, key)
    local draft = c.drafts[key]
    return draft ~= nil and draft.to.value .. "\n" .. draft.subject.value .. "\n" .. draft.body.value ~= draft.first
end

function Write.open(c, key, to, subject)
    if not Write.begun(c, key) then c.drafts[key] = blank(to or "", subject or "") end
    local draft = c.drafts[key]
    Stack.go(c, {name = "write", key = key, draft = draft, focus = draft[key == "new" and "to" or "body"]})
end

local function ready(draft)
    return Address.read(draft.to.value) and Limits.read(draft.subject.value, draft.body.value) ~= nil
end

function Write.draw(ui, top, c)
    local x, w = Widgets.column(ui)
    local draft, waiting = c.page.draft, c.store.pending == c.page.draft
    local function field(name, y, rows, hint)
        local active = draft[name]
        local bottom = Field.draw(ui, active, x, y, w, rows, hint, not waiting and c.page.focus == active and c.time or nil)
        ui:area("@field " .. name, x, y, w, bottom - y)
        return bottom + 8
    end
    local y = field("subject", field("to", top, 1, "An: Adresse"), 1, "Betreff")
    y = field("body", y, math.max(1, math.floor((ui.h - 92 - 18 - y) / 22)), "Deine Mail ...") + 2
    local half, go = (w - 10) / 2, ready(draft) and not waiting
    if c.page.sure then ui:button("@discard", "Wirklich verwerfen", x, y, half, 42, ui.theme.danger)
    else Widgets.quiet(ui, "@ask", "Verwerfen", x, y, half, 42) end
    ui:button("@send", waiting and "Wird gesendet ..." or "Senden", x + half + 10, y, half, 42,
        not go and ui.theme.quiet or nil, not go and ui.theme.soft or nil)
end

-- Enter begins a new line in the text and leaves the other fields.
function Write.submit(c)
    if c.store.pending == c.page.draft then return end
    local body = c.page.draft.body
    if c.page.focus ~= body then return Write.next(c) end
    if Text.length(body.value) < body.limit then body.value = body.value .. "\n" end
end

function Write.next(c)
    for i, name in ipairs(order) do
        if c.page.draft[name] == c.page.focus then
            c.page.focus = c.page.draft[order[i % #order + 1]]
            return
        end
    end
end

function Write.press(verb, value, c)
    local draft = c.page.draft
    if c.store.pending == draft then return end
    if verb == "field" then c.page.focus, c.page.sure = draft[value], nil
    elseif verb == "ask" then c.page.sure = true
    elseif verb == "discard" then
        c.drafts[c.page.key] = nil
        Stack.back(c)
    elseif verb == "send" and ready(draft) and not c.store.pending then
        local subject, body = Limits.read(draft.subject.value, draft.body.value)
        c.store.pending, draft.at = draft, clock.now()
        c.hud:send(("mail send %s\t%s\n%s"):format(Address.read(draft.to.value), subject, body))
    end
end

return Write
