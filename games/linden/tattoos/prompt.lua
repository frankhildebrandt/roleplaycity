local Studios = require("games.linden.tattoos.studios")
local UI = require("games.linden.ui.panel")

return function(view, fonts)
    local me = view.me
    if not me or not me.state then return end
    local studio, clinic = Studios.at(me), Studios.clinic(me)
    local close = math.abs(me.x+140) < 3 and math.abs(me.z+123) < 5
    if not (studio or clinic or close) then return end
    local message = "Tattooentfernung · Zum Empfang gehen"
    if studio or clinic then
        message = clinic and "E / K   Alle Tattoos entfernen" or "K   Tattoo entwerfen"
        if not Studios.ready(me) then message = "Nur im Stehen und außer Dienst"
        elseif not view.inbox or not view.inbox.ink[me.id] then message = "Tattoos werden geladen …" end
    end
    local w,h = window.size()
    local width = math.min(w-24, fonts.bold:width(message, 15, 0)+36)
    overlay.rect((w-width)/2,h-68,width,38,12,0xe0122931)
    UI.label(fonts.bold,message,w/2,h-49,15,0x91e2c6,width-16,"center")
end
