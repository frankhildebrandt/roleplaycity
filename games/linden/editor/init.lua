local Look = require("games.linden.character.look")
local Layout = require("games.linden.editor.layout")
local Panel = require("games.linden.editor.panel")
local Preview = require("games.linden.editor.preview")
local Editor = {control = require("games.linden.editor.input")}
Editor.__index = Editor

-- Hex keeps case-sensitive player names distinct on case-insensitive file systems.
local function profileKey(name)
    return "linden-v1-" .. name:gsub(".", function(c) return ("%02x"):format(c:byte()) end)
end

function Editor.new(config, fonts)
    local key = profileKey(config.name)
    local code = not config.hidden and storage.read(key)
    return setmetatable({
        fonts = fonts, name = config.name, key = key, persist = not config.hidden,
        desired = Look.valid(code) and code or nil, nextSend = 0,
    }, Editor)
end

function Editor:open(player)
    self.draft = Look.decode(self.desired or player.state.look)
    self.active, self.keyboard, self.page, self.row = true, false, 1, 1
    self.preview = Preview.new()
end

function Editor:select(index)
    self.page, self.row, self.drag = index, 1, nil
    self.preview.zoom = index == 4 and 0 or 1
end

function Editor:randomize()
    for _, key in ipairs(Look.fields) do self.draft[key] = math.random(Look.limits[key]) end
    if math.random() < 0.6 then self.draft.beard = 1 end
    if math.random() < 0.5 then self.draft.glasses = 1 end
end

function Editor:cancel()
    self.active, self.draft, self.drag, self.preview = false, nil, nil, nil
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
    local layout = Layout.new(self.page)
    window.begin()
    self.preview:draw(renderer, self.draft, layout, time)
    Panel.draw(self, layout)
end

return Editor
