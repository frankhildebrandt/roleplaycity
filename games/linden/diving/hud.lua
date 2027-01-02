local Panel = require("games.linden.ui.panel")
local Stations = require("games.linden.diving.stations")
local Breath = require("games.linden.diving.breath")
local Hud = {}
local min, floor, pi = math.min, math.floor, math.pi
local paper, salt, mint, gold, coral = 0xfffcf4, 0xb9d8d8, 0x84ebce, 0xffca65, 0xff977e
local observations = {
    tauchriff = "Zwischen den Blattspitzen blitzt ein Schwarm Seenadeln.",
    tauchglocke = "Am Joch hängt noch der Rest des alten Zugseils.",
    tauchkahn = "Das offene Gatter führte vom Viehdeck an Land.",
    tauchkabel = "Aus dem Mantel des Südfadens ragen blanke Kupferadern.",
    tauchbruch = "Das Gleis endet hinter der letzten beladenen Lore.",
}

local function meters(n)
    return ("%.1f m"):format(n):gsub("%.", ",")
end

local function direction(view, spot)
    local angle = math.atan2(spot.x-view.me.x, view.me.z-spot.z) - view.yaw
    local offset = (angle+pi)%(2*pi)-pi
    if math.abs(offset) < 0.18 then return "geradeaus" end
    if math.abs(offset) > 2.45 then return "hinter dir" end
    return offset < 0 and "links" or "rechts"
end

local function heading(fonts, view, edge, title, caption)
    local w = window.size()
    edge = edge or w
    local span = min(edge-30, math.max(fonts.bold:width(title,18,0), fonts.body:width(caption,15,0))+40)
    local center = min(w/2, edge-span/2-15)
    local y = 18 + (view.lowered or 0)
    overlay.rect(center-span/2, y, span, 62, 12, 0xd60d2932)
    Panel.label(fonts.bold, title, center, y+20, 18, paper, span-22, "center")
    Panel.label(fonts.body, caption, center, y+43, 15, mint, span-22, "center")
end

local function discover(fonts, view, edge)
    local me, state = view.me, view.me.state
    if state.depth then
        local site,d = Stations.mooring(me, 170)
        if not site then return end
        local p, label = site.dive, site.name
        if d < 11 and state.depth > p.depth - 3 then
            return heading(fonts, view, edge, label, observations[site.id])
        end
        local bearing = d < 3 and "an der Boje" or ("Boje %d m %s"):format(floor(d+0.5), direction(view,p))
        return heading(fonts, view, edge, label, bearing.."  ·  Grund bei "..meters(p.depth))
    end
    if state.ragdoll or state.car then return end
    local rack = Stations.near(me, 10)
    if not rack then return end
    local hint = "Verleih "..direction(view,rack).."  ·  Maske, Flasche und Flossen"
    if Stations.rental(me) then
        hint = state.tank and "E  ·  Set zurückgeben" or "E  ·  Tauchset kostenlos leihen"
    end
    heading(fonts, view, edge, "Kielgrund  ·  "..rack.site.name, hint)
end

local function gauge(fonts, x, y, width, name, fill, color)
    local span = width - 134
    Panel.label(fonts.body, name, x, y, 15, paper, 64)
    overlay.rect(x+67, y-3, span, 7, 3, 0x425e64)
    if fill > 0 then overlay.rect(x+67, y-3, math.max(3, span*fill), 7, 3, color) end
    Panel.label(fonts.bold, ("%d %%"):format(floor(fill*100+0.5)), x+width, y, 15, color, 59, "right")
end

-- Keep the two supplies separate even with an empty cylinder. A nearby buddy takes priority over hints.
function Hud.draw(fonts, view, edge)
    local me = view.me
    if not me or not me.state then return end
    local state = me.state
    if edge ~= 0 then discover(fonts, view, edge) end
    if not state.depth then return end
    local w,h = window.size()
    local width, height = min(320,w-32), state.tank and 124 or 98
    local x,y = 18, h - height - 19
    local depth = state.depth == 0 and "Oberfläche" or meters(state.depth).." tief"
    local status = state.stroke == 1 and "Abtauchen" or state.stroke == -1 and "Auftauchen"
        or state.depth == 0 and "Schwimmen" or me.speed > 0.1 and "Tauchen" or "Schweben"
    overlay.rect(x, y, width, height, 12, 0xdf0c2731)
    x, width = x+16, width-32
    Panel.label(fonts.bold, depth, x, y+21, 19, paper, width*0.56)
    Panel.label(fonts.body, status, x+width, y+21, 15, salt, width*0.42, "right")
    gauge(fonts, x, y+50, width, "Atem", state.air, state.air <= Breath.warning and coral or mint)
    if state.tank then
        gauge(fonts, x, y+76, width, "Flasche", state.tank, state.tank < 0.1 and coral or gold)
    end
    local buddy = Breath.partner(view.world, me, view.players)
    local help = buddy and ("E  ·  "..buddy.name.." Luft geben") or "Strg ab   ·   Leertaste auf   ·   Shift schnell"
    Panel.label(fonts.body, help, x, y+height-21, 14, buddy and gold or salt, width)
end

-- A breath warning must also reach somebody looking at a map, settings or the phone.
function Hud.warning(fonts, player)
    local state = player and player.state
    if not state or not state.air then return end
    local message
    if state.ragdoll and state.air < 0.5 then
        message = "Ans Ufer gerettet  ·  Du kommst wieder zu Atem"
    elseif (state.depth or 0) > 0 and state.air <= Breath.warning then
        message = state.air == 0 and "Keine Luft  ·  Notaufstieg" or "Wenig Luft  ·  Leertaste zum Auftauchen halten"
    end
    if not message then return end
    local w,h = window.size()
    local span = min(w-32, fonts.bold:width(message,19,0)+44)
    local y = math.max(144, h*0.28)
    overlay.rect((w-span)/2, y-22, span, 44, 12, 0xf24f2424)
    Panel.label(fonts.bold, message, w/2, y, 19, paper, span-26, "center")
end

return Hud
