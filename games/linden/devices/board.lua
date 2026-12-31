-- The two public boards share one app: Rooftalk with short news and hearts, and the ads of the Ledger with the
-- number of their author.
local Phonebook = require("games.linden.social.phonebook")
local Text = require("games.linden.social.text")
local Field = require("games.linden.devices.field")
local Icons = require("games.linden.devices.icons")
local People = require("games.linden.devices.people")
local Widgets = require("games.linden.devices.widgets")
local Board = {}

local function measure(ui, post, w)
    if post.width == w then return end
    post.width, post.lines = w, Text.wrap(post.text, ui.fonts.body, 17, w - 24)
    post.height = 88 + #post.lines * 21
end

local function footer(ui, kind, post, view, x, y, w)
    if kind.likes then
        Icons.round(ui, "@like " .. post.id, "heart", x + 24, y, 15, ui.theme.panel, post.liked and 0xe0584c or ui.theme.soft)
        ui:text(tostring(post.count), x + 46, y, 16, ui.theme.soft, 40)
        ui:button("@reply " .. post.id, "Antworten", x + 76, y - 15, 94, 30, ui.theme.panel, ui.theme.accent)
    elseif not post.mine then
        ui:button("@write " .. post.id, "Schreiben", x + 8, y - 15, 104, 30, ui.theme.panel, ui.theme.accent)
        ui:button("@call " .. post.id, "Anrufen", x + 118, y - 15, 88, 30, ui.theme.panel, ui.theme.accent)
    end
    if post.mine or view.inbox.admin then
        ui:button("@delete " .. post.id, "Löschen", x + w - 80, y - 15, 76, 30, ui.theme.paper, ui.theme.danger)
    end
end

local function draw(ui, kind, post, view, x, y, w)
    overlay.rect(x, y, w, post.height - 8, 14, ui.theme.panel)
    People.face(ui, {name = post.name, number = post.number or tostring(#post.name * 7 + post.name:byte())}, x + 24, y + 23, 14)
    ui:text(post.name, x + 46, y + 16, 17, ui.theme.ink, w - 60, nil, "bold")
    ui:text(Widgets.age(post.at) .. (post.number and "   ·   " .. post.number or ""), x + 46, y + 33, 14, ui.theme.soft, w - 60)
    for i, line in ipairs(post.lines) do ui:text(line, x + 12, y + 54 + (i - 1) * 21, 17, ui.theme.ink, w - 22) end
    footer(ui, kind, post, view, x, y + post.height - 28, w)
end

-- Posts differ in height. Scrolling goes from post to post and stops when the last one is fully visible.
local function posts(ui, kind, board, view, hud, top)
    local x, w = Widgets.column(ui)
    local space, total = ui.h - 34 - top, 0
    local most = #board.list
    for i = #board.list, 1, -1 do
        measure(ui, board.list[i], w)
        total = total + board.list[i].height
        if total <= space then most = i - 1 end
    end
    hud.scroll = math.max(0, math.min(hud.scroll, most, math.max(0, #board.list - 1)))
    ui:clip(0, top, ui.w, space)
    local y = top
    for i = hud.scroll + 1, #board.list do
        if y >= top + space then break end
        draw(ui, kind, board.list[i], view, x, y, w)
        y = y + board.list[i].height
    end
    overlay.unclip()
end

local function composer(ui, kind, board, time)
    local x, w = Widgets.column(ui)
    local y = Field.draw(ui, board.writing, x, 97, w, 6, kind.hint, time) + 10
    ui:text(kind.note, ui.w / 2, y + 8, 15, ui.theme.soft, w, "center")
    Widgets.quiet(ui, "@cancel", "Abbrechen", x, y + 26, (w - 10) / 2, 42)
    ui:button("@publish", board.pending and "Wird gesendet ..." or "Veröffentlichen", x + (w + 10) / 2, y + 26, (w - 10) / 2, 42,
        board.pending and ui.theme.soft or nil)
end

-- Ask again if the first request got lost behind too many others.
local function load(view, hud, name)
    local board = view.inbox.boards[name]
    if board.ready or clock.now() - (board.asked or -9) < 3 then return end
    board.asked = clock.now()
    hud:send("board " .. name)
end

local function publish(view, hud, name)
    local board = view.inbox.boards[name]
    if not board.writing or board.pending or not Text.valid(board.writing.value) then return end
    board.pending = true
    hud:send("write " .. name .. " " .. Text.trim(board.writing.value))
end

local function find(view, name, id)
    return id and view.inbox.boards[name].byID[tonumber(id)]
end

local function press(name, action, view, hud)
    local board = view.inbox.boards[name]
    local verb, id = action:match("^(%a+) ?(%d*)$")
    local post = find(view, name, id)
    if verb == "new" then board.writing = Field.new(Text.limit)
    elseif verb == "cancel" then board.writing = nil
    elseif verb == "publish" then publish(view, hud, name)
    elseif not post then return
    elseif verb == "like" then hud:send(("like %d %d"):format(post.id, post.liked and 0 or 1))
    elseif verb == "reply" then board.writing = Field.new(Text.limit, {value = "@" .. post.name .. " "})
    elseif verb == "delete" then hud:send("delete " .. post.id)
    elseif verb == "write" and Phonebook.open(view.inbox, post.number) then hud:show("thread", view, post.number)
    elseif verb == "call" and Phonebook.open(view.inbox, post.number) then hud:send("call " .. post.number) end
end

-- Build the screen of one board.
function Board.screen(name, kind)
    return {
        title = kind.title, label = kind.label, kind = kind.kind, icon = kind.icon, color = kind.color, ink = kind.ink, symbol = kind.symbol,
        open = function(view, hud)
            local board = view.inbox.boards[name]
            board.ready, board.asked, board.fresh = false, nil, nil
            load(view, hud, name)
        end,
        badge = function(inbox) return inbox.boards[name].fresh and 1 or 0 end,
        field = function(_, view) return not view.inbox.boards[name].pending and view.inbox.boards[name].writing end,
        draw = function(ui, view, hud, time)
            local board = view.inbox.boards[name]
            load(view, hud, name)
            if board.writing then return composer(ui, kind, board, time) end
            local x, w = Widgets.column(ui)
            ui:button("@new", kind.action, x, 97, w, 42)
            if not board.ready then return Widgets.empty(ui, "Einen Moment", "Die Beiträge werden geladen.", 220) end
            if #board.list == 0 then return Widgets.empty(ui, kind.empty, kind.invite, 220) end
            posts(ui, kind, board, view, hud, 149)
        end,
        press = function(action, view, hud) press(name, action, view, hud) end,
        submit = function(view, hud) publish(view, hud, name) end,
    }
end

return Board
