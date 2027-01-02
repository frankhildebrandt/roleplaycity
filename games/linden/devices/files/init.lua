-- Rookfold Files: the duty files on the tablet of the police and the clinic. Its pages lie on a stack that belongs to the
-- shift, so the tablet opens where it was put away. A page may offer:
--   request(page), place(page)   what it asks the server for and where the inbox keeps the answer
--   draw(ui, area, c)            c is the context below, c.data the answer
--   press(verb, value, c)        submit(c) for Enter        next(c) for Tab
local Kinds = require("games.linden.records.kinds")
local Own = require("games.linden.jobs.own")
local Icons = require("games.linden.devices.icons")
local Screen = {title = "Rookfold Files", label = "Rookfold", kind = "Dienstakte", icon = "files", color = 0x1e3032,
                ink = 0xe39c54, device = "tablet"}

local pages = {}
for _, name in ipairs({"overview", "calls", "people", "person", "note", "phone", "list", "record", "edit", "ticket", "jail",
                        "register", "keepers", "exhibits", "exhibit", "yard", "tow", "chat", "log"}) do
    pages[name] = require("games.linden.devices.files." .. name)
end

local sections = {
    {name = "overview", title = "Lage", icon = "pin"},
    {name = "calls", title = "Einsätze", icon = "rescue"},
    {name = "people", title = "Personen", icon = "contacts"},
    {name = "list", kind = "journal"}, {name = "list", kind = "report"}, {name = "list", kind = "case"},
    {name = "list", kind = "warrant"},
    {name = "jail", title = "Haft", icon = "lock", department = 1},
    {name = "ticket", title = "Bußgeld", icon = "coin", department = 1},
    {name = "register", title = "Register", icon = "ledger", department = 1},
    {name = "exhibits", title = "Asservate", icon = "bag", department = 1},
    {name = "yard", title = "Abschleppen", icon = "berth", department = 1},
    {name = "chat", title = "Dienstchat", icon = "messages"},
    {name = "log", title = "Protokoll", icon = "list", right = "log"},
}

local Context = {}
Context.__index = Context

