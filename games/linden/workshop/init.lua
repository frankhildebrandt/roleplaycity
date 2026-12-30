local Scene = require("engine.client.scene")
local Fonts = require("engine.client.fonts")
local Camera = require("games.linden.workshop.camera")
local Map = require("games.linden.map")
local Project = require("games.linden.workshop.project")
local UI = require("games.linden.workshop.ui")
local Guides = require("games.linden.workshop.guides")
local help = require("games.linden.workshop.help")
local Workshop = require("games.linden.workshop.tools")
local Packages = require("games.linden.workshop.packages")
Workshop.__index = Workshop

function Workshop.new(hidden, filename)
    window.open(1320, 820, "RoleplayCity  ·  Lindenholm  |  Bauansicht", hidden or false)
    window.minimum(800, 540)
    window.limit(hidden and 0 or 60)
    if not hidden then
        local _, _, w, h = window.monitor()
        window.resize(math.min(1320, w - 24), math.min(820, h - 110))
    end
    local fonts = Fonts.new()
    local loading = require("engine.client.loading").new(fonts, hidden)
    if loading then loading:show("Bauplan laden") end
    local layout = loading and loading:load("games.linden.layout") or require("games.linden.layout")
    local style = require("games.linden.client")
    local project = Project.load(layout, nil, filename)
    local self = setmetatable({
        time = 0, project = project, scene = Scene.new(project.world, style, fonts, loading), fonts = fonts,
        camera = Camera.new(style.fov), map = Map.new(fonts), ui = UI.new(fonts),
        view = {scroll = 1, yaw = 0, x = 1303, y = 0.5, z = -2406, location = "Silbersee", snap = true},
    }, Workshop)
    self.scene.objects.onerror = function(shape, reason)
        shape.broken = true
        print("Invalid model", shape.file, reason)
        self:notice(shape.id .. " konnte nicht geladen werden. Erneut exportieren und F5 drücken.", true)
    end
    self:choose("bank")
    self.packages = require("engine.packages.client").new(require("games.linden.packages.services"))
    return self
end

-- The free camera is no traveller and may jump between the islands.
function Workshop:marker()
    return {x = self.camera.x, z = self.camera.z, yaw = -self.camera.yaw, state = {}, roaming = true}
end

local function shortcut()
    if input.command() then
        if input.pressed(string.byte("S")) then return "save" end
        if input.pressed(string.byte("C")) then return "copy" end
    end
    for k, action in pairs({
        [key.tab] = "map", [key.escape] = "cancel", [key.f5] = "reload", [key.f3] = "collisions",
        [key.delete] = "delete", [key.backspace] = "delete",
        R = "raise", F = "lower", T = "surface", ["0"] = "ground",
        H = "help", Q = "rotateLeft", E = "rotateRight", Z = "undo", Y = "redo", G = "snap",
    }) do
        if input.pressed(type(k) == "number" and k or string.byte(k)) then return action end
    end
end

function Workshop:control(dt)
    local v = self.view
    self.hover, self.scene.objects.preview, v.selected, v.reason, v.valid = nil, nil, nil, nil, false
    if v.message and self.time > self.messageUntil then v.message = nil end
    if not window.focused() then return end
    if self.help then
        if input.pressed(key.escape) or input.pressed(string.byte("H")) or input.clicked(0) then self.help = nil end
        return
    end
    if self.map.active then
        return self.map:control(dt, self:marker(), function(action) self:travel(action) end)
    end
    if Packages.control(self) then return end
    local x, y = input.position()
    local button = self.ui:hit(v, x, y)
    local click, wheel = input.clicked(0), input.wheel()
    local action = click and button or shortcut()
    if button and wheel ~= 0 then action = wheel > 0 and "scrollUp" or "scrollDown" end
    if action and action ~= "delete" then self:command(action) end
    v.scroll = math.max(1, math.min(v.scroll, #v.items - self.ui:capacity() + 1))
    self.camera:control(dt, wheel, not button)
    if not button and not self.help and not self.map.active and not input.mouse(1) then
        self.camera:place(self.project.world, self.ui:stageWidth())
        self:point(x, y, click)
    end
    if action == "delete" then self:command(action) end
end

function Workshop:frame(dt, capture)
    self.time = self.time + dt
    self:control(dt)
    local camera, v, doc = self.camera, self.view, self.project.doc
    camera:place(self.project.world, self.ui:stageWidth())
    v.count, v.dirty, v.distance = #doc.rows, doc.dirty, camera.distance
    local marker = self:marker()
    require("games.linden.packages.bridge").poll(self.packages, self.project.world, marker, camera)
    if self.packages.labor then
        self.packages.labor:advance(self.project.world, marker, self.time,
            window.focused() and not input.command() and input.pressed(string.byte("Y")))
    end
    self.scene.objects:probe(self.packages.labor and self.packages.labor.frame)
    self.scene.objects:decorate(self.packages.active)
    self.scene:update(marker, {}, self.time)
    local cell = self.project.world.grid:at(camera.x, camera.z)
    if cell and cell.name then v.location = cell.name end
    self.scene:render(marker, {}, camera, self.time, function() Guides.draw(self) end)
    if self.map.active then
        self.map:render(marker, self.time)
    else
        self.ui:draw(v)
        if self.help then help(self.fonts) end
    end
    Packages.draw(self, marker)
    self.packages:capture()
    if capture then assert(window.screenshot(capture)) end
    window.finish()
end

function Workshop.run()
    local editor = Workshop.new()
    if arg[2] then
        editor.packID = arg[2]
        if editor:loadPackage() then
            editor.camera:travel(editor.packages.preview.target.anchor)
            editor.camera.distance = 6
        end
    end
    local last = clock.now()
    while not editor.done do
        if window.closing() then editor:quit() end
        local now = clock.now()
        editor:frame(math.min(now - last, 0.08))
        last = now
    end
end

return Workshop
