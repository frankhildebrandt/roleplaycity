local Icons = require("games.linden.devices.icons")
local People = require("games.linden.devices.people")
local Night = require("games.linden.devices.theme").night
local Call = {}

function Call.draw(ui, view, time)
    local call = view.inbox.call
    local x, h = ui.w/2, ui.h
    local live, incoming = call.state == "live", call.state == "incoming"
    local age = math.max(0, math.floor(clock.now() - call.at))
    local label = incoming and "Eingehender Anruf" or "Rufaufbau ..."
    if live then label = ("%02d:%02d"):format(math.floor(age/60), age%60) end
    overlay.rect(0, 0, ui.w, h, ui.phone and 31 or 15, Night.paper)
    overlay.glow(x, h*0.32, ui.w*0.46, h*0.3, Night.glow)
    local cx = h*0.319
    local level = live and view.receiving or (0.008 + math.sin(5*time)*0.004)
    overlay.circle(x, cx, 55 + math.min(18,level*670), Night.ring)
    People.face(ui, call.contact, x, cx, 50)
    ui:text(call.contact.name, x, h*0.49, 31, 0xffffff, ui.w-36, "center", "bold")
    ui:text(label, x, h*0.49+36, 20, Night.soft, ui.w-22, "center")
    if live then
        local note = view.silenced and "Mikrofon stumm" or view.active and "Du sprichst"
            or view.automatic and "Sprachaktivierung" or "V zum Sprechen halten"
        ui:text(view.issue or note, x, h*0.49+77, 17, Night.note, ui.w-22, "center", "bold")
        if call.public then ui:text("Dein Gegenüber hat den Lautsprecher an", x, h*0.49+100, 15, 0xf2c48c, ui.w-22, "center") end
        -- Whoever answers a hotline sees where the booth stands.
        if call.spot then ui:button("spot", call.spot.name .. "   ·   Karte", x-110, h*0.49+116, 220, 32, Night.round) end
        Icons.round(ui, "mute", "audio", x-94, h-99, 31, view.muted and 0x99524a or Night.round)
        ui:text(view.muted and "Ton an" or "Ton aus", x-94, h-49, 16, 0xffffff, 90, "center")
        Icons.round(ui, "speaker", "speaker", x, h-99, 31, call.speaker and 0x298659 or Night.round)
        ui:text(call.speaker and "Ans Ohr" or "Lautsprecher", x, h-49, 16, 0xffffff, 94, "center")
    elseif incoming then
        Icons.round(ui, "pick " .. call.key, "call", x-65, h-99, 31, 0x298659)
        ui:text("Annehmen", x-65, h-49, 16, 0xffffff, 120, "center")
    end
    local hang = incoming or live
    local right = live and x+94 or hang and x+65 or x
    Icons.round(ui, "hang " .. call.key, "hang", right, h-99, 31, 0xc84a42)
    ui:text(incoming and "Ablehnen" or "Auflegen", right, h-49, 16, 0xffffff, 120, "center")
    ui:button("close", live and "Einstecken" or "Ausblenden", x-72, 43, 144, 30, Night.round)
end

return Call
