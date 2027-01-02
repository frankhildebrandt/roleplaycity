if arg[3] == "emotes" then return require("tests.emote_graphics") end

local Game = require("games.linden")
local Style = require("games.linden.client")
local Area = require("games.linden.gestures.area")
local Beds = require("games.linden.rest.beds")
local Gestures = require("games.linden.gestures")
local Layout = require("games.linden.gestures.layout")
local Poses = require("games.linden.gestures.poses")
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

-- Show the page with the poses on foot, on a bench and in bed.
local function poses(width)
    local x, z, yaw = me.x, me.z, me.yaw
    local bench, bed
    for _, item in ipairs(world.objects.all) do
        if not bench and item.shape.id == "bank" then bench = world.grid:at(item.x, item.z).seats[1] end
    end
    for _, one in ipairs(Beds.list(world)) do
        if not bed and one.item.shape.id == "krankenhaus_liege" then bed = one end
    end
    for name, place in pairs({stehend = {spot = {x = x, z = z, yaw = yaw}}, sitzend = {spot = bench, sitting = true, pose = 10},
                              liegend = {spot = bed, bed = bed.id}}) do
        me.x, me.z, me.yaw = place.spot.x, place.spot.z, place.spot.yaw
        me.state.sitting, me.state.bed, me.state.pose = place.sitting or false, place.bed, place.pose
        menu:open(me, actors, world)
        menu.area = Area.open(menu, Poses)
        capture(("haltungsmenue-%s-%d"):format(name, width))
    end
    me.x, me.z, me.yaw, me.state.sitting, me.state.bed, me.state.pose = x, z, yaw, false, nil, nil
end

for _, size in ipairs({{1240, 780}, {1280, 720}, {560, 420}}) do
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
    poses(w)
    menu:close()
end
print("PASS gestures at three resolutions")
