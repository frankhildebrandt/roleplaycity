local Look = require("games.linden.character.look")
local Identity = require("games.linden.character.identity")
local Catalog = require("games.linden.editor.catalog")
local History = require("games.linden.editor.history")
local Layout = require("games.linden.editor.layout")
local Panel = require("games.linden.editor.panel")
local Preview = require("games.linden.editor.preview")
local Templates = require("games.linden.editor.templates")
local Editor = {control = require("games.linden.editor.input")}
Editor.__index = Editor

-- Hex keeps case-sensitive player names distinct on case-insensitive file systems.
local function profileKey(name, version)
    return "linden-v" .. version .. "-" .. name:gsub(".", function(c) return ("%02x"):format(c:byte()) end)
end

function Editor.new(config, fonts)
    local key = profileKey(config.name, 2)
    local code
    if not config.hidden then
        code = storage.read(key)
        if not Look.valid(code) then code = Look.upgrade(storage.read(profileKey(config.name, 1))) end
    end
    return setmetatable({
        fonts = fonts, name = config.name, key = key, persist = not config.hidden,
        desired = code, nextSend = 0,
    }, Editor)
end

function Editor:open(player)
    self.draft = Look.decode(self.desired or player.state.look)
    self.active, self.keyboard, self.page, self.row = true, false, 1, 1
    self.template, self.section = 1, 1
    self.preview, self.history = Preview.new(), History.new()
end

function Editor:select(index)
    self.page, self.row, self.drag = index, 1, nil
    self.preview.zoom = (index == 2 or index == 5) and 0 or 1
    if index == 3 then self:focus(self.section) end
end

function Editor:focus(section)
    self.section, self.row, self.drag = section, 1, nil
    self.preview.player.yaw = section == 3 and 1.05 or 0
    self.preview.zoom = 1
end

-- Keep the custom draft while browsing presets. A manual change starts a fresh draft.
function Editor:set(field, value)
    if value == (self.draft[field] or self.template) then return end
    self.history:record(self)
    if field == "template" then
        if self.template == 1 then self.custom = self.draft end
        self.draft = value == 1 and self.custom or Look.decode(Templates.codes[value])
        self.template = value
    else
        self.template, self.custom, self.draft[field] = 1, nil, value
    end
    if field == "glasses" then self.preview.zoom = 1 end
    if field == "outfit" or field == "pants" then self.preview.zoom = 0 end
end

function Editor:randomize()
    self.history:record(self)
    self.template, self.custom = 1, nil
    if self.page == 1 then
        self.draft = Identity.generate(math.random)
        return
    end
    local choices = Identity.generate(math.random, self.draft)
    Catalog.each(self.page, function(field) self.draft[field] = choices[field] end)
    if self.page == 5 then self.preview.zoom = 0 end
end

function Editor:cancel()
    self.active, self.draft, self.drag = false, nil, nil
    self.preview, self.custom, self.history = nil, nil, nil
end

function Editor:save()
    self.desired, self.nextSend = Look.encode(self.draft), 0
    local saved = not self.persist or storage.write(self.key, self.desired)
    self.message = saved and "Charakter gespeichert" or "Speichern fehlgeschlagen · Nur in dieser Sitzung"
    self.untilTime = clock.now() + (saved and 2 or 5)
    self:cancel()
end

-- Retry after the server's short action cooldown until its snapshot confirms this selection.
function Editor:sync(session)
    if session.closed then
        if self.active then self:cancel() end
        return
    end
    local me = session.players[session.id]
    if not me or not self.desired or me.state.look == self.desired then return end
    local now = clock.now()
    if now < self.nextSend then return end
    session:action("look:" .. self.desired)
    self.nextSend = now + 0.35
end

function Editor:render(renderer, time)
    local layout = Layout.new(self.page, self.section)
    window.begin()
    self.preview:draw(renderer, self.draft, layout, time)
    Panel.draw(self, layout)
end

return Editor
