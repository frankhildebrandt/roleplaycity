local Homes = require("games.linden.housing.homes")
local Listing = require("games.linden.housing.listing")
local Tenant = require("games.linden.housing.tenant")
local App = {title = "Wohnen", tablet = true, icon = "housing", color = 0x346d92}
local ink, soft = 0x112f39, 0x526975
local tabs = {{"contract", "Vertrag"}, {"keys", "Schlüssel"}, {"furnish", "Einrichten"}, {"bell", "Klingel"}}

local function choose(box, flat)
    local home = box.homes[flat.id]
    box.page = {flat = flat, tab = home and #home.rings > 0 and "bell" or "contract", slot = 1}
    return box.page
end

local function initial(box, me)
    local own, near
    for _, flat in ipairs(Homes) do
        local home = box.homes[flat.id]
        if home and #home.rings > 0 then return flat end
        if home and home.role == "owner" then own = flat end
        if Homes.atBell(flat, me) then near = flat end
    end
    local recent = box.notice and clock.now()-box.notice.at < 8 and Homes.byId[box.notice.id]
    return recent or near or Homes.at(me.x, me.z) or own or Homes[1]
end

local function header(ui, page, home, x, w)
    local flat = page.flat
    ui:text(flat.title, x, 117, 25, ink, w*.52, nil, "bold")
    ui:text(flat.direction, x+w, 117, 17, soft, w*.46, "right")
    if home.role ~= "owner" then return 147 end
    local selected, step = page.tab == "give" and "keys" or page.tab, (w+6)/#tabs
    for i, tab in ipairs(tabs) do
        local label = tab[2]
        if tab[1] == "bell" and #home.rings > 0 then label = label .. " (" .. #home.rings .. ")" end
        local active = selected == tab[1]
        ui:button("@tab " .. tab[1], label, x+(i-1)*step, 145, step-6, 36,
            active and flat.color or 0xe2ece9, active and 0xffffff or ink)
    end
    return 194
end

function App.draw(ui, view, hud)
    local box = view.inbox.housing
    if box.unavailable then
        ui:text("Die Hausverwaltung ist gerade nicht erreichbar.", ui.w/2, ui.h/2, 20, ink, ui.w-50, "center")
        return
    end
    local page = box.page or choose(box, initial(box, view.me))
    local flat, width = page.flat, math.floor(ui.w*.31)
    Listing.list(ui, box, flat, width)
    local home, x = box.homes[flat.id], width+48
    if not home then return end
    if home.role ~= "owner" then page.tab = "contract" end
    if page.offer and page.offer.revision ~= home.revision then page.offer = nil end
    local w = ui.w-x-24
    local y = header(ui, page, home, x, w)
    local h, hint = ui.h-y-70, "Mit E öffnest du die Wohnungstür oder klingelst."
    if page.offer then
        Listing.confirm(ui, flat, page.offer, x, y, w, h)
        hint = "Prüfe deine Auswahl vor der Bestätigung."
    elseif page.tab == "contract" then
        Listing.contract(ui, flat, home, view.me, x, y, w, h)
    elseif page.tab == "furnish" then
        Tenant.furnish(ui, flat, home, page, x, y, w, h)
        hint = Homes.at(view.me.x, view.me.z) == flat and "Platz und Möbelstück wählen · Ohne Aufpreis"
            or "Zum Einrichten geh in deine Wohnung."
    else
        Tenant.people(ui, home, page, view.inbox, hud, x, y, w, h)
        hint = page.tab == "bell" and "Der Besuch endet beim Verlassen der Wohnung."
            or "Nur bestätigte Kontakte können einen Schlüssel erhalten."
    end
    if not page.offer and box.notice and box.notice.id == flat.id and clock.now()-box.notice.at < 6 then
        hint = box.notice.text
    end
    ui:text(hint, x+w/2, ui.h-44, 16, soft, w, "center")
end

local function ask(inbox, home, action)
    local number = action:match("^grant (%d+)$")
    local ticket = action:match("^revoke (%d+)$")
    local name
    if number then
        local contact = inbox.contacts[number]
        if not contact or not contact.slot then return end
        name = contact.name .. "   ·   " .. number
    elseif ticket then
        for _, key in ipairs(home.keys) do
            if key.ticket == ticket then name = key.name .. "   ·   Nr. " .. ticket end
        end
        if not name then return end
    elseif not Listing.labels[action] or action == "grant" or action == "revoke" then return end
    return {action = action, revision = home.revision, name = name, paid = home.paid}
end

-- Only confirm the version that was on screen. New grants and changed leases invalidate the prompt.
function App.press(action, view, hud)
    local box = view.inbox.housing
    local page = box.page
    if not page or box.unavailable then return end
    local flat = page.flat
    local home = box.homes[flat.id]
    local verb, value = action:match("^(%a+) ?(.*)$")
    local offer = page.offer
    page.offer = nil
    if verb == "choose" and Homes.byId[value] then
        hud.scroll, box.notice = 0, nil
        choose(box, Homes.byId[value])
    elseif verb == "travel" then
        hud.dispatch("travel:" .. flat.site.venue)
        hud:dismiss()
    elseif not home then return
    elseif verb == "contacts" then hud:show("contacts", view)
    elseif verb == "tab" then page.tab, hud.scroll, box.notice = value, 0, nil
    elseif verb == "slot" and flat.slots[tonumber(value)] then page.slot = tonumber(value)
    elseif verb == "next" then hud.scroll = hud.scroll+1
    elseif verb == "prev" then hud.scroll = hud.scroll-1
    elseif verb == "ask" then page.offer = ask(view.inbox, home, value)
    else
        local command
        if action == "confirm" and offer and offer.revision == home.revision then command = offer.action
        elseif verb == "pick" then command = "set " .. page.slot .. " " .. value
        elseif action == "ring" or verb == "admit" or verb == "decline" then command = action end
        if command then hud:send("housing " .. flat.id .. " " .. home.revision .. " " .. command) end
    end
end

return App
