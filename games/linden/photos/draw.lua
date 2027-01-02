local Bar = require("games.linden.photos.bar")
local Layout = require("games.linden.photos.layout")
local Tray = require("games.linden.photos.tray")
local drawTray = require("games.linden.photos.tray_draw")
local Panel = require("games.linden.ui.panel")
local paper, mint, amber = 0xfff9ee, 0x91e2c6, 0xffc971
local night, quiet, glass = 0x0d1d23, 0xaac0c2, 0xee0d1d23
local rect, circle, label = overlay.rect, overlay.circle, Panel.label
local Draw = {}

local function fill(r, color, radius)
    rect(r.x,r.y,r.w,r.h,radius or 7,color)
end

local function button(font, r, text, active, background)
    local hover = Panel.hit(r, input.position())
    fill(r, active and (hover and 0xb9f4d8 or mint) or hover and 0x3f5960 or background or 0x243b43)
    label(font, text, r.cx, r.cy, r.h < 38 and 13 or 15, active and night or paper, r.w-13, "center")
end

local function title(fonts, l, text)
    local r = l.title
    fill(r, glass)
    local x,y = r.x+21,r.cy
    rect(x-10,y-7,20,14,3,amber)
    rect(x-5,y-10,9,5,1,amber)
    circle(x,y,5,night)
    circle(x,y,2,amber)
    label(fonts.bold, text, r.x+40, y, l.small and 14 or 17, paper, r.w-51)
    button(fonts.bold, l.close, "Esc   ×", false, glass)
end

local function shade(l)
    local r = l.frame
    if r.y > 0 then
        rect(0,0,l.w,r.y,0,night)
        rect(0,r.y+r.h,l.w,r.y,0,night)
    elseif r.x > 0 then
        rect(0,0,r.x,l.h,0,night)
        rect(r.x+r.w,0,r.x,l.h,0,night)
    end
    for _,dx in ipairs({-1,1}) do
        for _,dy in ipairs({-1,1}) do
            local x,y = r.cx+dx*(r.w/2-9), r.cy+dy*(r.h/2-9)
            rect(x-(dx==1 and 18 or 0),y-1,19,2,0,0xb8ffffff)
            rect(x-1,y-(dy==1 and 18 or 0),2,19,0,0xb8ffffff)
        end
    end
end

function Draw.toast(font, message, y, size)
    local w,h = window.size()
    local width = math.min(w-32,font:width(message,size,0)+32)
    y = y or h-78
    rect((w-width)/2,y-17,width,34,8,glass)
    label(font, message, w/2, y, size, paper, width-21,"center")
end

function Draw.finder(photo)
    local l, fonts = Layout.new(), photo.fonts
    shade(l)
    if photo.print then Bar.guides(photo, l) end
    title(fonts, l, "Fotomodus")
    if window.photoTarget then
        local scale = ("B   %d %%"):format(photo.factor*100)
        button(fonts.bold, l.factor, photo.ultra and scale or "B   Ultra", false, glass)
    end
    button(fonts.bold, l.reset, "R   Zur Figur", false, glass)
    local lens, camera = l.lens, photo.camera
    local field = ("%d°   ·   Tilt %+.0f°   ·   Roll %+.0f°"):format(camera.fov, -math.deg(camera.pitch), math.deg(camera.roll))
    fill(lens,glass)
    label(fonts.bold, (photo.unrestricted and "Frei" or "10 m").."   ·   "..field, lens.cx,lens.cy,
          l.small and 12 or 15, paper,lens.w-14,"center")
    if photo.last then button(fonts.bold, l.last, "Letztes Foto", false, glass) end
    fill(l.finder, glass, 12)
    for i, name in ipairs({"Full HD","4K","8K"}) do
        button(fonts.bold,l[i],name,i==photo.size,night)
    end
    local x,y = l.shutter.cx,l.shutter.cy
    circle(x,y,30,night)
    circle(x,y,26,paper)
    circle(x,y,24,night)
    circle(x,y,20,Panel.hit(l.shutter,input.position()) and mint or paper)
    button(fonts.bold,l.ultra,photo.ultra and "Ultra" or "Spielgrafik",photo.ultra,night)
    button(fonts.bold,l.hide,photo.hide and "Ohne Figur" or "Mit Figur",false,night)
    if photo.print then Bar.draw(photo, l, (Bar.at(l, input.position()))) end
    local width = math.min(l.w-2*l.pad, 720)
    local y = Bar.layout(l).y-(l.small and 23 or 34)
    if l.small then
        rect(l.w/2-width/2,y-11,width,26,8,glass)
        label(fonts.bold,photo.toast or "Klick   Fokus     F   Feld     T / G   Wert     V   Auto     O   Zurück     Enter   Foto",
              l.w/2,y+2,12,paper,width-18,"center")
        return
    end
    rect(l.w/2-width/2,y-26,width,52,10,glass)
    local keys = "WASD   Flug      Rechts ziehen   Blick      Leertaste / Strg   Höhe      Shift   Schnell      C   Fein      Q / E   Rollen      X   Gerade"
    local lensKeys = "Klick   Fokus      Mausrad   Zoom      F   Feld      T / G   Wert      V   Auto      O   Zurücksetzen      Enter   Foto"
    label(fonts.bold, photo.toast or keys, l.w/2,y-10,l.small and 12 or 14,paper,width-18,"center")
    label(fonts.body, lensKeys,l.w/2,y+10,l.small and 12 or 14,mint,width-18,"center")
