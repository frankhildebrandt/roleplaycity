local Atlas = require("games.linden.island.atlas")
local Placement = require("games.linden.workshop.placement")
local Project = require("games.linden.workshop.project")
local Tools = {}

function Tools:notice(message, err)
    self.view.message, self.view.error = message, err
    self.messageUntil = self.time + (err and 5 or 2.8)
end

function Tools:mode(name, lift)
    self.moving, self.hover, self.view.selected = nil, nil, nil
    self.scene.objects.hidden, self.scene.objects.preview = nil, nil
    self.view.mode, self.view.lift = name, lift or 0
end

function Tools:choose(id)
    local v = self.view
    v.items, v.index = self.project.items, 1
    for i, item in ipairs(v.items) do
        if id == item.id then v.index = i end
    end
    v.scroll = math.max(1, v.index - self.ui:capacity() + 1)
    self:mode("place")
end

function Tools:changed()
    local placing = self.view.mode == "place"
    self:mode(placing and "place" or "select", placing and self.view.lift)
    self.scene:replace(self.project:rebuild(), false)
    self.confirmExit = nil
end

function Tools:loadPackage()
    local packs = self.packages
    local id = packs.preview and packs.preview.id or self.packID
    self.packID = id
    local spec, err = require("engine.packages.source").compile(id, packs.live.services)
    if not spec then return self:notice(err, true) end
    if not packs:stage("put\n" .. spec.code) then return self:notice(packs.note, true) end
    self:notice(id .. " v" .. spec.version .. "  ·  Eingabe für Menü  ·  X für Stopp")
    return true
end

function Tools:reload()
    if self.packages and (self.packID or self.packages.preview) then
        return self:loadPackage()
    end
    local ok, new = pcall(Project.load, self.project.layout, self.project)
    if not ok then
        print("Reload failed", new)
        return self:notice("F5 abgebrochen. " .. tostring(new):gsub("^.-:%d+: ", ""), true)
    end
    self.project = new
    self.scene:replace(new.world, true)
    local id, lift = self.view.items[self.view.index].id, self.view.lift
    self:choose(id)
    if self.view.items[self.view.index].id == id then self.view.lift = lift end
    self:notice("Lua und Modelle neu geladen  ·  " .. #new.items .. " im Katalog")
end

function Tools:save()
    if self.project.doc:save() then
        self.confirmExit = nil
        self:notice("Gespeichert in games/linden/placements/bauplan.lua")
    else
        self:notice("Bauplan geändert oder schreibgeschützt. Strg/Cmd+C kopiert deinen Entwurf.", true)
    end
end

function Tools:quit()
    if self.project.doc.dirty and (not self.confirmExit or self.confirmExit < self.time) then
        self:notice("Ungespeicherte Änderungen. Mit Strg/Cmd+S sichern oder erneut Esc zum Verwerfen.", true)
        self.confirmExit = self.messageUntil
    else
        self.done = true
    end
end

function Tools:travel(action)
    local target = Atlas.targets[action:match("^travel:(.+)$")]
    self.camera:travel(target)
    self.view.location, self.view.message = target.name, nil
end

function Tools:height(name)
    local v = self.view
    if v.mode == "select" then return end
    if name == "surface" then
        self.camera:place(self.project.world, self.ui:stageWidth())
        local ray = self.camera:ray(input.position())
        local hit = self.camera:surface(self.project.world, ray)
        if not hit then return self:notice("Auf eine Fläche zeigen", true) end
        v.lift = hit
    elseif name == "ground" then
        v.lift = 0
    else
        local step = input.down(key.shift) and 0.01 or 0.1
        v.lift = math.max(0, v.lift + (name == "raise" and step or -step))
    end
    local value = ("%.3f"):format(v.lift):gsub("%.", ",")
    self:notice("Höhe über Boden  " .. value .. " m  ·  R / F ändern  ·  0 zurück")
end

function Tools:command(name)
    local v, doc = self.view, self.project.doc
    local index = tonumber(name:match("^item:(%d+)$"))
    if index then
        v.index = index
        self:mode("place")
    elseif name == "place" or name == "select" then self:mode(name)
    elseif name == "rotateLeft" or name == "rotateRight" then
        local step = input.down(key.shift) and 1 or 15
        v.yaw = (v.yaw + (name == "rotateLeft" and step or -step)) % 360
    elseif name == "raise" or name == "lower" or name == "surface" or name == "ground" then
        self:height(name)
    elseif name == "snap" then v.snap = not v.snap
    elseif name == "collisions" then v.hitboxes = not v.hitboxes
    elseif name == "reload" then self:reload()
    elseif name == "help" then self.help = true
    elseif name == "map" then self.map:open(self:marker())
    elseif name == "save" then self:save()
    elseif name == "copy" then
        window.copy(doc.text)
        self:notice("Lua-Bauplan kopiert")
    elseif name == "delete" then
        local item = self.moving or self.hover
        if item then
            doc:change(item.index, nil)
            self:changed()
            self:notice("Objekt entfernt  ·  Z macht die Änderung rückgängig")
        end
    elseif name == "undo" or name == "redo" then
        if doc[name](doc) then
            self:changed()
            self:notice(name == "undo" and "Rückgängig gemacht" or "Wiederhergestellt")
        end
    elseif name == "scrollUp" then v.scroll = v.scroll - 1
    elseif name == "scrollDown" then v.scroll = v.scroll + 1
    elseif name == "quit" or name == "cancel" then
        if self.moving then self:mode("select") else self:quit() end
    end
end

-- Selection only covers the editable layer. Scripted landmarks stay in their source modules.
function Tools:point(mx, my, accept)
    local v, camera, project = self.view, self.camera, self.project
    local ray = camera:ray(mx, my)
    if v.mode == "select" then
        self.hover = Placement.pick(project.objects, camera.eye, ray)
        if self.hover then
            local item = self.hover
            v.x, v.y, v.z, v.selected = item.x, item.y, item.z, item.index
            if accept then
                local lift = project.doc.rows[item.index].lift or 0
                local x, z = camera:ground(project.world, ray, lift)
                if not x then return end
                self:choose(item.shape.id)
                v.lift = lift
                self.moving, self.scene.objects.hidden = item, item
                self.offsetX, self.offsetZ = item.x - x, item.z - z
                v.mode, v.yaw = "move", math.deg(item.yaw) % 360
            end
        elseif accept then self:notice("Nur Objekte aus dem eigenen Bauplan sind verschiebbar.") end
        return
    end
    local x, z = camera:ground(project.world, ray, v.lift)
    if not x then return end
    if self.moving then x, z = x + self.offsetX, z + self.offsetZ end
    if v.snap then x, z = math.floor(x * 2 + 0.5) / 2, math.floor(z * 2 + 0.5) / 2 end
    local row = {id = v.items[v.index].id, x = x, z = z, yaw = v.yaw}
    if v.lift ~= 0 then row.lift = v.lift end
    if self.moving then row.scale = project.doc.rows[self.moving.index].scale end
    local item = project.origin:preview(row.id, row)
    local problem = Placement.check(project.world, item, self.moving)
    self.scene.objects.preview = item
    v.x, v.y, v.z, v.valid, v.reason = item.x, item.y, item.z, not problem, problem
    if not accept then return end
    if problem then return self:notice(problem, true) end
    project.doc:change(self.moving and self.moving.index, row)
    self:changed()
    v.message = nil
end

return Tools
