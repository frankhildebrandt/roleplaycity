local Text = require("games.linden.social.text")
local Icons = require("games.linden.devices.icons")
local Panel = require("games.linden.photos.panel")
local Wire = require("games.linden.photos.wire")
local Editor = {}

function Editor.type(state)
    if state.pending or state.ask then return end
    local value = state.draft
    local limit = state.thread and Wire.comment or Wire.caption
    if input.pressed(key.backspace) or input.repeated(key.backspace) then value = Text.erase(value) end
    while true do
        local code = input.codepoint()
        if code == 0 then break end
        if not input.command() and Text.length(value) < limit then value = Text.append(value, code) end
    end
    state.draft = value
end

local function field(ui, state, placeholder, x, y, w, rows, time)
    local lines = Text.wrap(state.draft, ui.fonts.body, 17, w-26)
    local start = math.max(1, #lines-rows+1)
    overlay.rect(x, y, w, rows*21+16, 11, Panel.grey)
    if #lines == 0 then ui:text(placeholder, x+12, y+18, 17, Panel.soft, w-24) end
    for i = start, #lines do ui:text(lines[i], x+12, y+18+(i-start)*21, 17, Panel.ink, w-24) end
    if not state.pending and time % 1 < 0.6 then
        local width = ui.fonts.body:width(lines[#lines] or "", 17, 0)
        overlay.rect(x+11+width, y+9+math.max(0,#lines-start)*21, 1.7, 18, 0, Panel.accent)
    end
end

function Editor.draw(ui, state, time)
    local x, w = Panel.width(ui, 510)
    local bottom = ui.h-34
    if state.attachment then
        local box = Panel.media(ui, 141, 212)
        Panel.image(state.attachment, box.x, box.y, box.side)
        x, w, bottom = box.left, box.width, (box.top+box.bottom)/2+105
    else
        bottom = (ui.h+145)/2+126
        ui:text("Neuer Textbeitrag", ui.w/2, bottom-237, 22, Panel.ink, w, "center", "bold")
    end
    local label = state.attachment and "Bildunterschrift" or "Beitrag"
    ui:text(label, x, bottom-190, 17, Panel.ink, w-80, nil, "bold")
    ui:text(Text.length(state.draft) .. " / " .. Wire.caption, x+w, bottom-190, 15, Panel.soft, 75, "right")
    field(ui, state, "Schreib etwas ...", x, bottom-173, w, 4, time)
    ui:text("Öffentlich für alle im Spiel", x+w/2, bottom-57, 16, Panel.accent, w, "center", "bold")
    ui:button("@cancel", "Abbrechen", x, bottom-38, w*0.38, 38, Panel.grey, Panel.ink)
    ui:button("@publish", state.pending and "Sende ..." or "Veröffentlichen",
        x+w*0.4, bottom-38, w*0.6, 38, Panel.accent)
end

-- Only fully visible delete buttons are interactive inside the scrolled conversation.
local function note(ui, item, name, text, x, bottom, w, limit, own)
    local lines = Text.wrap(text, ui.fonts.body, 16, w-20)
    local top = bottom - 38 - #lines*20
    if top < limit and bottom > 183 then
        overlay.rect(x, top, w, bottom-top, 10, own and Panel.pale or Panel.grey)
        ui:text(name, x+10, top+15, 16, Panel.ink, w-(own and 96 or 20), nil, "bold")
        if own and top >= 183 and top+32 <= limit then
            ui:button("@erase " .. item .. " " .. own, "Löschen", x+w-79, top+2, 77, 26, Panel.pale, Panel.accent)
        end
        for i, line in ipairs(lines) do ui:text(line, x+10, top+16+i*20, 16, Panel.ink, w-20) end
    end
    return top-7
end

function Editor.notes(ui, state, time)
    local thread = state.thread
    local item = state:find(thread.id)
    local x, w = Panel.width(ui, 544)
    Panel.arrow(ui, "feed", x, 139, false)
    ui:text("Kommentare · " .. item.count, x+44, 156, 17, Panel.ink, w-133, nil, "bold")
    Panel.arrow(ui, "older", x+w-76, 139, false)
    Panel.arrow(ui, "newer", x+w-35, 139, true)
    local limit = ui.h-107
    local y = limit+thread.scroll
    ui:clip(x, 183, w, limit-183)
    for i = #thread.notes, 1, -1 do
        local comment = thread.notes[i]
        y = note(ui, item.id, comment.name, comment.text, x, y, w, limit, comment.mine and comment.id)
    end
    y = note(ui, item.id, item.name, item.caption ~= "" and item.caption or "Foto", x, y, w, limit)
    overlay.unclip()
    thread.max = math.max(0, thread.scroll+176-y)
    thread.scroll = math.min(thread.scroll, thread.max)
    field(ui, state, "Kommentieren", x, limit+11, w-61, 2, time)
    local color = thread.ready and not state.pending and Panel.accent or Panel.soft
    Icons.round(ui, "@comment", "send", x+w-26, limit+40, 24, color)
end

function Editor.confirm(ui, state)
    local x, w = Panel.width(ui, 400)
    local y = ui.h/2-32
    overlay.rect(12, 88, ui.w-24, ui.h-115, 10, 0x96143240)
    ui:area("@dismiss", 12, 88, ui.w-24, ui.h-115)
    overlay.rect(x, y, w, 150, 15, 0xffffff)
    local title, detail = "Kommentar löschen?", "Er verschwindet für alle."
    if state.ask == "delete" then
        title, detail = "Privates Foto löschen?", "Geteilte Beiträge bleiben sichtbar."
    elseif state.ask:match("^remove ") then
        title, detail = "Beitrag zurückziehen?", "Er verschwindet für alle."
    end
    ui:text(title, ui.w/2, y+31, 20, Panel.ink, w-20, "center", "bold")
    ui:text(detail, ui.w/2, y+61, 16, Panel.soft, w-20, "center")
    ui:button("@no", "Abbrechen", x+12, y+92, w/2-17, 40, Panel.grey, Panel.ink)
    ui:button("@yes", "Löschen", x+w/2+5, y+92, w/2-17, 40, Panel.accent)
end

return Editor
