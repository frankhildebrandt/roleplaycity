-- Colours, numbers and the places on the economy page. It fills the whole window, and its tabs stay where the admin menu
-- has them.
local Money = require("games.linden.economy.money")
local Panel = require("games.linden.ui.panel")
-- Money that came in and money that went out. Both colours differ enough for colour-blind eyes on this ground.
local Style = {ground = 0xf810222a, field = 0x1b323a, line = 0x344c53, paper = 0xfff9ee, soft = 0xaac0c2, mint = 0x91e2c6,
               amber = 0xffc399, came = 0x22a583, went = 0xd17a35}

local function grouped(whole)
    return (("%.0f"):format(whole):reverse():gsub("(%d%d%d)", "%1."):reverse():gsub("^%.", ""))
end

function Style.euros(cents)
    local value = math.abs(cents)
    return ("%s%s,%02d EUR"):format(cents < 0 and "-" or "", grouped(math.floor(value / 100)), value % 100)
end

-- Whole euros where the cents do not matter.
function Style.round(cents)
    return (cents < 0 and "-" or "") .. grouped(math.floor(math.abs(cents) / 100 + 0.5)) .. " EUR"
end

-- A short number for an axis.
function Style.short(cents)
    local euros = cents / 100
    if euros >= 1e6 then return (("%.1f Mio."):format(euros / 1e6):gsub("%.", ",", 1)) end
    return grouped(euros)
end

function Style.amount(rate, value)
    if rate.unit == "percent" then return value .. " %" end
    return rate.unit == "count" and tostring(value) or Style.euros(value)
end

-- What somebody typed for this rate, or nothing.
function Style.parse(rate, text)
    if rate.unit == "cents" then return text:match("^0+$") and 0 or Money.parse(text) end
    return #text <= 3 and text:match("^%d+$") and tonumber(text) or nil
end

-- 20270102 as 02.01.
function Style.day(day)
    return ("%02d.%02d."):format(day % 100, math.floor(day / 100) % 100)
end

function Style.time(unix)
    return os.date("%d.%m.%Y  %H:%M", math.floor(unix))
end

function Style.layout(tabs, sections)
    local l = Panel.layout(tabs, 6)
    local small = l.w < 1000 or l.h < 610
    local pad = small and 14 or 28
    local last = l.tabs[tabs]
    l.small, l.pad = small, pad
    l.top = last.y + last.h + (small and 8 or 18)
    local height, gap = small and 26 or 36, small and 4 or 8
    local width = math.min(190, (l.w - 2 * pad - gap * (sections - 1)) / sections)
    l.sections = {}
    for i = 1, sections do l.sections[i] = Panel.rect(pad + (i - 1) * (width + gap), l.top, width, height) end
    local top = l.top + height + (small and 8 or 16)
    l.body = Panel.rect(pad, top, l.w - 2 * pad, l.note - (small and 12 or 18) - top)
    return l
end

return Style
