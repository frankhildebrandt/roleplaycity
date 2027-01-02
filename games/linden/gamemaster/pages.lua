-- What each tab of the menu shows right now: its rows, the buttons for the chosen row and a hint. A button without an
-- act says why it does nothing.
local Figures = require("games.linden.cast.page")
local Gamepad = require("games.linden.gamepad")
local Orders = require("games.linden.gamemaster.orders")
local Scenes = require("games.linden.gamemaster.scenes")
local Text = require("games.linden.social.text")
local Pages = {}

local function pick(menu)
    for _, scene in ipairs(menu.view.inbox.direction.scenes) do
        if scene.id == menu.sheet.scene then return scene end
    end
end

-- Remember an order as the next step of the chosen scene.
local function keep(menu, order, why)
    local scene, button = pick(menu), {label = "In Szene merken"}
    if why or not scene then
        button.why = why or "Zuerst unter Szenen eine Szene öffnen."
    else
        button.act = function() menu:use("keep " .. scene.id, order()) end
    end
    return button
end

-- Name the key for the second button of a list, which has no row of its own.
local function second(button)
    return (Gamepad.used() and "X" or "Leertaste") .. "   " .. button.label
end

local function fill(menu, form)
    local why, scene = form.missing(), pick(menu)
    return {
        form = true, rows = form.rows(), hint = why or scene and "Szene: " .. scene.name,
        extra = keep(menu, form.order, why),
        main = {label = "Auslösen", why = why, act = not why and function() menu:use("run", form.order()) end or nil},
    }
end

local function left(entry)
    local seconds = math.max(0, math.ceil(entry.stop - clock.now()))
    return ("%d:%02d"):format(math.floor(seconds / 60), seconds % 60)
end

-- Rows cut a long text. The chosen one shows more of it in the hint.
local function more(text)
    return Text.length(text) > 40 and Text.short(text, 84) or nil
end

local function running(menu)
    local rows, list = {}, menu.view.inbox.direction.running
    for i, entry in ipairs(list) do
        local title, detail = Orders.describe(entry.order)
        rows[i] = {id = entry.key or entry.order.verb .. entry.by, title = title, detail = entry.by .. " · " .. detail,
                   value = entry.order.minutes and left(entry) or nil}
    end
    local entry, main = list[menu.at], nil
    if entry and entry.key then
        main = {label = "Beenden", act = function() menu:ask("stop " .. entry.key) end}
    elseif entry then
        main = {label = "Beenden", why = "Das kann nur die Person selbst beenden."}
    end
    local hide = {label = "Unsichtbar werden", act = function() menu:ask("run hide") end}
    for _, other in ipairs(list) do if other.key == "hide" then hide = nil end end
    return {rows = rows, main = main, extra = hide, empty = "Gerade läuft nichts.",
            hint = not entry and "Tab   Reiter wechseln" or entry.order.text and Text.short(entry.order.text, 84)}
end

-- The role somebody plays right now, or nothing.
local function played(menu)
    for _, entry in ipairs(menu.view.inbox.direction.running) do
        if entry.key == "role" then return entry.order end
    end
end

-- The clothes may have changed since the server sent the role, so a scene remembers those of the figure.
local function role(menu)
    local order = played(menu)
    if not order then return fill(menu, menu.sheet.forms.role) end
    local function present()
        return {verb = "role", name = order.name, age = order.age, look = menu.view.me.state.look}
    end
    return {
        rows = {{title = order.name, detail = order.age .. " Jahre", value = "Deine Rolle"}},
        main = {label = "Rolle beenden", act = function() menu:ask("stop role") end},
        extra = keep(menu, present), hint = "Nach dem Schließen ändert K dein Aussehen.",
    }
end

local function count(steps)
    return #steps == 0 and "Leer" or #steps == 1 and "1 Schritt" or #steps .. " Schritte"
end

