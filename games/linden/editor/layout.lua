local Wardrobe = require("games.linden.character.wardrobe")
local Layout = {}

Layout.tabs = {"Basis", "Gesicht", "Haare", "Stil"}
Layout.pages = {
    {
        {"body", "Körper", "segments", {"Typ A", "Typ B"}, {"1,81 m", "1,70 m"}},
        {"profile", "Gesichtsprofil", "segments", {"01", "02", "03"}},
        {"age", "Alter", "segments", {"Jung", "Mittel", "Reif"}},
        {"skin", "Hautton", "swatches", {0xf6d0b1, 0xe7b394, 0xd79c77, 0xb77652, 0x86563d, 0x603e30}},
        {"eyes", "Augenfarbe", "swatches", {0x80563c, 0x7d9168, 0x6995b4, 0xa2adb1},
            {"Braun", "Grün", "Blau", "Grau"}},
    },
    {
        {"shape", "Kontur", "slider", {"Rund", "Kantig"}},
        {"cheeks", "Wangen", "slider", {"Schmal", "Voll"}},
        {"nose", "Nase", "slider", {"Schmal", "Breit"}},
        {"lips", "Lippen", "slider", {"Schmal", "Voll"}},
        {"chin", "Kinn", "slider", {"Fein", "Markant"}},
    },
    {
        {"hair", "Frisur", "stepper", {"Seitenscheitel", "Kurz", "Zurückgekämmt", "Locken", "Bob",
            "Pferdeschwanz", "Geflochten", "Lang", "Rasiert"}},
        {"color", "Haarfarbe", "swatches", Wardrobe.hair, {"Schwarz", "Braun", "Kastanie", "Kupfer", "Blond", "Rosé", "Grau"}},
        {"beard", "Bart", "stepper", {"Rasiert", "Dreitagebart", "Schnurrbart", "Kurzbart"}},
    },
    {
        {"outfit", "Kleidung", "stepper", {"Hemd & Jeans", "Steppjacke", "Anzug"}},
        {"dye", "Oberteil", "swatches", Wardrobe.dye, {"Original", "Petrol", "Rostrot", "Ocker", "Indigo", "Anthrazit"}},
        {"glasses", "Brille", "stepper", {"Keine", "Schwarz", "Lesebrille", "Rund"}},
    },
}

local function clamp(value, lo, hi)
    return math.floor(math.max(lo, math.min(hi, value)) + 0.5)
end

function Layout.contains(r, x, y)
    return x >= r.x and y >= r.y and x < r.x + r.w and y < r.y + r.h
end

function Layout.rect(x, y, w, h)
    return {x = x, y = y, w = w, h = h, cx = x + w / 2, cy = y + h / 2}
end

local rect = Layout.rect

function Layout.new(page)
    local w, h = window.size()
    local side, pad = clamp(w * 0.385, 292, 526), clamp(w * 0.027, 16, 40)
    local stage = w - side
    local x, size = stage + pad, side - 2 * pad
    local compact = h < 570 or side < 370
    local tabsY, tabHeight = clamp(h * 0.125, 53, 118), clamp(h * 0.063, 34, 52)
    local footer = h - clamp(h * 0.128, 62, 115)
    local buttonH = clamp(h * 0.074, 36, 58)
    local buttonY = footer + (h - footer - buttonH) * 0.5
    local zoomW, zoomH = math.min(stage - 30, 259), compact and 36 or 46
    local zoomY = h - zoomH - (compact and 15 or 32)
    local layout = {
        w = w, h = h, x = x, size = size, stage = stage, compact = compact, footer = footer,
        random = rect(x + size - (compact and 74 or 99), (tabsY - tabHeight) / 2 + 3, compact and 74 or 99, tabHeight),
        cancel = rect(x, buttonY, size * 0.42, buttonH),
        save = rect(x + size * 0.42 + 10, buttonY, size * 0.58 - 10, buttonH),
        zoom = rect((stage - zoomW) / 2, zoomY, zoomW, zoomH),
        tabs = {}, rows = {},
    }
    for i = 1, #Layout.tabs do
        layout.tabs[i] = rect(x + (i - 1) * size / #Layout.tabs, tabsY, size / #Layout.tabs, tabHeight)
    end
    local entries = Layout.pages[page]
    local start = tabsY + tabHeight + clamp(h * 0.02, 6, 20)
    local space = math.min(145, (footer - start - 5) / #entries)
    local rowH = math.min(tabHeight, space * 0.48)
    for i, entry in ipairs(entries) do
        local y = start + (i - 0.5) * space
        local row = rect(x, y - rowH * 0.5 + (compact and 9 or 14), size, rowH)
        row.id, row.label, row.kind, row.options, row.names = unpack(entry)
        row.top = row.y - (compact and 20 or 31)
        row.radius = math.min(rowH / 2 - 1, size / #row.options / 2 - 4)
        row.gap = math.min((size - 2 * row.radius - 6) / (#row.options - 1), row.radius * 3.2)
        layout.rows[i] = row
    end
    return layout
end

return Layout
