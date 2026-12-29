local Site = require("games.linden.packages.site")
local Recipe = require("engine.packages.recipe")
local publish = require("engine.publish")
local Bridge = {}

-- The desktop tool owns its local directory. An opt-in lasts only for this client session.
function Bridge.enable(packs, directory)
    local home = os.getenv("LOCALAPPDATA") or os.getenv("HOME") or os.getenv("USERPROFILE")
    if not directory and not home then return nil, "Kein lokales Profilverzeichnis" end
    packs.bridge = {path = directory or (home .. "/.roleplaycity/linden/werkstatt"),
                    started = clock.unix(), next = 0}
    packs.note = "Lokale Verbindung aktiv"
    return true
end

-- This transition is available only in the local UI. MCP requests cannot opt themselves in.
function Bridge.toggleLab(packs)
    if not packs.bridge or packs.pending then return end
    if packs.labor then
        packs.labor:reset()
        packs.labor, packs.note = nil, "Lua-Labor beendet"
    elseif packs.preview then
        packs.note = "Vorschau zuerst mit R verwerfen"
    else
        packs.labor = require("games.linden.labor").new()
        packs.note = "Lua-Labor aktiv · nur lokal"
    end
end

function Bridge.disable(packs)
    packs:disconnect()
    packs.note = "MCP aus"
end

function Bridge.run(packs, world, me, camera, data, root)
    if data == "status" then
        local info = Site.status(packs, world, me, camera)
        if packs.labor then info = info .. "\n" .. packs.labor:status() end
        return info
    end
    if data == "lab map" then
        if not packs.bridge or not packs.reloadMap then return nil, "Kartenwechsel nur im Solo-Labor" end
        return packs.reloadMap()
    end
    if data:sub(1, 4) == "lab " then
        if not packs.labor or not packs.bridge then return nil, "Lua-Labor erst im Spiel mit L freischalten" end
        return require("games.linden.labor.commands").run(packs.labor, world, me, camera, data:sub(5), root)
    end
    local shown = data:match("^shown ([a-z0-9_]+)$")
    if shown then
        local p = packs.preview
        if not p or not p.displayed or p.id ~= shown or not p.target then
            return nil, "Erst eine Vorschau vor Ort testen"
        end
        return p.target.code
    end
    local where = data:match("^anchor (%a+)$")
    if where then return Site.anchor(world, me, camera, where) end
    if packs.pending then return nil, "Freigabe läuft" end
    if data == "reset" then
        packs:reset()
        packs.note = "Vorschau beendet"
        return packs.note
    end
    local preview, err = packs:stage(data)
    if not preview then return nil, err end
    return ("Nur lokal · %s · Basis %d"):format(preview.id, preview.base)
end

-- Read one atomically published, fresh request. The only possible outputs use a fixed directory.
function Bridge.poll(packs, world, me, camera)
    local b = packs.bridge
    if not b or clock.now() < b.next then return end
    b.next = clock.now() + 0.1
    local path = b.path .. "/request"
    local file = io.open(path, "rb")
    if not file then return end
    local data = file:read(Recipe.limit+129)
    file:close()
    if not data or #data > Recipe.limit+128 then return end
    local id, stamp, body = data:match("^(%x+) (%d+)\n(.+)$")
    if not id or #id ~= 32 or #stamp ~= 13 or id == b.last then return end
    local time = tonumber(stamp) / 1000
    local age = clock.unix() - time
    if time < b.started or age < -0.5 or age > 5 then return end
    b.last = id
    if body == "screenshot" then
        b.capture = function()
            local ok, saved = pcall(window.screenshot, b.path .. "/shot-" .. id .. "/frame.png")
            local result = ok and saved and "ok\n" or "error\nSpielbild konnte nicht gespeichert werden"
            publish(b.path .. "/reply-" .. id, result)
        end
        return
    end
    local ok, value, err = pcall(Bridge.run, packs, world, me, camera, body, b.path .. "/probe-" .. id)
    if not ok and packs.labor then err = tostring(value):sub(1, 512) end
    local result = ok and value and "ok\n" .. value or "error\n" .. (err or "Vorschau nicht möglich")
    publish(b.path .. "/reply-" .. id, result)
end

return Bridge
