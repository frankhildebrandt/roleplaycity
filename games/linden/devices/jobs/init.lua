-- The jobs on the tablet. Members find their duty, the hotline and the car pool, leaders their people, and the server
-- team sets up every job. A page draws itself with draw(ui, area, c) and may offer press(verb, value, c) and submit(c).
-- The context c holds what Stack needs, `jobs` from the inbox and `job`, the own one that the figure looks at.
local Own = require("games.linden.jobs.own")
local Rights = require("games.linden.jobs.rights")
local Rows = require("games.linden.devices.jobs.rows")
local Stack = require("games.linden.devices.stack")
local Widgets = require("games.linden.devices.widgets")
local Screen = {title = "Jobs", kind = "Dienst und Personal", icon = "jobs", color = 0x3b4a3f, ink = 0xe9dcb4, device = "tablet"}

local pages = {}
for _, name in ipairs({"mine", "list", "form", "job", "rank", "people", "person", "find", "doors", "cars", "log", "company", "stock",
                        "bills", "book", "shops", "money"}) do
    pages[name] = require("games.linden.devices.jobs." .. name)
end

-- Whether the rank in the own job on screen has a part in running a business.
local function runs(c)
    for _, right in ipairs(Rights) do if right.business and c.job and Rows.may(c, c.job.id, right.key) then return true end end
    return false
end

-- The first pages of each role. A leader manages the own job on screen, whose number belongs to the pages it opens.
local function tabs(c)
    local list = {}
    if c.job then list[1] = {name = "mine", title = #c.view.inbox.others > 0 and "Meine Jobs" or "Mein Job"} end
    if runs(c) then list[2] = {name = "company", job = c.job.id, title = "Betrieb"} end
    if c.jobs.role == "admin" then
        list[#list + 1] = {name = "list", title = "Alle Jobs"}
        list[#list + 1] = {name = "find", title = "Personen"}
        list[#list + 1] = {name = "log", job = 0, title = "Protokoll"}
    elseif c.job and c.job.rights.lead then
        list[#list + 1] = {name = "people", job = c.job.id, title = "Leute"}
        list[#list + 1] = {name = "find", job = c.job.id, title = "Einstellen"}
        list[#list + 1] = {name = "log", job = c.job.id, title = "Protokoll"}
    end
    return list
end

-- Which tab a stack began with. It can vanish while it is open, for example with the own job.
local function active(c, list)
    local first = c.pages and c.pages[1]
    for i, tab in ipairs(list) do
        if first and tab.name == first.name and tab.job == first.job then return i end
    end
end

local function open(c, tab)
    Stack.open(c, {name = tab.name, job = tab.job})
end

-- A page that names a right closes as soon as the rank loses it. Money only moves with the own rank, everything else the
-- server team may look at.
local function allowed(c, page)
    return not page.right or Rows.may(c, page.job, page.right) or c.jobs.role == "admin" and page.name ~= "money"
end

local function context(view, hud, time)
    local c = hud:sheet("jobs")
    c.view, c.hud, c.time, c.jobs = view, hud, time, view.inbox.jobs
    c.job = Own.find(view.inbox, c.chosen) or view.inbox.job
    c.store, c.prefix = c.jobs, "jobs"
    c.tabs = tabs(c)
    c.tab = active(c, c.tabs)
    if not c.tab and c.tabs[1] then open(c, c.tabs[1]) c.tab = 1 end
    while c.pages and not allowed(c, c.pages[#c.pages]) and Stack.back(c) do end
    c.page = c.pages and c.pages[#c.pages]
    return c
end

function Screen.available(view)
    local inbox = view.inbox
    return inbox ~= nil and inbox.jobs ~= nil and (inbox.job ~= nil or inbox.jobs.role == "admin")
end

-- Ask again for everything after the tablet was put away. A wage has grown meanwhile, and nobody tells a tablet in the pocket.
function Screen.open(view)
    if view.inbox then view.inbox.jobs.answers = {} end
end

function Screen.back(hud)
    local c = hud:sheet("jobs")
    return c.pages and Stack.back(c) and "jobs" or "home"
end

function Screen.field(hud, view)
    local c = context(view, hud)
    return c.page and c.page.focus
end

function Screen.draw(ui, view, hud, time)
    local c, top = context(view, hud, time), 96
    if not c.page then return Widgets.empty(ui, "Kein Job", "Frag bei der Leitung nach.", 200) end
    if #c.pages == 1 and #c.tabs > 1 then
        local names = {}
        for i, tab in ipairs(c.tabs) do names[i] = tab.title end
        top = Widgets.tabs(ui, names, c.tab, top)
    end
    pages[c.page.name].draw(ui, {x = 26, y = top, w = ui.w - 52, h = ui.h - 40 - top}, c)
    Stack.toast(ui, c, "Gespeichert und protokolliert.", Screen)
end

-- The first tap on a button that asks for certainty only marks it, see Parts.confirm.
local function sure(c, action)
    if c.page.sure == action then c.page.sure = nil return true end
    c.page.sure = action
    return false
end

function Screen.press(action, view, hud)
    local c = context(view, hud)
    if not c.page then return end
    local verb, value = action:match("^(%l+) ?(.*)$")
    if c.page.sure ~= action then c.page.sure = nil end
    if verb == "tab" then return open(c, c.tabs[tonumber(value)]) end
    local page = pages[c.page.name]
    if page.confirm and page.confirm[verb] and not sure(c, action) then return end
    if page.press then page.press(verb, value, c) end
end

function Screen.submit(view, hud)
    local c = context(view, hud)
    if c.page and pages[c.page.name].submit then pages[c.page.name].submit(c) end
end

return Screen
