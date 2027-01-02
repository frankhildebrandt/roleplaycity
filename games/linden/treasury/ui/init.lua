-- The tab "Wirtschaft" of the admin menu. It asks the server for what it shows and keeps asking while it is open. A change
-- goes out once, and a great one only after a second confirmation.
local Amounts = require("games.linden.treasury.ui.amounts")
local List = require("games.linden.treasury.ui.list")
local Overview = require("games.linden.treasury.ui.overview")
local Panel = require("games.linden.ui.panel")
local Phones = require("games.linden.payphone.ledger")
local Style = require("games.linden.treasury.ui.style")
local reasons = require("games.linden.treasury.inbox").reasons
-- Ask again every "pulse" seconds, and give a change "patience" seconds for its answer.
local Page = {pulse = 5, patience = 4, title = "Wirtschaft"}
local sections = {Overview, Overview.sources, Amounts, Amounts.till, Amounts.log, Phones}
local done = {set = "Geändert. Der neue Wert gilt sofort.", undo = "Zurückgenommen.", grant = "Gebucht."}

local function state(ui)
    ui.economy = ui.economy or {section = 1, scroll = 0, amount = "", asked = {}}
    return ui.economy
end

local function send(ui, text) ui.hud:send("admin money " .. text) end

-- Fetch a page that is missing or old.
local function ask(ui, page, name)
    local now = clock.now()
    if now - (page.asked[name] or -Page.pulse) < Page.pulse then return end
    page.asked[name] = now
    send(ui, name)
end

local function open(ui, page, section)
    page.section, page.scroll, page.index, page.amount, page.confirm, page.note = section, 0, nil, "", nil, nil
    page.asked = {}
end

-- Take in the answer to a change.
local function answered(ui, page, money)
    if page.pending and page.pending.replies ~= money.replies then
        local result = money.reply.result
        page.pending, page.asked = nil, {}
        if sections[page.section].page then page.index, page.scroll = nil, 0 end
        if result == "done" then page.amount, page.note = "", done[money.reply.verb]
        else page.note = reasons[result] or reasons.invalid end
    elseif page.pending and clock.now() - page.pending.at > Page.patience then
        page.pending, page.asked, page.note = nil, {}, "Keine Antwort. Bitte prüfe, ob die Änderung angekommen ist."
    end
end