end

-- This overlay is submitted after readback and never becomes part of the photograph.
function Draw.progress(fonts, shot)
    local w,h = window.size()
    local cx,y = w/2,h*0.915
    local width = w*0.38
    local done = shot.done/shot.count
    local status = not shot.ready and "Landschaft laden" or ("Aufnahme   %d %%"):format(math.floor(done*100))
    rect(cx-width/2,y-h*0.04,width,h*0.08,w/120,glass)
    label(fonts.bold,status,cx-width*0.43,y-h*0.009,w/73,paper,width*0.57)
    label(fonts.body,"Esc   Abbrechen",cx+width*0.43,y-h*0.009,w/85,quiet,width*0.35,"right")
    rect(cx-width*0.43,y+h*0.015,width*0.86,h/210,0,0x30474d)
    if done>0 then rect(cx-width*0.43,y+h*0.015,width*0.86*done,h/210,0,mint) end
end

local states = {
    posting="Lindenbote veröffentlicht das Foto …",
    sent="In #bilder-aus-dem-spiel veröffentlicht",
    refused="Veröffentlichung abgelehnt. Bitte prüfe deine Rolle.",
    invalid="Diese Kopie konnte nicht gesendet werden.",
    busy="Der Lindenbote ist beschäftigt. Versuche es später erneut.",
    offline="Der Lindenbote ist gerade nicht erreichbar.",
    unknown="Antwort fehlt. Bitte prüfe den Kanal vor einem neuen Versuch.",
}

function Draw.status(sender)
    if sender.status == "upload" then
        return ("Übertragung   %d %%"):format(math.floor(100*math.max(sender.acked,0)/sender.size))
    end
    return states[sender.status]
end

function Draw.review(photo, session)
    local l, fonts, last = Layout.new(), photo.fonts, photo.last
    local confirm = photo.mode=="confirm"
    rect(0,0,l.w,l.h,0,night)
    title(fonts, l, confirm and "Discord" or "Vorschau")
    local w = l.close.x - l.title.x - l.title.w - 24
    local info = confirm and "Lindenbote  ·  #bilder-aus-dem-spiel" or
        ("PNG    %d × %d    ·    Bilder / RoleplayCity"):format(last.w,last.h)
    -- In a small window the notice of a restart takes this room.
    if not (l.small and session.restartAt) then
        label(fonts.bold, info, l.close.x-12-w/2, l.title.cy, l.small and 13 or 16, confirm and amber or mint,w,"center")
    end
    local darkroom = not confirm and photo.darkroom
    local tray = darkroom and Tray.new(l)
    local r = tray and tray.photo or l.review
    photo.reviewed = last.share and pictures.review(r.x, r.y, r.w, r.h, darkroom and darkroom.compare or false)
    if not photo.reviewed then
        label(fonts.bold,"Das Original ist gespeichert. Keine Vorschau verfügbar.",r.cx,r.cy,16,paper,r.w,"center")
    end
    local text
    if confirm then
        text = "Diese Kopie wird für alle im Kanal sichtbar."
        button(fonts.bold,l.post,"Auf Discord veröffentlichen",true)
        button(fonts.bold,l.back,"Abbrechen")
    else
        local share = photo:shareable(session)
        local name = tray and drawTray(fonts, tray, darkroom)
        text = photo.toast or photo.message or (photo.sent and Draw.status(photo.sent)) or
               name and name.."   ·   Leertaste oder Maus auf dem Foto halten zeigt das Original" or "Auf diesem Gerät gespeichert"
        if darkroom and (darkroom.saving or darkroom:changed()) then
            local savable = darkroom:savable()
            button(fonts.bold,l.save,darkroom.saving and "Fassung wird gespeichert …" or savable and "S   Fassung speichern"
                   or "Fassung gespeichert",savable and not share)
        end
        if share then button(fonts.bold,l.share,"Über Lindenbote teilen",true) end
        button(fonts.bold,l.redo,"Neues Foto",not share)
    end
    label(fonts.body,text,l.w/2,tray and tray.text.cy or r.y+r.h+l.gap+l.close.h/2,l.small and 13 or 16,quiet,l.w-2*l.pad,"center")
end

return Draw
