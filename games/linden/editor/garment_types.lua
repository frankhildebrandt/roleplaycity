-- Share the same navigation between creation, shop and inventory without renumbering old pages.
local Style = require("games.linden.editor.style")
local Types = {}
local categories = {
    {"Oberteile", "shirt", "top", "vest"},
    {"Jacken", "jacket", "coat"},
    {"Unterteile", "trousers", "trouserCut", "shorts", "skirt", "belt"},
    {"Einteiler", "dress", "costume"},
    {"Wäsche", "foundation", "briefs", "lower", "swimTop", "swimBottom", "suit"},
    {"Beine", "stockingLength", "socks", "shoePair"},
    {"Kopf", "hat", "headwear", "mascotHead", "eyewear", "neck"},
    {"Hände", "gloves", "armwear", "ringL1", "ringR1"},
}

local function collect(index, overview)
    local result = {order = {}, groups = {}, byPage = {}}
    local function group(name, pages)
        local list = {name = name, pages = pages}
        result.groups[#result.groups + 1] = list
        for _, page in ipairs(pages) do
            result.order[#result.order + 1] = page
            result.byPage[page] = list
        end
    end
    if overview then group("Outfit", {1}) end
    for _, keys in ipairs(categories) do
        local pages = {}
        for i = 2, #keys do pages[#pages + 1] = index[keys[i]] end
        group(keys[1], pages)
    end
    return result
end

local index, titles = {}, {}
for page, rows in ipairs(Style) do
    index[rows[1][1]], titles[page] = page, rows.title
end
Types.style = collect(index)

function Types.inventory(pages)
    local starts = {}
    for i = 2, #pages do starts[pages[i][1]] = i end
    return collect(starts, true)
end

function Types.move(types, page, by)
    for i, current in ipairs(types.order) do
        if current == page then return types.order[(i - 1 + by) % #types.order + 1] end
    end
end

-- Two rows of garment types leave a full line for the cuts of the selected type.
function Types.buttons(types, page, l, top, height, gap, names)
    local active, buttons = types.byPage[page], {}
    local function add(label, target, i, count, line, selected)
        local span = (l.size + gap) / count
        local x, y = l.x + i*span, top + line*(height+gap)
        local w = span - gap
        buttons[#buttons + 1] = {label = label, target = target, selected = selected, category = line < 2,
            x = x, y = y, w = w, h = height, cx = x+w/2, cy = y+height/2}
    end
    local columns = math.ceil(#types.groups / 2)
    for i, group in ipairs(types.groups) do
        local count = i <= columns and columns or #types.groups - columns
        add(group.name, group.pages[1], (i-1)%columns, count, math.floor((i-1)/columns), group == active)
    end
    if #active.pages > 1 then
        for i, target in ipairs(active.pages) do
            add((names or titles)[target], target, i-1, #active.pages, 2, target == page)
        end
    end
    return buttons, top + (#active.pages > 1 and 3 or 2) * (height + gap)
end

return Types
