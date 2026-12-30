local Icons = require("games.linden.devices.icons")
local People = require("games.linden.devices.people")
local Call = {}

function Call.draw(ui, view, time)
    local call = view.inbox.call
    local x, h = ui.w/2, ui.h
    local live, incoming = call.state == "live", call.state == "incoming"
    local age = math.max(0, math.floor(clock.now() - call.at))
    local label = incoming and "Eingehender Anruf" or "Rufaufbau ..."
    if live then label = ("%02d:%02d"):format(math.floor(age/60), age%60) end
    overlay.rect(0, 0, ui.w, h, ui.phone and 31 or 15, 0x122f3a)
    overlay.glow(x, h*0.32, ui.w*0.46, h*0.3, 0x70347478)
    local cx = h*0.319
    local level = live and view.receiving or (0.008 + math.sin(5*time)*0.004)
    overlay.circle(x, cx, 55 + math.min(18,level*670), 0x2e8de7bf)
    People.face(ui, call.contact, x, cx, 50)
    ui:text(call.contact.name, x, h*0.49, 31, 0xffffff, ui.w-36, "center", "bold")
    ui:text(label, x, h*0.49+36, 20, 0xc7e4dc, ui.w-22, "center")
    if live then
        local note = view.silenced and "Mikrofon stumm" or view.active and "Du sprichst"
            or view.automatic and "Sprachaktivierung" or "V zum Sprechen halten"
        ui:text(view.issue or note, x, h*0.49+77, 17, 0x8fe6ca, ui.w-22, "center", "bold")
        Icons.round(ui, "mute", "audio", x-94, h-99, 31, view.muted and 0x99524a or 0x31535a)
        ui:text(view.muted and "Ton an" or "Ton aus", x-94, h-49, 16, 0xffffff, 90, "center")
        Icons.round(ui, "speaker", "speaker", x, h-99, 31, call.speaker and 0x298659 or 0x31535a)
        ui:text(call.speaker and "Ans Ohr" or "Lautsprecher", x, h-49, 16, 0xffffff, 94, "center")
    elseif incoming then
        Icons.round(ui, "pick " .. call.key, "call", x-65, h-99, 31, 0x298659)
        ui:text("Annehmen", x-65, h-49, 16, 0xffffff, 120, "center")
    end
    local hang = incoming or live
    local right = live and x+94 or hang and x+65 or x
    Icons.round(ui, "hang " .. call.key, "hang", right, h-99, 31, 0xc84a42)
    ui:text(incoming and "Ablehnen" or "Auflegen", right, h-49, 16, 0xffffff, 120, "center")
    ui:button("close", live and "Einstecken" or "Ausblenden", x-72, 43, 144, 30, 0x31535a)
end

return Call