-- The rows of the section, the place for them and what the button does.
local function content(page, money)
    local section = sections[page.section]
    local data = not section.page and {} or money.pages[section.page]
    local rows = data and section.rows and section.action and section.rows(page, data) or {}
    if data and data.more then rows[#rows + 1] = {title = "Ältere Einträge laden", older = true} end
    return section, data, rows
end

local function action(page, section, rows, view)
    if not section.action then return end
    local row = rows[page.index]
    if row and row.older then row = nil end
    return section.action(page, row, view)
end

local function change(ui, page, money, command, great)
    if not command or page.pending then return end
    if great and page.confirm ~= command then
        page.confirm, page.note = command, nil
        return
    end
    if great and command:sub(1, 4) == "set " then command = command .. " sure" end
    page.confirm, page.note, page.pending = nil, nil, {replies = money.replies, at = clock.now()}
    send(ui, command)
end

-- Digits, a comma and a leading minus.
local function typed(page)
    local text = page.amount
    if input.pressed(key.backspace) or input.repeated(key.backspace) then text = text:sub(1, -2) end
    while true do
        local code = input.codepoint()
        if code == 0 then break end
        local char = code < 128 and not input.command() and string.char(code == 46 and 44 or code) or ""
        if #text < 10 and (char:match("^[%d,]$") or char == "-" and text == "") then text = text .. char end
    end
    if text ~= page.amount then page.amount, page.confirm, page.note = text, nil, nil end
end

local function body(l, section, view)
    if section.header and view then
        local used = l.small and 54 or 94
        return Panel.rect(l.body.x, l.body.y + used, l.body.w, l.body.h - used)
    end
    return l.body
end

-- Esc first takes back a question or what was typed.
function Page.back(ui)
    local page = state(ui)
    if not page.confirm and page.amount == "" then return false end
    if page.confirm then page.confirm = nil else page.amount = "" end
    return true
end

local function hit(area) return input.clicked(0) and Panel.hit(area, input.position()) end

local function update(ui, page, money)
    answered(ui, page, money)
    ask(ui, page, "view")
    local name = sections[page.section].page
    if name and name ~= "view" and page.scroll == 0 and not page.index then ask(ui, page, name) end
    if money.pages.view then money.alarm = nil end
end

function Page.control(ui, menu, view)
    local page, money = state(ui), view.inbox.money
    local l = Style.layout(#menu.tabs, #sections)
    update(ui, page, money)
    for i, area in ipairs(menu.tabs) do if hit(area) then return ui:select(i) end end
    if hit(l.back) then
        if not page.confirm then return true end
        page.confirm = nil
    end
    for i, area in ipairs(l.sections) do if hit(area) then return open(ui, page, i) end end
    local section, data, rows = content(page, money)
    if not data then return end
    if section.control then return section.control(page, l.body, data, l.small) end
    if not section.action then return end
    if section.field then typed(page) end
    local before = page.index
    local row = List.control(page, rows, body(l, section, money.pages.view), l.small)
    if page.index ~= before then page.confirm, page.note = nil, nil if section == Amounts then page.amount = "" end end
    if not row and page.amount == "" and input.pressed(key.enter) then row = rows[page.index] end
    if row and row.older then
        return send(ui, section.page .. " " .. rows[#rows - 1].item.id)
    end
    local label, command, _, great = action(page, section, rows, money.pages.view)
    if label and (hit(l.next) or input.pressed(key.enter)) then change(ui, page, money, command, great) end
end

local function footer(ui, page, l, section, rows, view)
    local fonts, label, command, hint = ui.hud.fonts, action(page, section, rows, view)
    local size = l.small and 13 or 16
    if page.confirm and page.confirm == command then label, hint = "Ja, wirklich", "Bitte noch einmal bestätigen. " .. hint end
    local text = page.pending and "Warte auf den Server …" or page.note or hint or "F5 oder Esc zum Schließen"
    local width = l.w - 2 * l.pad
    if section.field then
        local field = Panel.rect(l.pad, l.back.y, math.min(320, l.back.x - l.pad - 12), l.back.h)
        overlay.rect(field.x, field.y, field.w, field.h, 9, Style.field)
        Panel.label(fonts.bold, page.amount .. (clock.now() % 1 < 0.6 and "|" or ""), field.x + 12, field.cy, l.small and 16 or 20,
            Style.paper, field.w - 24)
    end
    Panel.label(fonts.body, text, l.pad, l.note, size, (page.note or page.confirm) and Style.amber or Style.soft, width)
    Panel.button(fonts.bold, l.back, "Schließen", false, l.small)
    if label then Panel.button(fonts.bold, l.next, label, command and not page.pending, l.small) end
end

function Page.draw(ui, menu, tabs, tab, view)
    local page, money, fonts = state(ui), view.inbox.money, ui.hud.fonts
    local l = Style.layout(#menu.tabs, #sections)
    overlay.rect(0, 0, l.w, l.h, 0, Style.ground)
    Panel.label(fonts.serif, Page.title, l.pad, l.titleY, l.small and 23 or 32, Style.paper, l.x - 2 * l.pad)
    for i, area in ipairs(l.tabs) do
        local color = i == tab and Style.mint or Panel.hit(area, input.position()) and Style.paper or Style.soft
        Panel.label(fonts.bold, tabs[i], area.cx, area.cy - 1, l.small and 14 or 16, color, area.w - 8, "center")
        overlay.rect(area.x, area.y + area.h - 2, area.w, 2, 0, i == tab and Style.mint or Style.line)
    end
    for i, area in ipairs(l.sections) do Panel.button(fonts.bold, area, sections[i].title, i == page.section, l.small) end
    local section, data, rows = content(page, money)
    if not data then
        Panel.label(fonts.body, "Lade …", l.body.x, l.body.y + 20, 16, Style.soft, l.body.w)
    elseif section.draw then
        section.draw(page, fonts, l.body, data, l.small)
    else
        local area = section.header and section.header(fonts, l.body, money.pages.view, l.small) or l.body
        List.draw(fonts, page, rows, area, l.small)
        if #rows == 0 then Panel.label(fonts.body, "Noch keine Einträge.", area.x, area.y + 16, 16, Style.soft, area.w) end
    end
    footer(ui, page, l, section, rows, money.pages.view)
end

return Page
