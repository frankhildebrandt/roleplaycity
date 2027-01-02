local Airfield = require("games.linden.klint.airport.airfield")
local Atlas = require("games.linden.island.atlas")
local Layout = require("games.linden.map.layout")
local Chart = require("games.linden.map.chart")
local Panel = require("games.linden.map.panel")
local Map = {}
Map.__index = Map

local function overview(map)
    local bounds = map.island.bounds
    map.cx, map.cz = (bounds.left + bounds.right) / 2, (bounds.top + bounds.bottom) / 2
    map.zoom, map.drag = 1, nil
end

function Map.new(fonts)
    return setmetatable({fonts = fonts, active = false}, Map)
end

function Map:open(player)
    self.active, self.first, self.island = true, 1, Atlas.island(player)
    local best = math.huge
    for group, category in ipairs(self.island.groups) do
        for i, item in ipairs(category.targets) do
            local distance = (item.x - player.x)^2 + (item.z - player.z)^2
            if distance < best then self.group, self.index, best = group, i, distance end
        end
    end
    overview(self)
end

function Map:cancel()
    self.active, self.drag, self.pin, self.frame = false, nil, nil, nil
end

function Map:cursor()
    if not self.frame then return input.position() end
    local x, y = self.frame:cursor()
    return x, y - self.top
end

function Map:screen(frame)
    self.frame, self.top = frame, 34
    self.height = frame.h - self.top - 23
end

-- A pin marks the meeting point. Travel still uses a server-approved nearby stop.
function Map:locate(pin, player)
    self:open(pin)
    self.pin = pin
    local layout = Layout.new(self, player)
    local x, y = layout:point(pin)
    local distance = (pin.x - player.x)^2 + (pin.z - player.z)^2
    local zoom = distance < 150^2 and 24 or distance < 500^2 and 6 or 3
    layout:move(self, zoom, layout.stage / 2, layout.cy, layout.stage / 2 - x, layout.cy - y)
end

function Map:target()
    return self.island.groups[self.group].targets[self.index]
end

-- Tell the player what stands between them and the selected destination.
function Map:obstacle(player)
    if Airfield.restrictsTravel(player) then return "Erst zum Hauptausgang" end
    if self.freight then return "Mit Paket keine Schnellreise" end
    if player.state.sitting then return "Zum Reisen erst aufstehen" end
    local island = Atlas.island(player)
    if island ~= self.island and not player.roaming then return "Erst zur Fähre · " .. island.port.name end
end

local function travel(map, player, dispatch)
    if map:obstacle(player) then return end
    local target = map:target()
    map:cancel()
    dispatch("travel:" .. target.id)
end

local function selectTarget(map, layout, group, index)
    if map.pin and map.zoom > 6 then
        layout:move(map, 6, layout.stage / 2, layout.cy, 0, 0)
        layout = Layout.new(map, map.pin)
    end
    map.pin = nil
    map.group, map.index, map.drag = group, index, nil
    local x, y = layout:point(map:target())
    if x < 12 or x > layout.stage - 12 or y < 15 or y > layout.h - 40 then
        layout:move(map, map.zoom, 0, 0, layout.stage / 2 - x, layout.cy - y)
    end
end

-- Show the other island's destinations. Getting there still takes the ferry.
local function visit(map, island)
    if island == map.island then return end
    map.island, map.group, map.index, map.first, map.pin = island, 1, 1, 1, nil
    overview(map)
end

function Map:control(dt, player, dispatch)
    if not self.active or not window.focused() then self.drag = nil return end
    if input.pressed(key.escape) or input.pressed(string.byte("M")) then return self:cancel() end
    if input.pressed(key.enter) then return travel(self, player, dispatch) end
    if input.pressed(key.space) or input.clicked(1) then return overview(self) end
    local layout = Layout.new(self, player)
    self.first = layout.rows[1].index
    if input.pressed(key.left) or input.pressed(key.right) then
        local step = input.pressed(key.left) and -1 or 1
        return selectTarget(self, layout, (self.group - 1 + step) % #layout.groups + 1, 1)
    end
    if input.pressed(string.byte("Q")) then return visit(self, Atlas.islands[1]) end
    if input.pressed(string.byte("E")) then return visit(self, Atlas.islands[2]) end
    local step = (input.pressed(key.down) and 1 or 0) - (input.pressed(key.up) and 1 or 0)
    if step ~= 0 then
        return selectTarget(self, layout, self.group, (self.index - 1 + step) % #layout.targets + 1)
    end
    local x, y = self:cursor()
    if self.frame and (y < 0 or y >= self.height or x < 0 or x >= self.frame.w) then self.drag = nil return end
    local wheel = input.wheel()
    if wheel ~= 0 and x >= layout.stage then
        local delta = wheel > 0 and -1 or 1
        local index = self.index + delta
        if index < 1 or index > #layout.targets then return end
        self.first = self.first + delta
        return selectTarget(self, layout, self.group, index)
    end
    if input.clicked(0) then
        if Layout.contains(layout.close, x, y) then return self:cancel() end
        if Layout.contains(layout.go, x, y) then return travel(self, player, dispatch) end
        for i, area in ipairs(layout.islands) do
            if Layout.contains(area, x, y) then return visit(self, Atlas.islands[i]) end
        end
        for i, tab in ipairs(layout.tabs) do
            if Layout.contains(tab, x, y) then return selectTarget(self, layout, i, 1) end
        end
        for _, row in ipairs(layout.rows) do
            if Layout.contains(row, x, y) then return selectTarget(self, layout, self.group, row.index) end
        end
        if x < layout.stage then
            local group, index = layout:pin(x, y)
            if group then return selectTarget(self, layout, group, index) end
            self.drag = true
        end
    elseif self.drag and input.mouse(0) then
        local dx, dy = input.delta()
        local scale = self.frame and self.frame.scale or 1
        layout:move(self, self.zoom, x, y, dx / scale, dy / scale)
    else
        self.drag = nil
        if wheel ~= 0 then layout:move(self, self.zoom * 1.22^wheel, x, y, 0, 0) end
    end
end

function Map:render(player, time)
    if not self.active then return end
    local layout = Layout.new(self, player)
    local x, y = self:cursor()
    for _, row in ipairs(layout.rows) do
        if Layout.contains(row, x, y) then layout.hoverGroup, layout.hover = self.group, row.index end
    end
    if x < layout.stage then layout.hoverGroup, layout.hover = layout:pin(x, y) end
    Chart.draw(self, layout, player, time)
    Panel.draw(self, layout, player)
end

return Map
