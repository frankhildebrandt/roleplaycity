-- The overview: how much money there is, whether the books agree with it, what looks unusual, and the last days.
local Chart = require("games.linden.treasury.ui.chart")
local Flows = require("games.linden.treasury.flows")
local List = require("games.linden.treasury.ui.list")
local Panel = require("games.linden.ui.panel")
local Style = require("games.linden.treasury.ui.style")
local Overview = {title = "Übersicht", page = "view"}

-- Boxes with one number each, side by side.
function Overview.tiles(fonts, area, tiles, small)
    local gap, height = small and 4 or 10, small and 46 or 78
    local width = (area.w - gap * (#tiles - 1)) / #tiles
    for i, tile in ipairs(tiles) do
        local r, pad = Panel.rect(area.x + (i - 1) * (width + gap), area.y, width, height), small and 7 or 14
        overlay.rect(r.x, r.y, r.w, r.h, 8, Style.field)
        if tile.warning then overlay.rect(r.x, r.y + 7, 3, r.h - 14, 2, Style.amber) end
        local size = small and 11 or 14
        Panel.label(fonts.body, tile.title, r.x + pad, r.y + r.h * 0.2, size, Style.soft, r.w - 2 * pad)
        Panel.label(fonts.bold, tile.value, r.x + pad, r.y + r.h * 0.5, small and 14 or 22, tile.warning and Style.amber or Style.paper, r.w - 2 * pad)
        Panel.label(fonts.body, tile.detail, r.x + pad, r.y + r.h * 0.81, size, Style.soft, r.w - 2 * pad)
    end
    local used = height + (small and 8 or 16)
    return Panel.rect(area.x, area.y + used, area.w, area.h - used)
end

local texts = {}

function texts.unknown(alert)
    local parts = {}
    if alert.came > 0 then parts[1] = "+ " .. Style.euros(alert.came) end
    if alert.went > 0 then parts[#parts + 1] = "- " .. Style.euros(alert.went) end
    return Style.day(alert.day) .. " Geld ohne Quelle: " .. table.concat(parts, ", ") .. ". Fehler oder Betrug prüfen."
end

function texts.city(alert)
    return "Die Stadtkasse reicht nicht für die offenen Löhne. Es fehlen " .. Style.euros(alert.cents) .. "."
end

local function jump(word)
    return function(alert)
        local source = Flows[alert.source]
        return ("%s: heute %s %s, sonst im Mittel %s am Tag."):format(source and source.title or alert.source,
            Style.round(alert.cents), word, Style.round(alert.usual))
    end
end
texts.came, texts.went = jump("entstanden"), jump("verschwunden")

function Overview.describe(alert)
    return texts[alert.kind] and texts[alert.kind](alert) or "Unbekannter Hinweis"
end

-- At most three hints, in a small window one. The rest is a number.
local function hints(fonts, area, alerts, small)
    local size, step = small and 13 or 16, small and 18 or 26
    local count = math.min(#alerts, small and 1 or 3)
    for i = 1, count do
        local text, y = Overview.describe(alerts[i]), area.y + (i - 0.5) * step
        if i == count and #alerts > count then text = text .. ("  (+%d weitere)"):format(#alerts - count) end
        overlay.circle(area.x + 5, y, 4, Style.amber)
        Panel.label(fonts.bold, text, area.x + 18, y, size, Style.amber, area.w - 18)
    end
    if count == 0 then
        Panel.label(fonts.body, "Keine Auffälligkeiten.", area.x, area.y + step / 2, size, Style.soft, area.w)
        count = 1
    end
    local used = count * step + (small and 4 or 12)
    return Panel.rect(area.x, area.y + used, area.w, area.h - used)
end

function Overview.draw(_, fonts, area, view, small)
    local today = view.days[view.day] or {came = 0, went = 0}
    local sum = view.cash + view.bank + view.till
    local check = {title = "Abgleich", value = "Stimmt", detail = "Bücher und Umlauf gleich"}
    if not view.difference then check.value, check.detail, check.warning = "Offen", "Nicht alle Dateien gelesen", true
    elseif view.difference ~= 0 then check.value, check.detail, check.warning = Style.euros(view.difference), "Abweichung zum Umlauf", true end
    area = Overview.tiles(fonts, area, {
        {title = "Geld im Umlauf", value = Style.round(sum), detail = "Organisationen " .. Style.round(view.till)},
        {title = "Bei Figuren", value = Style.round(view.cash + view.bank), detail = "davon bar " .. Style.round(view.cash)},
        {title = "Heute", value = (today.came < today.went and "- " or "+ ") .. Style.round(math.abs(today.came - today.went)),
         detail = "+ " .. Style.round(today.came) .. "  - " .. Style.round(today.went)},
        check,
    }, small)
    Chart.draw(fonts, hints(fonts, area, view.alerts, small), view, small)
end

-- What each source brought or took within one span of days.
local Sources = {title = "Quellen", page = "view", spans = {"Heute", "7 Tage", "30 Tage", "Seit Beginn"}}

function Sources.rows(page, view)
    local column, list = 2 * (page.span or 1) - 1, {}
    for _, flow in ipairs(view.flows) do
        local came, went, source = flow.sums[column], flow.sums[column + 1], Flows[flow.source]
        if came + went > 0 then
            list[#list + 1] = {title = source and source.title or flow.source, came = came, went = went,
                               warning = flow.source == "unknown"}
        end
    end
    table.sort(list, function(a, b)
        if a.warning ~= b.warning then return a.warning end
        if a.came + a.went ~= b.came + b.went then return a.came + a.went > b.came + b.went end
        return a.title < b.title
    end)
    return list
end

local function chips(area, small)
    local width, height, list = math.min(130, area.w / 4 - 6), small and 24 or 32, {}
    for i = 1, #Sources.spans do list[i] = Panel.rect(area.x + (i - 1) * (width + 6), area.y, width, height) end
    local used = height + (small and 8 or 14)
    return list, Panel.rect(area.x, area.y + used, area.w, area.h - used)
end

function Sources.control(page, area, view, small)
    local list, wheel = chips(area, small), input.wheel()
    for i, chip in ipairs(list) do
        if input.clicked(0) and Panel.hit(chip, input.position()) then page.span, page.scroll = i, 0 end
    end
    if input.pressed(key.up) then page.scroll = page.scroll - 1 end
    if input.pressed(key.down) then page.scroll = page.scroll + 1 end
    if wheel ~= 0 then page.scroll = page.scroll + (wheel > 0 and -2 or 2) end
end

-- One line per source with two bars on a common scale and the sums beside them.
function Sources.draw(page, fonts, area, view, small)
    local spans, body = chips(area, small)
    for i, chip in ipairs(spans) do Panel.button(fonts.bold, chip, Sources.spans[i], i == (page.span or 1), small) end
    local rows, size, step = Sources.rows(page, view), small and 13 or 16, small and 23 or 32
    local most, came, went = 1, 0, 0
    for _, row in ipairs(rows) do most, came, went = math.max(most, row.came, row.went), came + row.came, went + row.went end
    local title, first, second = body.x, body.x + body.w * 0.66, body.x + body.w
    local function line(y, name, a, b, color)
        Panel.label(fonts.bold, name, title, y, size, color, body.w * 0.27)
        Panel.label(fonts.bold, a, first, y, size, Style.paper, body.w * 0.18, "right")
        Panel.label(fonts.bold, b, second, y, size, Style.paper, body.w * 0.18, "right")
    end
    line(body.y + step / 2, "Quelle", "Entstanden", "Verschwunden", Style.soft)
    local room = math.max(1, math.floor(body.h / step) - 2)
    page.scroll = math.max(0, math.min(page.scroll, #rows - room))
    for i = 1, math.min(room, #rows - page.scroll) do
        local row, y = rows[page.scroll + i], body.y + (i + 0.5) * step
        line(y, row.title, row.came > 0 and Style.euros(row.came) or "-", row.went > 0 and Style.euros(row.went) or "-",
            row.warning and Style.amber or Style.paper)
        local width, height = body.w * 0.14, small and 6 or 9
        local function bar(x, cents, color)
            if cents > 0 then overlay.rect(body.x + body.w * x, y - height / 2, math.max(1, width * cents / most), height, 2, color) end
        end
        bar(0.33, row.came, Style.came)
        bar(0.67, row.went, Style.went)
    end
    List.bar(Panel.rect(body.x, body.y + step, body.w, room * step), #rows, room, page.scroll)
    if #rows == 0 then Panel.label(fonts.body, "In dieser Zeit hat sich nichts bewegt.", body.x, body.y + 1.5 * step, size, Style.soft, body.w) end
    local y = body.y + (math.min(room, #rows) + 1.5) * step
    overlay.rect(body.x, y - step / 2, body.w, 1, 0, Style.line)
    line(y, "Zusammen", Style.euros(came), Style.euros(went), Style.soft)
end

Overview.sources = Sources
return Overview