local function context(view, hud, time)
    local files = view.inbox.files
    if #files.pages == 0 then files.pages[1] = {name = "overview"} end
    local page, mine = files.pages[#files.pages], nil
    for _, unit in ipairs(files.units or {}) do if unit.number == view.inbox.number then mine = unit end end
    return setmetatable({view = view, hud = hud, files = files, time = time, page = page, screen = pages[page.name],
                         department = Own.base(view), unit = mine}, Context)
end

function Context:may(right)
    return Own.may(self.view, right)
end

function Context:send(message)
    self.hud:send("file " .. message)
end

local function turn(self)
    self.hud.scroll, self.page = 0, self.files.pages[#self.files.pages]
    self.page.focus, self.page.sure = nil, nil
    self.screen = pages[self.page.name]
end

function Context:go(page)
    table.insert(self.files.pages, page)
    turn(self)
end

function Context:back()
    if #self.files.pages > 1 then table.remove(self.files.pages) end
    turn(self)
end

-- There is one draft at a time. Whoever starts another one finds the open one first.
function Context:write(draft)
    if self.files.draft then
        self.files.note = {text = "Erst diesen Entwurf speichern oder verwerfen.", at = clock.now()}
    end
    self.files.draft = self.files.draft or draft
    self:go(self.files.draft)
end

-- True for the second tap on the same button.
function Context:sure(id)
    if self.page.sure == id then self.page.sure = nil return true end
    self.page.sure = id
    return false
end

-- Ask for what the page shows: at first, after a change by anybody, and again if an answer got lost.
local function refresh(c)
    local request = c.screen.request and c.screen.request(c.page)
    if not request then return end
    local files, data = c.files, c.files.answers[c.screen.place(c.page)]
    local fits = data and data.request == request
    if fits or c.screen.patient then c.data = data end
    if fits and not data.stale then return end
    local pause = request == files.asked and not fits and 3 or 0.5
    if clock.now() - (files.at or -9) < pause then return end
    files.asked, files.at = request, clock.now()
    c:send(request)
end

local outcomes = {}

-- A new record takes the place of its draft, a changed one already lies below it.
function outcomes.saved(c, id)
    c.files.draft = nil
    if c.page.name ~= "edit" then return end
    c:back()
    if c.page.name ~= "record" or c.page.id ~= id then c:go({name = "record", id = id}) end
end

function outcomes.deleted(c, id)
    if c.page.name == "record" and c.page.id == id then c:back() end
end

function outcomes.issued(c, number)
    if c.page.name ~= "ticket" then return end
    c.page.counts, c.page.discount = {}, 0
    if #c.files.pages > 1 then c:back() else c:go({name = "person", number = number}) end
end

function outcomes.towed(c)
    if c.page.name == "tow" then c:back() end
end

function outcomes.refused(c, reason)
    if c.screen.refuse then c.screen.refuse(c, reason)
    elseif reason == "gone" and c.screen.request then c:back() end
end

local function settle(c)
    local outcome = c.files.outcome
    c.files.outcome = nil
    for name, value in pairs(outcome or {}) do outcomes[name](c, value) end
end

local function shown(c, section)
    if section.kind and not Kinds[section.kind].departments[c.department] then return false end
    return (section.department or c.department) == c.department and (not section.right or c:may(section.right))
end

local function sidebar(ui, c)
    local x, y, w = 14, 96, 158
    local first, count = c.files.pages[1], 0
    for _, section in ipairs(sections) do if shown(c, section) then count = count + 1 end end
    local step = math.min(37, (ui.h - 36 - y - (c.files.draft and 38 or 0)) / count)
    for i, section in ipairs(sections) do
        if shown(c, section) then
            local kind = Kinds[section.kind]
            local active = first.name == section.name and first.kind == section.kind
            local hot, middle = ui:area("@go " .. i, x, y, w, step - 3), y + (step - 3) / 2
            if active or hot then overlay.rect(x, y, w, step - 3, 10, active and Screen.color or ui.theme.hover) end
            Icons.draw(kind and kind.icon or section.icon, x + 20, middle, 18, active and Screen.ink or ui.theme.soft)
            ui:text(kind and kind.name or section.title, x + 38, middle, 16, active and 0xffffff or ui.theme.ink, w - 46, nil, "bold")
            if section.name == "chat" then Icons.badge(ui, c.files.unread or 0, x + w - 16, middle) end
            y = y + step
        end
    end
    if c.files.draft and c.page ~= c.files.draft then ui:button("@draft", "Zum Entwurf", x, y + 4, w, 32, Screen.color, Screen.ink) end
    overlay.rect(x + w + 12, 86, 1, ui.h - 112, 0, ui.theme.stroke)
end

-- A short answer of the server, in the free part of the header.
local function toast(ui, c)
    local note = c.files.note
    if not note or clock.now() - note.at > 4 then return end
    local w = math.min(ui.w - 270, ui.fonts.bold:width(note.text, 16, 0) + 32)
    overlay.rect(ui.w - 64 - w, 40, w, 34, 11, Screen.color)
    ui:text(note.text, ui.w - 64 - w / 2, 57, 16, 0xffffff, w - 20, "center", "bold")
end

function Screen.available(view)
    local base = Own.base(view)
    return (base == 1 or base == 2) and Own.may(view, "apps")
end

function Screen.badge(inbox)
    return inbox.files.unread or 0
end

function Screen.back(_, view)
    local files = view.inbox.files
    if #files.pages < 2 then return "home" end
    table.remove(files.pages)
    return "files"
end

function Screen.field(hud, view)
    return view.inbox.files.pages[1] and context(view, hud).page.focus
end

function Screen.draw(ui, view, hud, time)
    local c = context(view, hud, time)
    settle(c)
    refresh(c)
    local a = {x = 198, y = 96, w = ui.w - 220, h = ui.h - 132}
    sidebar(ui, c)
    c.screen.draw(ui, a, c)
    toast(ui, c)
end

local function open(c, section)
    c.files.pages = {{name = section.name, kind = section.kind}}
    turn(c)
end

local common = {}

function common.go(value, c)
    local section = sections[tonumber(value)]
    if section and shown(c, section) then open(c, section) end
end

function common.draft(_, c)
    if not c.files.draft then return end
    c.files.pages = {c.files.pages[1], c.files.draft}
    turn(c)
end

function common.read(value, c) c:go({name = "record", id = tonumber(value)}) end
function common.person(value, c) c:go({name = "person", number = value}) end

function Screen.press(action, view, hud)
    local c = context(view, hud)
    local verb, value = action:match("^(%l+) ?(.*)$")
    if c.page.sure ~= action then c.page.sure = nil end
    local picked = c.page.pick and (verb == "read" or verb == "person")
    if common[verb] and not picked then return common[verb](value, c) end
    c.data = c.screen.place and c.files.answers[c.screen.place(c.page)]
    if c.screen.press then c.screen.press(verb, value, c, action) end
end

function Screen.submit(view, hud)
    local c = context(view, hud)
    if c.screen.submit then c.screen.submit(c) end
end

function Screen.next(view, hud)
    local c = context(view, hud)
    if c.screen.next then c.screen.next(c) end
end

return Screen
