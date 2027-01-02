local Gestures = require("games.linden.gestures.layout")
local Panel = require("games.linden.ui.panel")
local Photo = require("games.linden.photos.layout")
-- The notice of a planned restart lies above every screen, and nothing closes it.
local Restart = {}
local height = 26

-- Whole minutes first, seconds for the last one. A narrow window only has room for the short sentence.
function Restart.text(left, short)
    if left <= 0 then return short and "Neustart jetzt" or "Update, der Server startet jetzt neu" end
    local number, unit = math.ceil(left), "Sekunde"
    if left > 60 then number, unit = math.ceil(left / 60), "Minute" end
    local text = ("Update in %d %s%s"):format(number, unit, number == 1 and "" or "n")
    return short and text or text .. ", der Server startet kurz neu"
end

-- The left edge and the top, where this screen leaves room between its controls. Most keep the upper left corner free.
function Restart.place(client, width, small)
    local w = window.size()
    local photo, editor = client.photos and client.photos.mode, client.editor
    if photo == "review" or photo == "confirm" then
        local title = Photo.new().title
        return title.x + title.w + 8, title.cy - height/2
    elseif photo then
        local l = Photo.new()
        return (w - width)/2, math.max(l.title.y + l.title.h, l.lens.y + l.lens.h) + 8
    elseif small and client.gestures and client.gestures.active then
        local l = Gestures.new()
        return l.close.x - width - 6, l.close.cy - height/2
    elseif small and editor and editor.active and not editor.form then
        if editor.inventory then return w*0.46, editor.inventory:layout().titleY - height/2 end
        -- Below the name and the history buttons, between the two columns of the wardrobe.
        return (w - math.max(292, w*0.385) - width)/2, math.max(16, w*0.027) + 36
    elseif small and client.hud and client.hud.preview then
        return 10, 44
    end
    return 10, 5
end

function Restart.draw(client, now)
    local at = client.session.restartAt
    if not at then return end
    local w, h = window.size()
    local small = w < 890 or h < 620
    local font, text = client.fonts.bold, Restart.text(at - now, small or client.photos and client.photos.mode)
    local width = math.ceil(font:width(text, 15, 0)) + 26
    local x, y = Restart.place(client, width, small)
    overlay.rect(x, y, width, height, height/2, 0xee11232a)
    Panel.label(font, text, x + width/2, y + height/2, 15, 0xffca65, width, "center")
end

return Restart
