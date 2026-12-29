local Catalog = require("games.linden.partners.catalog")
local choices = require("games.linden.partners.choices")
local Panel = require("games.linden.ui.panel")
local Menu = {}
local label = Panel.label

function Menu.open(menu)
    local people, hint = choices(menu.session)
    menu.pair = {people = people, hint = hint, person = 1, gesture = 1}
end

local function box(x, y, w, h)
    return {x = x, y = y, w = w, h = h, cx = x+w/2, cy = y+h/2}
end

function Menu.layout()
    local w, h = window.size()
    local width = math.min(490, w-44)
    local x, y = math.floor((w-width)/2), math.floor(h/2)-130
    local l = {
        panel = box(x, y, width, 260), rows = {},
        back = box(x+width-117, y+14, 99, 34),
        prev = box(x+18, y+69, 42, 44), next = box(x+width-60, y+69, 42, 44),
    }
    local cell = (width-52)/3
    for i = 1, 3 do l.rows[i] = box(x+18+(i-1)*(cell+8), y+150, cell, 53) end
    return l
end

-- A choice always sends the selected person's original identity, never a new nearest neighbour.
function Menu.input(menu)
    local p, l = menu.pair, Menu.layout()
    local x, y = input.position()
    local click, keypress = input.clicked(0), input.pressed
    local function hit(area) return click and Panel.hit(area, x, y) end
    if keypress(key.escape) or hit(l.back) or input.clicked(1) then menu.pair = nil return end
    if keypress(string.byte("J")) or click and not Panel.hit(l.panel, x, y) then return menu:close() end
    if keypress(string.byte("Z")) then return Menu.open(menu) end
    local n = #p.people
    if n == 0 then
        if hit(l.rows[2]) or keypress(key.enter) then Menu.open(menu) end
        return
    end
    if keypress(key.up) or hit(l.prev) then p.person = (p.person-2)%n+1 end
    if keypress(key.down) or hit(l.next) then p.person = p.person%n+1 end
    if keypress(key.left) then p.gesture = (p.gesture-2)%3+1 end
    if keypress(key.right) then p.gesture = p.gesture%3+1 end
    local chosen = keypress(key.enter) or keypress(key.space)
    for i, area in ipairs(l.rows) do
        if hit(area) then p.gesture, chosen = i, true end
    end
    if chosen then
        menu:close()
        menu.dispatch(p.people[p.person].offer .. Catalog.gestures[p.gesture])
    end
end

function Menu.draw(menu)
    local p, l, fonts = menu.pair, Menu.layout(), menu.fonts
    local r, paper, mint, soft = l.panel, 0xfff9ee, 0x91e2c6, 0xb8c9cd
    overlay.rect(r.x-1, r.y-1, r.w+2, r.h+2, 18, 0x80558181)
    overlay.rect(r.x, r.y, r.w, r.h, 17, 0xfa11232a)
    label(fonts.serif, "Zu zweit", r.x+18, r.y+31, 29, paper, r.w-150)
    Panel.button(fonts.bold, l.back, "Esc   Zurück", false, true)
    local person = p.people[p.person]
    if not person then
        label(fonts.bold, "Niemand in Reichweite", r.cx, r.y+82, 20, paper, r.w-42, "center")
        label(fonts.body, p.hint, r.cx, r.y+113, 16, soft, r.w-36, "center")
        Panel.button(fonts.bold, l.rows[2], "Neu suchen", true, false)
        return
    end
    local many = #p.people > 1
    if many then
        Panel.button(fonts.bold, l.prev, "<", false, false)
        Panel.button(fonts.bold, l.next, ">", false, false)
    end
    local count = many and ("   ·   %d/%d"):format(p.person, #p.people) or ""
    label(fonts.bold, person.name, r.cx, r.y+79, 20, mint, r.w-140, "center")
    label(fonts.body, person.detail .. count, r.cx, r.y+106, 16, paper, r.w-140, "center")
    for i, area in ipairs(l.rows) do
        Panel.button(fonts.bold, area, Catalog.labels[Catalog.gestures[i]], p.gesture == i, false)
    end
    local keys = many and "Hoch / Runter   Person     ·     " or ""
    label(fonts.body, keys .. "Links / Rechts   Geste     ·     Enter   Anfragen", r.cx, r.y+231, 15, soft, r.w-36, "center")
end

return Menu
