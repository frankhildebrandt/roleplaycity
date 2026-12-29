local Panel = require("games.linden.ui.panel")
local Bridge = require("games.linden.packages.bridge")
local Packages = {}
local paper, mint, soft, amber = 0xfff9ee, 0x91e2c6, 0xaac0c2, 0xffc399

function Packages.control(ui, l)
    local p, x, y = ui.packs, input.position()
    local function hit(area) return input.clicked(0) and Panel.hit(area, x, y) end
    for i, area in ipairs(l.tabs) do if hit(area) then return ui:select(i) end end
    if not p or p.pending then return hit(l.back) end
    if hit(l.back) then
        if p.confirm then p.confirm = nil return end
        return true
    end
    if hit(l.rows[1]) or input.pressed(string.byte("M")) then
        if p.bridge then Bridge.disable(p) else Bridge.enable(p) end
    elseif p.bridge and not p.preview and (hit(l.rows[3]) or input.pressed(string.byte("L"))) then
        Bridge.toggleLab(p)
    elseif (hit(l.rows[5]) or input.pressed(string.byte("R"))) and (p.preview or p.labor) then
        p:reset()
        p.note = "Vorschau beendet"
    elseif p.confirm then
        if hit(l.rows[6]) or input.down(key.ctrl) and input.pressed(key.enter) then p:publish(ui.hud.dispatch) end
    elseif hit(l.next) or input.pressed(key.enter) then
        p:publish(ui.hud.dispatch)
    end
end

local function message(p)
    if p.labor then return p.labor.failure or "Nur lokale Änderungen. Live-Freigabe im Labor gesperrt." end
    if p.confirm then return "Bestätigen in der Zeile oben oder Strg + Eingabe" end
    if p.pending then return "Freigabe läuft" end
    if not p.connected then return "Live-Freigabe nicht verfügbar" end
    if p.preview then
        if p.preview.base ~= p.live.revision then return "Server aktualisiert. Bitte erneut testen." end
        if not p.preview.displayed then return "Schließe F5 für die lokale Vorschau vor Ort." end
        if not p:canPublish() then return "Diese Fassung ist bereits aktiv." end
    end
    return p.note or "M  ·  Verbindung für diese Sitzung"
end

function Packages.draw(ui, l, tabs)
    local f, p = ui.hud.fonts, ui.packs
    local size = l.small and 13 or 17
    Panel.draw(l, f, "Werkstatt", "F5  ·  Lua", tabs, 5)
    local function row(i, text, color, clickable)
        local r = l.rows[i]
        if clickable then Panel.row(r, false) end
        Panel.label(f.bold, text, r.x+10, r.cy, size, color, r.w-20)
    end
    Panel.button(f.bold, l.back, p and p.confirm and "Abbrechen" or "Schließen", false, l.small)
    if not p then return row(1, "Pakete nicht verfügbar", soft) end
    row(1, p.bridge and "M  ·  MCP trennen" or "M  ·  MCP verbinden", mint, true)
    local count = #p.live.list
    row(2, ("Serverstand %d    ·    %d %s"):format(p.live.revision, count, count == 1 and "Paket" or "Pakete"), soft)
    local preview = p.preview
    if preview then
        local spec = preview.target or preview.removed
        local verb = preview.target and "Vorschau" or "Entfernen"
        row(3, ("%s    ·    %s  v%d"):format(verb, preview.id, spec.version), amber)
        local a = spec.anchor
        row(4, ("%s    ·    %d Objekte    ·    %.1f / %.1f"):format(
            spec.title or "Deko", #spec.objects, a.x, a.z), paper)
        row(5, "R  ·  Vorschau verwerfen", soft, true)
        if p.confirm then
            local confirm = preview.target and "Für alle aktivieren" or "Für alle entfernen"
            row(6, confirm .. "    ·    " .. preview.id, amber, true)
        end
    else
        local lab = p.labor
        local label = lab and "L  ·  Lua-Labor schließen" or "L  ·  Lokales Lua-Labor erlauben"
        row(3, p.bridge and label or "MCP ist ausgeschaltet", lab and amber or paper, p.bridge)
        if lab then
            row(4, lab.program and ("Probe  ·  " .. lab.program.id .. "   /   " .. lab.generation)
                or "Bereit für Lua und Modelle aus deinem Projekt.", soft)
            row(5, "R  ·  Probe verwerfen", soft, true)
            row(6, "Y  ·  Vor Ort interagieren", mint)
        else
            row(4, "Lade eine Vorschau aus dem Projekt.", soft)
            row(5, "Nur deine Figur sieht die Vorschau.", soft)
        end
    end
    Panel.label(f.body, message(p), l.x, l.note, size, p.confirm and amber or mint, l.size)
    Panel.button(f.bold, l.next, p.labor and "Nur lokal" or p.confirm and "Bestätigung oben" or "Freigeben",
        p:canPublish() and not p.confirm, l.small)
end

return Packages
