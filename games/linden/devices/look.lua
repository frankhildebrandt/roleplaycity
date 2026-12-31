-- The personal side of the phone: background, light or dark, and the ringtone.
local wallpaper = require("games.linden.devices.wallpaper")
local Icons = require("games.linden.devices.icons")
local Widgets = require("games.linden.devices.widgets")
local Look = {title = "Anzeige und Klang", label = "Anzeige", icon = "look", color = 0x8a4e5e}
Look.rings = {{id = "klassik", name = "Fordham 68"}, {id = "kai", name = "Crown Chimes"}, {id = "disko", name = "Side B"},
              {id = "moewe", name = "Mist Wharf"}}

function Look.ring(id)
    for i, ring in ipairs(Look.rings) do if ring.id == id then return ring, i end end
    return Look.rings[1], 1
end

local function thumbnail(ui, scene, chosen, x, y, w, h)
    local hot = ui:area("@wall " .. scene.id, x, y, w, h + 24)
    overlay.rect(x - 4, y - 4, w + 8, h + 8, 12, chosen and ui.theme.accent or hot and ui.theme.quiet or ui.theme.stroke)
    overlay.push(x, y, w / 324)
    wallpaper.draw({w = 324, h = h * 324 / w, phone = true}, scene.id)
    overlay.pop()
    ui:text(scene.name, x + w / 2, y + h + 17, 14, chosen and ui.theme.accent or ui.theme.soft, w + 6, "center", chosen and "bold")
end

local function maker(ui)
    local label = (ui.phone and "Fordham One" or "Fordham Slate") .. "   ·   Entwickelt in Klint"
    local half = ui.fonts.body:width(label, 14, 0) / 2
    Icons.draw("fordham", ui.w / 2 - half - 8, ui.h - 46, 20, ui.theme.accent)
    ui:text(label, ui.w / 2 + 10, ui.h - 46, 14, ui.theme.soft, ui.w - 60, "center")
end

function Look.draw(ui, _, hud)
    local x, w = Widgets.column(ui, 506)
    local memory, count = hud.memory, #wallpaper.scenes
    ui:text("Hintergrund", x + 3, 105, 16, ui.theme.soft, w, nil, "bold")
    local width = math.min(76, (w - (count - 1) * 14) / count)
    local gap = (w - count * width) / math.max(1, count - 1)
    for i, scene in ipairs(wallpaper.scenes) do
        thumbnail(ui, scene, scene.id == memory:get("wall"), x + (i - 1) * (width + gap), 124, width, width * 1.7)
    end
    local y = 124 + width * 1.7 + 40
    Widgets.setting(ui, "@dark", "Darstellung", memory:get("dark") == "1" and "Dunkel" or "Hell", y, "look")
    Widgets.setting(ui, "@ring", "Klingelton", Look.ring(memory:get("ring")).name, y + 66, "audio")
    Widgets.setting(ui, "@listen", "Probe hören", "Spielt den Klingelton einmal", y + 132, "speaker")
    maker(ui)
end

function Look.press(action, _, hud)
    local wall = action:match("^wall (%a+)$")
    if wall then hud.memory:set("wall", wall)
    elseif action == "dark" then hud.memory:set("dark", hud.memory:get("dark") == "1" and 0 or 1)
    elseif action == "ring" then
        local _, index = Look.ring(hud.memory:get("ring"))
        hud.memory:set("ring", Look.rings[index % #Look.rings + 1].id)
        hud:chime("ring" .. hud.memory:get("ring"))
    elseif action == "listen" then hud:chime("ring" .. hud.memory:get("ring")) end
end

return Look
