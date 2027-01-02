local Presets = require("games.linden.settings.presets")
local Options = require("games.linden.settings.options")
local Driving = require("games.linden.settings.driving")
local Underwear = require("games.linden.character.underwear")
local Gamepad = require("games.linden.gamepad")
local Panel = require("games.linden.ui.panel")
local sectionSize = 8
local Settings = {render = require("games.linden.settings.draw")}
Settings.__index = Settings

function Settings.new(config, fonts)
    local suffix = config.name:gsub(".", function(c) return ("%02x"):format(c:byte()) end)
    local id = config.lab and "linden-lab-settings-v1" or "linden-settings-v1-" .. suffix
    local tabs = config.lab and {unpack(Options.tabs, 1, 4)} or Options.tabs
    local values = Options.read(not config.hidden and storage.read(id))
    return setmetatable({key = id, tabs = tabs, fonts = fonts, values = values, persist = not config.hidden}, Settings)
end

function Settings:open(page)
    self.page, self.row, self.active = page or 1, 1, true
    self.draft = Options.read(Options.pack(self.values))
    self.failure = nil
end

-- A long page stays one keyboard list, even when the window needs two sections.
function Settings:layout()
    local count = #Options.pages[self.page]
    local l = Panel.layout(#self.tabs, count)
    l.offset = 0
    if count > sectionSize and l.rows[1].h < 26 then
        l = Panel.layout(#self.tabs, sectionSize + 1)
        l.offset = self.row > sectionSize and sectionSize or 0
        local bar = table.remove(l.rows, 1)
        local width = (bar.w - 6) / 2
        l.sections = {
            Panel.rect(bar.x, bar.y, width, bar.h),
            Panel.rect(bar.x + width + 6, bar.y, width, bar.h),
        }
        while #l.rows + l.offset > count do table.remove(l.rows) end
    end
    l.compact = l.small or l.rows[1].h < 48
    return l
end

function Settings:cancel()
    self.draft, self.active, self.graphics = nil, false, nil
end

function Settings:save()
    local code = Options.pack(self.draft)
    if self.persist and not storage.write(self.key, code) then
        self.failure = true
        return
    end
    self.values = self.draft
    self:cancel()
end

-- Preview graphics, game sounds and incoming voices. Mouse capture and the microphone require an explicit save. Getting
-- in or out of a car can change the graphics as well.
function Settings:apply(client)
    local preset = self.draft or self.values
    local level = Driving.level(client, preset)
    if not self.graphics or self.level ~= level then
        self.level = level
        local graphics = Driving.ease(Options.graphics(preset), level)
        client.scene:configure(graphics)
        if self.persist then window.limit(graphics.limit) end
        self.graphics = graphics
        Underwear.bareMode = preset.bareTorso
        if client.sound then client.sound:configure(preset) end
        if client.voice then
            client.voice.headphones = preset.spatial == 1
            client.voice.nearVolume = (preset.nearVolume - 1) / 8
            client.voice.callVolume = (preset.callVolume - 1) / 8
        end
    end
    if self.applied == self.values then return end
    self.applied = self.values
    local v = self.values
    client.camera.locked = v.capture == 2
    client.camera.sensitivity = (v.sensitivity + 1) * 0.001
    client.camera.inverted = v.invert == 2
    Gamepad.hands = v.rumble == 2
    if not client.voice then return end
    client.voice:configure(v.voice == 2 and "auto" or "push", v.threshold)
    client.microphoneOff = v.voice == 3
end

local function change(self, row, by)
    local key, _, names = unpack(Options.pages[self.page][row])
    self.row = row
    if Options.blocked(key) then return end
    if key == "profile" then
        local current = Presets.index(self.draft)
        if current == #names then current = by == 1 and 0 or 1 end
        Presets.apply(self.draft, (current - 1 + by) % (#names - 1) + 1)
    else
        self.draft[key] = (self.draft[key] - 1 + by) % #names + 1
    end
    self.graphics, self.failure = nil, nil
end

local function tab(self, step)
    self.page, self.row = (self.page - 1 + step) % #self.tabs + 1, 1
end

function Settings:control()
    if not window.focused() then return end
    local pressed, rows = input.pressed, Options.pages[self.page]
    if pressed(key.escape) or pressed(key.f3) or pressed(string.byte("O")) then return self:cancel() end
    if pressed(key.enter) then return self:save() end
    if pressed(key.tab) or pressed(string.byte("E")) then return tab(self, 1) end
    if pressed(string.byte("Q")) then return tab(self, -1) end
    if pressed(key.up) then self.row = (self.row-2) % #rows + 1 end
    if pressed(key.down) then self.row = self.row % #rows + 1 end
    if pressed(key.left) then return change(self, self.row, -1) end
    if pressed(key.right) or pressed(key.space) then return change(self, self.row, 1) end
    if not input.clicked(0) then return end
    local x, y = input.position()
    local layout = self:layout()
    if Panel.hit(layout.back, x, y) then return self:cancel() end
    if Panel.hit(layout.next, x, y) then return self:save() end
    for i, area in ipairs(layout.tabs) do
        if Panel.hit(area, x, y) then return tab(self, i - self.page) end
    end
    if layout.sections then
        if Panel.hit(layout.sections[1], x, y) then self.row = 1 return end
        if Panel.hit(layout.sections[2], x, y) then self.row = sectionSize + 1 return end
    end
    for i, r in ipairs(layout.rows) do
        if Panel.hit(r, x, y) then return change(self, i + layout.offset, x < r.x + r.w * 0.69 and -1 or 1) end
    end
end

return Settings
