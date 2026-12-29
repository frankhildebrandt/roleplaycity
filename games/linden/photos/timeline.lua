local Icons = require("games.linden.devices.icons")
local Text = require("games.linden.social.text")
local Panel = require("games.linden.photos.panel")
local Timeline = {}

-- Keep the current card stable when a new post arrives or someone reacts to it.
function Timeline.list(state)
    local items, selected = {}, 1
    for _, item in ipairs(state.items) do
        if state.filter == "all" or state.filter == "mine" and item.author == state.me
            or state.filter == "following" and state.follows[item.author] then
            items[#items+1] = item
            if item.id == state.selected then selected = #items end
        end
    end
    return items, selected
end

local function filters(ui, state)
    local x, w = Panel.width(ui, 488)
    local keys = {"all", "mine", "subscriptions"}
    local names = {"Alle", "Meine", "Abos"}
    for i, key in ipairs(keys) do
        local left = x + w*(i-1)/4
        local selected = state.filter == key or key == "subscriptions" and state.filter == "following"
        local over = ui:area("@" .. key, left, 136, w/4, 33)
        local color = (selected or over) and Panel.accent or Panel.soft
        ui:text(names[i], left+w/8, 151, 16, color, w/4-5, "center", "bold")
        if selected then overlay.rect(left+9, 165, w/4-18, 2, 1, Panel.accent) end
    end
    ui:button("@write", "+ Text", x+3*w/4, 136, w/4, 32, Panel.pale, Panel.accent)
end

local function author(ui, state, item, x, y, w)
    overlay.circle(x+17, y+18, 17, Panel.pale)
    Icons.draw("contacts", x+17, y+18, 21, Panel.accent)
    ui:text(item.name, x+42, y+9, 18, Panel.ink, w-141, nil, "bold")
    local byline = "#" .. item.author .. os.date("!  ·  %d.%m.  %H:%M", item.stamp)
    ui:text(byline, x+42, y+29, 14, Panel.soft, w-141)
    if item.author == state.me then
        ui:button("@remove " .. item.id, "Löschen", x+w-91, y+2, 91, 33, Panel.pale, Panel.accent)
    else
        local follows = state.follows[item.author]
        local action = "@follow " .. item.author .. (follows and " 0" or " 1")
        ui:button(action, follows and "Entfolgen" or "Folgen", x+w-91, y+2, 91, 33, Panel.grey, Panel.ink)
    end
end

local function picture(ui, state, item, box)
    local x, y, size = box.x, box.y, box.side
    if state.picture and state.picture.id == item.id then
        Panel.image(state.picture, x, y, size)
        ui:area("@enlarge " .. item.id, x, y, size, size)
    else
        overlay.rect(x, y, size, size, 10, 0x243b49)
        Icons.draw("photos", x+size/2, y+size/2-24, 44, 0xf1dfcf)
        local label = state.loading and "Lädt ..." or "Foto laden"
        ui:button("@image " .. item.id, label, x+size/2-64, y+size/2+12, 128, 35, Panel.pale, Panel.accent)
    end
    local lines = Text.wrap(item.caption, ui.fonts.body, 16, box.width-14)
    local top = box.top + (ui.phone and 15 or 78)
    local count = math.max(1, math.floor((box.bottom-42-top)/19)+1)
    for i = 1, math.min(count, #lines) do
        local text = lines[i] .. (i == count and #lines > count and "..." or "")
        ui:text(text, box.left+2, top+(i-1)*19, 16, Panel.ink, box.width-4)
    end
    ui:area("@notes " .. item.id, box.left, top-9, box.width, box.bottom-top-34)
end

local function textCard(ui, item, box)
    local x, y, size = box.x, box.y, box.side
    overlay.rect(x, y, size, size, 12, 0x273953)
    local font = ui.phone and 17 or 22
    local lines = Text.wrap(item.caption, ui.fonts.body, font, size-32)
    local count = math.min(#lines, math.floor((size-24)/(font+4)))
    local top = y + (size - (count-1)*(font+4))/2
    for i = 1, count do
        local text = lines[i] .. (i == count and #lines > count and "..." or "")
        ui:text(text, x+16, top+(i-1)*(font+4), font, 0xffffff, size-32)
    end
    ui:area("@notes " .. item.id, x, y, size, size)
end

local function reactions(ui, item, box, index, count)
    local x, y, w = box.left, box.bottom-35, box.width
    local color = item.liked and 0xffffff or Panel.accent
    local hot = ui:area("@like " .. item.id .. (item.liked and " 0" or " 1"), x, y, 65, 35)
    overlay.rect(x, y, 65, 35, 10, item.liked and Panel.accent or hot and Panel.grey or Panel.pale)
    overlay.circle(x+14, y+15, 5.3, color)
    overlay.circle(x+22, y+15, 5.3, color)
    overlay.triangle(x+9, y+17, x+27, y+17, x+18, y+26, color)
    ui:text(tostring(item.likes), x+45, y+17, 16, color, 29, "center", "bold")
    local over = ui:area("@notes " .. item.id, x+71, y, 64, 35)
    overlay.rect(x+71, y, 64, 35, 10, over and Panel.pale or Panel.grey)
    Icons.draw("messages", x+90, y+17, 23, Panel.ink)
    ui:text(tostring(item.count), x+116, y+17, 16, Panel.ink, 28, "center", "bold")
    Panel.pager(ui, index, count, x+146, y, w-146)
end

function Timeline.draw(ui, state, hud)
    filters(ui, state)
    local items, index = Timeline.list(state)
    local item = items[index]
    if not item then
        state.fetch = nil
        return Panel.empty(ui, "Noch keine Beiträge", "Teile einen Moment von der Insel.", "camera", "Foto aufnehmen")
    end
    state.selected = item.id
    local box = Panel.media(ui, ui.phone and 219 or 182, item.photo and 88 or 48)
    author(ui, state, item, box.left, ui.phone and 175 or box.top, box.width)
    if item.photo then
        if state.fetch then state:load(hud, item.id) end
        picture(ui, state, item, box)
    else
        textCard(ui, item, box)
    end
    state.fetch = nil
    reactions(ui, item, box, index, #items)
end

function Timeline.subscriptions(ui, state)
    local x, w = Panel.width(ui, 462)
    local ids = {}
    for id in pairs(state.follows) do ids[#ids+1] = id end
    table.sort(ids)
    if #ids == 0 then return Panel.empty(ui, "Keine Abos", "Folge einer Person direkt im Feed.", "all", "Alle Beiträge") end
    ui:button("@following", "Nur Abos anzeigen", x, 146, w, 38, Panel.accent)
    local capacity = math.floor((ui.h-268)/46)
    local pages = math.ceil(#ids/capacity)
    state.page = math.max(1, math.min(pages, state.page))
    for i = 1, capacity do
        local id = ids[(state.page-1)*capacity+i]
        if not id then break end
        local y = 198+(i-1)*46
        ui:text(state.follows[id] .. " · #" .. id, x+4, y+17, 18, Panel.ink, w-112, nil, "bold")
        ui:button("@follow " .. id .. " 0", "Entfolgen", x+w-99, y, 99, 34, Panel.grey, Panel.ink)
    end
    if pages > 1 then Panel.pager(ui, state.page, pages, x, ui.h-69, w) end
end

return Timeline