-- The server gives the new scene the highest number.
local function create(menu, field)
    local name = Text.trim(field.value)
    menu:ask("scene " .. name, function()
        for _, scene in ipairs(menu.view.inbox.direction.scenes) do
            if scene.name == name then menu.sheet.scene = scene.id end
        end
        field.value, menu.inside = "", true
        menu:go(1)
    end)
end

local function overview(menu)
    local draft, rows = menu.sheet.forms.scene, {menu.sheet.forms.scene}
    for _, scene in ipairs(menu.view.inbox.direction.scenes) do
        rows[#rows + 1] = {id = scene.id, title = scene.name, detail = count(scene.steps),
                           value = scene.id == menu.sheet.scene and "Gewählt" or nil, open = function()
            menu.sheet.scene, menu.inside = scene.id, true
            menu:go(1)
        end}
    end
    local row, main = rows[menu.at], nil
    if row == draft then
        local ready = Text.valid(draft.field.value, Scenes.name)
        main = {label = "Anlegen", why = not ready and "Der Name fehlt." or nil,
                act = ready and function() create(menu, draft.field) end or nil}
    elseif row then
        main = {label = "Öffnen", act = row.open}
    end
    return {rows = rows, pinned = 1, main = main, empty = "Noch keine Szenen."}
end

-- The first row stands for the scene itself. Deleting it takes a second press.
local function delete(menu, scene)
    if not menu.sure then return {label = "Szene löschen", act = function() menu.sure = true end} end
    return {label = "Wirklich löschen?", danger = true, act = function()
        menu:ask("remove " .. scene.id, function()
            menu.sheet.scene = nil
            menu:go(1)
        end)
    end}
end

local function detail(menu, scene)
    local rows = {{title = scene.name, detail = ("%d von %d Schritten"):format(#scene.steps, Scenes.steps)}}
    for i, step in ipairs(scene.steps) do
        local title, about = "Unbekannter Schritt", "Stammt aus einer anderen Version"
        if step.order then title, about = Orders.describe(step.order) end
        rows[i + 1] = {id = step.line, title = title, detail = about}
    end
    local page = {rows = rows, pinned = 1, empty = "Noch keine Schritte.", back = function()
        menu.inside = false
        menu:go(1)
    end}
    local step = scene.steps[menu.at - 1]
    if not step then
        page.extra = delete(menu, scene)
    else
        local target = ("%d %d %s"):format(scene.id, menu.at - 1, step.line)
        page.extra = {label = "Entfernen", act = function() menu:ask("cut " .. target) end}
        page.main = {label = "Auslösen", why = not step.order and "Dieser Schritt ist hier unbekannt." or nil,
                     act = step.order and function() menu:ask("play " .. target) end or nil}
    end
    page.hint = menu.sure and "Alle Schritte der Szene gehen verloren." or second(page.extra)
    return page
end

local function scenes(menu)
    local scene = menu.inside and pick(menu)
    return scene and detail(menu, scene) or overview(menu)
end

local function log(menu)
    local rows = {}
    for i, entry in ipairs(menu.view.inbox.direction.log) do
        rows[i] = {title = entry.deed, detail = os.date("%d.%m.%Y %H:%M", entry.at) .. " · " .. entry.name}
    end
    local row = rows[menu.at]
    return {rows = rows, empty = "Noch keine Einträge.", hint = row and more(row.title) or nil}
end

local direction = {
    {"Läuft", running},
    {"Durchsage", function(menu) return fill(menu, menu.sheet.forms.notice) end},
    {"Himmel", function(menu) return fill(menu, menu.sheet.forms.sky) end},
    {"Rolle", role}, {"Szenen", scenes}, {"Protokoll", log},
}

-- The tabs somebody may use, each with its title and what builds it.
function Pages.of(inbox)
    local list = {unpack(inbox.direction and direction or {})}
    if inbox.cast then list[#list + 1] = {"Figuren", Figures} end
    return list
end

return Pages
