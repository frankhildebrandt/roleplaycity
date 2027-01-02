-- Money per day: what came in stands above the line, what went out hangs below it. The mouse on a day shows its numbers.
local Panel = require("games.linden.ui.panel")
local Style = require("games.linden.treasury.ui.style")
local Chart = {days = 30}

-- The days up to today, the oldest first. The circulation at the end of a day follows from the current one and everything
-- that came and went since.
function Chart.series(view)
    local list, sum = {}, view.cash + view.bank + view.till
    local date = os.time({year = math.floor(view.day / 10000), month = math.floor(view.day / 100) % 100, day = view.day % 100, hour = 12})
    for i = Chart.days, 1, -1 do
        local day = tonumber(os.date("%Y%m%d", date))
        local flow = view.days[day] or {came = 0, went = 0}
        list[i] = {day = day, came = flow.came, went = flow.went, sum = sum}
        sum = sum - flow.came + flow.went
        local noon = os.date("*t", date)
        date = os.time({year = noon.year, month = noon.month, day = noon.day - 1, hour = 12})
    end
    return list
end

-- The next round number, at least ten euros.
local function ceiling(value)
    local step = 10 ^ math.floor(math.log10(math.max(value, 1000)))
    for _, factor in ipairs({1, 1.5, 2, 3, 4, 5, 6, 8, 10}) do if value <= factor * step then return factor * step end end
end

local function legend(fonts, area, size)
    local x = area.x + area.w
    for _, entry in ipairs({{"Verschwunden", Style.went}, {"Entstanden", Style.came}}) do
        x = x - fonts.body:width(entry[1], size, 0)
        fonts.body:draw(entry[1], math.floor(x), math.floor(area.y), size, Style.soft, 0)
        overlay.rect(x - 15, area.y + size / 2 - 5, 10, 10, 2, entry[2])
        x = x - 31
    end
end

local function tip(fonts, area, x, entry, size)
    local lines = {Style.day(entry.day), "+ " .. Style.euros(entry.came), "- " .. Style.euros(entry.went),
                   "Umlauf " .. Style.euros(entry.sum)}
    local width = 0
    for _, line in ipairs(lines) do width = math.max(width, fonts.bold:width(line, size, 0)) end
    width = width + 20
    local left = x + 12 + width > area.x + area.w and x - 12 - width or x + 12
    local step = size + 5
    overlay.rect(left, area.y, width, #lines * step + 10, 6, 0xfa29434b)
    for i, line in ipairs(lines) do
        Panel.label(fonts.bold, line, left + 10, area.y + 5 + (i - 0.5) * step, size, i == 1 and Style.soft or Style.paper, width - 20)
    end
end

function Chart.draw(fonts, area, view, small)
    local size, list, high, low = small and 12 or 14, Chart.series(view), 0, 0
    for _, entry in ipairs(list) do high, low = math.max(high, entry.came), math.max(low, entry.went) end
    high, low = ceiling(high), ceiling(low)
    Panel.label(fonts.bold, "Die letzten 30 Tage", area.x, area.y + size / 2, size + 1, Style.paper, area.w * 0.4)
    legend(fonts, area, size)
    local gutter = math.max(fonts.body:width(Style.short(high), size, 0), fonts.body:width(Style.short(low), size, 0)) + 10
    local plot = Panel.rect(area.x + gutter, area.y + size + 14, area.w - gutter, area.h - 2 * size - 20)
    local zero = plot.y + plot.h * high / (high + low)
    for _, mark in ipairs({{plot.y, high}, {zero, 0}, {plot.y + plot.h, low}}) do
        overlay.rect(plot.x, mark[1], plot.w, 1, 0, Style.line)
        Panel.label(fonts.body, Style.short(mark[2]), plot.x - 8, mark[1], size, Style.soft, gutter, "right")
    end
    local step, mx, my = plot.w / #list, input.position()
    local focus
    for i, entry in ipairs(list) do
        local x, width = plot.x + (i - 1) * step, math.min(24, math.max(2, step - 2))
        local left = x + (step - width) / 2
        if Panel.hit(Panel.rect(x, plot.y, step, plot.h), mx, my) then
            focus = {x = x + step / 2, entry = entry}
            overlay.rect(x, plot.y, step, plot.h, 0, 0x30ffffff)
        end
        local up, down = entry.came / high * (zero - plot.y), entry.went / low * (plot.y + plot.h - zero)
        if up > 0 then overlay.rect(left, zero - math.max(1, up), width, math.max(1, up), up > 8 and 3 or 0, Style.came) end
        if down > 0 then overlay.rect(left, zero + 1, width, math.max(1, down - 1), down > 8 and 3 or 0, Style.went) end
        if i % 7 == 2 then
            local align = i == #list and "right" or "center"
            Panel.label(fonts.body, Style.day(entry.day), align == "right" and plot.x + plot.w or x + step / 2, plot.y + plot.h + size / 2 + 5,
                size, Style.soft, 60, align)
        end
    end
    if focus then tip(fonts, plot, focus.x, focus.entry, size) end
end

return Chart
