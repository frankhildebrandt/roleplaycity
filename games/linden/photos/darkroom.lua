local Filters = require("games.linden.photos.filters")
local Tray = require("games.linden.photos.tray")
local Panel = require("games.linden.ui.panel")
local Darkroom = {}
Darkroom.__index = Darkroom
local sliders = {"brightness", "contrast", "warmth", "saturation"}

-- The edits of one photo. A version of the previous one may still be on its way to the disk.
function Darkroom.new()
    local self = setmetatable({tab = 2, saving = pictures.keeping(), saved = {}}, Darkroom)
    self:reset()
    return self
end

function Darkroom:reset()
    self.filter, self.strength, self.angle = nil, 1, 0
    for _, name in ipairs(sliders) do self[name] = 0 end
end

function Darkroom:choose(index)
    self.filter = index
    if not index then return end
    self.strength, self.angle, self.tab = 1, Filters[index].from or 0, Filters[index].group
end

function Darkroom:look()
    return self.filter and Filters[self.filter]
end

-- Only a look with its own light has a direction.
function Darkroom:lit()
    local look = self:look()
    return look and look.from ~= nil
end

function Darkroom:recipe()
    local recipe = {look = self.strength > 0 and self:look() or nil, strength = self.strength,
                    angle = math.rad(self.angle)}
    for _, name in ipairs(sliders) do recipe[name] = self[name] end
    return recipe
end

-- Equal keys stand for equal pictures.
function Darkroom:key()
    local filter = self.strength > 0 and self.filter or 0
    return ("%d %.2f %d %.2f %.2f %.2f %.2f"):format(filter, filter > 0 and self.strength or 0,
        self:lit() and filter > 0 and self.angle or 0, self.brightness, self.contrast, self.warmth, self.saturation)
end

local untouched = setmetatable({filter = nil, strength = 1, angle = 0, brightness = 0, contrast = 0, warmth = 0,
                                saturation = 0}, Darkroom):key()

function Darkroom:changed()
    return self:key() ~= untouched
end

-- True once the screen shows the chosen version. Nothing else may be shared.
function Darkroom:settled()
    return not pictures.developing() and (self.shown or untouched) == self:key()
end

function Darkroom:savable()
    return self:changed() and not self.saving and not self.saved[self:key()]
end

function Darkroom:save()
    if not self:savable() then return end
    local look = self.strength > 0 and self:look()
    if pictures.keep(self:recipe(), look and look.file or "bearbeitet") then self.saving = self:key() end
end

-- Returns a message when a version has reached the disk. New settings wait until the last ones are visible.
function Darkroom:update(visible)
    local message
    if self.saving then
        local busy, path = pictures.keeping()
        if not busy then
            if path ~= "" and type(self.saving) == "string" then self.saved[self.saving] = true end
            self.saving = false
            message = path ~= "" and "Gespeichert   ·   " .. path:match("[^/\\]+$")
                or "Die Fassung konnte nicht gespeichert werden."
        end
    end
    if not visible then return message end
    if not self.sheet then
        local recipes = {}
        for i, look in ipairs(Filters) do recipes[i] = {look = look, angle = math.rad(look.from or 0)} end
        self.sheet = pictures.samples(recipes)
    end
    if not self:settled() and not pictures.developing() and pictures.develop(self:recipe()) then
        self.shown = self:key()
    end
    return message
end

local function clamp(value, lo, hi)
    return math.max(lo, math.min(hi, value))
end

local function pick(self, tray, x, y)
    for name, r in pairs(tray:sliders(self)) do
        if Panel.hit(r, x, y) then self.drag = name return true end
    end
    for i, r in ipairs(tray.tabs) do
        if Panel.hit(r, x, y) then self.tab = i return true end
    end
    for index, r in pairs(tray:tiles(self.tab)) do
        if Panel.hit(r, x, y) then self:choose(index > 0 and index or nil) return true end
    end
    if self.tab == 3 and Panel.hit(tray.reset, x, y) then self:reset() return true end
    self.holding = Panel.hit(tray.photo, x, y)
    return self.holding
end

local function struck(code)
    return input.pressed(code) or input.repeated(code)
end

local function step(code, back)
    return (struck(code) and 1 or 0) - (struck(back) and 1 or 0)
end

-- Returns true while the mouse works on the photo, so the same click cannot press a button below.
function Darkroom:control(l)
    local tray = Tray.new(l)
    local x, y = input.position()
    local used = input.clicked(0) and pick(self, tray, x, y)
    if not input.mouse(0) and not used then self.drag, self.holding = nil, nil end
    if self.drag then
        local r = tray:sliders(self)[self.drag]
        if r then self[self.drag] = Tray.value(self.drag, r, x) end
    end
    self.compare = self.holding or input.down(key.space)
    local turn = step(key.right, key.left)
    if turn ~= 0 then
        local index = ((self.filter or 0) + turn) % (#Filters + 1)
        self:choose(index > 0 and index or nil)
    end
    if self.filter then
        self.strength = clamp(self.strength + 0.05 * step(key.up, key.down), 0, 1)
        if self:lit() then
            self.angle = (self.angle + 15 * step(string.byte("E"), string.byte("Q")) + 180) % 360 - 180
        end
    end
    if input.pressed(string.byte("R")) then self:reset() end
    if input.pressed(string.byte("S")) then self:save() end
    return used or self.drag ~= nil
end

return Darkroom
