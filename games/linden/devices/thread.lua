local Icons = require("games.linden.devices.icons")
local Text = require("games.linden.social.text")
local Thread = {}
local ink, soft, teal = 0x142f39, 0x526975, 0x126b61

-- A long post can exceed the viewport. Cache measurements and scroll in pixels.
local function measure(ui, message, w, size)
    if message.width == w then return end
    message.width = w
    if message.status then message.height = 30 return end
    local maxWidth = math.floor(w * 0.78)
    if message.x then
        message.bubble, message.height = math.min(maxWidth, 224), 77
        return
    end
    local font = ui.fonts.body
    message.lines = Text.wrap(message.text, font, size, maxWidth - 26)
    local width = 64
    for _, text in ipairs(message.lines) do width = math.max(width, 26 + font:width(text, size, 0)) end
    if message.author then
        local title = math.min(maxWidth, 26 + ui.fonts.bold:width(message.author, 15, 0))
        width = math.max(width, title)
    end
    message.bubble, message.height = width, (size + 3) * #message.lines + 32
    if message.author then message.height = message.height + 19 end
end

local function bubble(ui, message, index, bottom, x, w, size, limit)
    local mine, width, h = message.me, message.bubble, message.height
    local left, top = x + (mine and w - width or 0), bottom - h
    local color = mine and 0xffffff or ink
    overlay.rect(left, top, width, h, 14, mine and teal or 0xdfe9e8)
    if message.x then
        local hit = math.max(90, top)
        local over = ui:area("mark " .. index, left, hit, width, math.min(limit, bottom) - hit)
        Icons.draw("pin", left+25, top+29, 29, color)
        ui:text("Standort", left+48, top+19, 19, color, width-60, nil, "bold")
        ui:text("Auf Karte öffnen", left+48, top+42, 16, color, width-60)
        if over then overlay.rect(left,top,width,h,14,0x24ffffff) end
    else
        if message.author then
            ui:text(message.author, left+13, top+15, 15, teal, width-26, nil, "bold")
            top = top+19
        end
        for i, text in ipairs(message.lines) do
            ui:text(text, left+13, top+size+(i-1)*(size+3), size, color, width-24)
        end
    end
    ui:text(message.time, left+width-11, bottom-13, 13, mine and 0xc3eae3 or soft, width-16, "right")
end

local function composer(ui, contact, x, w, time)
    local h, value = ui.h, contact.draft or ""
    if not contact.slot and not contact.saved then
        ui:text("Kontakt nicht erreichbar", ui.w/2, h-53, 17, soft, w, "center")
        return h-82
    end
    local startX = x + (contact.slot and 49 or 0)
    local field = x + w - startX - 49
    local lines = Text.wrap(value, ui.fonts.body, 17, field-24)
    local start = math.max(1, #lines-2)
    local rows = math.max(1, #lines-start+1)
    local y = h-82-(rows-1)*21
    overlay.rect(x, y-14, w, 1, 0, 0xcddbd9)
    if contact.slot then Icons.round(ui, "pin", "pin", x+20, h-60, 19, 0xdce9e5, teal) end
    Icons.round(ui, "send", "send", x+w-20, h-60, 19, contact.pending and soft or teal)
    overlay.rect(startX, y, field, h-y-38, 16, 0xe7eeec)
    if #lines == 0 then ui:text("Nachricht", startX+14, y+21, 17, soft) end
    for i = start, #lines do ui:text(lines[i], startX+11, y+21+(i-start)*21, 17, ink, field-21) end
    if not contact.pending and time % 1 < 0.6 then
        local last = ui.fonts.body:width(lines[#lines] or "", 17, 0)
        overlay.rect(startX+12+last, h-69, 1.7, 18, 0, teal)
    end
    if Text.length(value) >= Text.limit - 20 then
        ui:text(tostring(Text.limit - Text.length(value)), x+w-21, h-29, 13, soft, 32, "center")
    end
    return y-24
end

-- Keep the same lines in view when new messages arrive during scrollback.
local function scrollback(ui, history, hud, w, size, bottom)
    local total, previous = 0, nil
    for _, post in ipairs(history) do
        measure(ui, post, w, size)
        total = total + post.height + 8
        if post == hud.scrollAnchor then previous = total end
    end
    if hud.scroll > 0 and previous then hud.scroll = hud.scroll + total - previous end
    hud.scroll = math.max(0, math.min(hud.scroll, total - (bottom - 90)))
    hud.scrollAnchor = hud.scroll > 0 and history[#history] or nil
    local limit = bottom
    if hud.scroll > 0 then
        limit = bottom - 44
        ui:button("latest", "Zur neuesten Nachricht", ui.w/2-106, limit+8, 212, 34)
    end
    return limit
end

function Thread.draw(ui, contact, hud, time)
    local w = math.min(ui.w-28, 688)
    local x = (ui.w-w)/2
    local bottom = composer(ui, contact, x, w, time)
    local history, size = contact.history, ui.phone and 18 or 19
    local limit = scrollback(ui, history, hud, w, size, bottom)
    ui:clip(x, 90, w, limit - 90)
    local y = bottom + hud.scroll
    for index = #history, 1, -1 do
        local post = history[index]
        if y <= 90 then break end
        if y - post.height < limit then
            if post.status then
                ui:text(post.status .. "   ·   " .. post.time, ui.w/2, y-17, 15, soft, w-10, "center")
            else
                bubble(ui, post, index, y, x, w, size, limit)
            end
        end
        y = y - post.height - 8
    end
    if #history == 0 then
        local note = "Die Stecknadel sendet deinen Standort."
        if not contact.slot then note = contact.saved and "Deine SMS wartet bis zur Anmeldung." or "Kontakt offline" end
        if contact.group then note = "Über das Gruppensymbol lädst du ein." end
        ui:text("Sag Hallo", ui.w/2, (90+limit)/2 - 16, 22, ink, w, "center", "bold")
        ui:text(note, ui.w/2, (90+limit)/2+13, 16, soft, w, "center")
    end
    overlay.unclip()
end

function Thread.input(value, limit)
    if input.pressed(key.backspace) or input.repeated(key.backspace) then value = Text.erase(value) end
    while true do
        local code = input.codepoint()
        if code == 0 then break end
        if not input.command() and (not limit or Text.length(value) < limit) then value = Text.append(value, code) end
    end
    return value
end

function Thread.type(contact)
    if not (contact.slot or contact.saved) or contact.pending then return end
    contact.draft = Thread.input(contact.draft or "")
end

return Thread
