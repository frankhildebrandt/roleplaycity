if arg[3] == "emotes" then return require("tests.emote_graphics") end

local Game = require("games.linden")
local Style = require("games.linden.client")
local Gestures = require("games.linden.gestures")
local Layout = require("games.linden.gestures.layout")
local Templates = require("games.linden.editor.templates")

-- Render the palette over the real scene without a client session or persistent profile.
window.open(1240, 780, "Gesten", true)
window.limit(0)
local fonts = require("engine.client.fonts").new()
local world = require("engine.world").new(Game.layout)
local scene = require("engine.client.scene").new(world, Style, fonts)
local camera = require("engine.client.camera").new()
local me = Game.spawn(1, "Local")
me.state.look, me.state.walk = Templates.codes[5], 2
me.level, me.distance = 0, 0
local actors = {me}
local menu = Gestures.new(fonts, function() error("Unexpected action while drawing") end)

-- A single-density display can exercise doubled HUD coordinates with 'check3d gestures retina'.
local function doubled()
    local size = window.size
    local w, h = size()
    window.size = function() return w / 2, h / 2 end
    overlay.push(0, 0, 2)
    menu:render()
    overlay.pop()
    window.size = size
end

local function capture(name, retina)
    scene:update(me, actors, 1, true)
    camera:place(world, Style.viewpoint(camera, me, scene.avatars[1]))
    scene:render(me, actors, camera, 1)
    if retina then doubled() else menu:render() end
    assert(window.screenshot("build/" .. name .. ".png"))
    window.finish()
end

for _, size in ipairs({{1240, 780}, {560, 420}}) do
    window.resize(unpack(size))
    window.begin()
    window.finish()
    assert(not window.visible())
    local w, h = window.size()
    local pw, ph = window.renderSize()
    assert(math.abs(w - size[1]) <= 1 and math.abs(h - size[2]) <= 1)
    print(("Gesten %d x %d (%d x %d px)"):format(w, h, pw, ph))
    menu:open(me)
    capture("gesten-" .. w)
    menu.index = Layout.count
    capture("gehstil-" .. w)
    if arg[3] == "retina" and pw == w then
        window.resize(w * 2, h * 2)
        window.begin()
        window.finish()
        local rw, rh = window.size()
        assert(rw == w * 2 and rh == h * 2 and not window.visible())
        print(("Simulated 2x at %d x %d px"):format(rw, rh))
        menu.index = 12
        capture("gesten-" .. w .. "-2x", true)
    end
    me.state.emote, me.state.wave = 13, 1
    menu:open(me)
    capture("tanzmenue-" .. w)
    for group, style in ipairs(menu.area.page.groups) do
        if style.pole then menu.area.group, menu.area.item = group, 1 end
    end
    capture("poledance-" .. w)
    me.state.emote, me.state.wave = nil, 0
    menu:close()
end
print("PASS gestures at both resolutions")
