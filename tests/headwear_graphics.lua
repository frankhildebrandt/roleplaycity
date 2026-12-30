local Accessories = require("games.linden.character.accessories")
local Clothing = require("games.linden.character.clothing")
local Headwear = require("games.linden.character.accessories.headwear")
local Hair = require("games.linden.character.hair_motion")
local Look = require("games.linden.character.look")
local Stature = require("games.linden.character.stature")
local Wardrobe = require("games.linden.character.wardrobe")
local Panel = require("games.linden.ui.panel")
local Studio = require("tests.studio")

assert(os.ensureDirectory("build"))
window.open(1536, 1344, "Kopfbedeckungen", true)
assert(not window.visible())
window.limit(0)
local renderer = Renderer.new(1024, require("engine.client.shader"))
local font = require("engine.client.fonts").new().bold
local dyes = {7, 1, 15, 8, 9, 6, 5, 12, 14, 10, 8, 11, 1, 6, 3, 13}
local caps = {1, 94, 47, 14, 54, 4, 39, 128}
local everyday = {4, 71, 14, 39}
local shops = {2, 14, 42}
local revier = {53, 87, 60, 30, 79}
local kaizeug = {3, 4, 36, 48, 23, 89, 96, 54, 60, 2, 92, 70}
assert(#Headwear.names == #dyes+#caps+#everyday+#shops+#revier+#kaizeug+5)

local function hair(look)
    local _, parts = Wardrobe.fit(look)
    for _, part in ipairs(parts) do
        if part.kind == 2 then return part.mesh end
    end
end

-- A saved long haircut must use the tucked mesh, and a shaved head must stay bare.
local function check(look)
    local saved = Look.decode(Look.encode(look))
    assert(saved.headwear == look.headwear and saved.hatColor == look.hatColor and saved.hat == look.hat)
    assert(saved.eyewear == look.eyewear and saved.frameColor == look.frameColor)
    local shades = saved.headwear == Headwear.shades
    assert(saved.hair == look.hair and (shades or Hair.flex(saved) == 0))
    local worn = hair(saved)
    saved.headwear, saved.hat = 1, 1
    if shades then
        assert(worn == hair(saved))
    elseif saved.hair == 9 then
        assert(not worn)
    else
        assert(worn and Hair.flex(saved) > 0)
        saved.hair = 3
        assert(worn == hair(saved))
    end
    local probe = {}
    function probe:attach(model, _, joint)
        if joint == "spine_03" then
            assert(look.headwear == Headwear.studio and model:bytes() > 0)
            return
        end
        assert(not self.bytes and joint == "head" and model:bytes() > 0)
        self.bytes = model:bytes()
    end
    Accessories.draw(probe, nil, look, 1)
    local near = assert(probe.bytes)
    probe.bytes = nil
    Accessories.draw(probe, nil, look, 12)
    assert(probe.bytes and probe.bytes <= near)
end

local function label(name, x, y, w, h)
    Panel.label(font, name, x, y+h/2-18, 18, 0xfff9ee, w-20, "center")
end

for body = 1, 2 do
    for view, angle in ipairs({-0.55, 1.48, -2.72}) do
        Studio.sheet(renderer, ("headwear-%d-%d"):format(body, view), 4, 4, function(p, i)
            local look = Look.neutral()
            look.body, look.headwear, look.hatColor = body, i+1, dyes[i]
            look.hair, look.glasses = view == 2 and 9 or 8, view == 2 and 2 or 1
            look.profile, look.age = (i+view)%3+1, (i+body)%3+1
            look.shape, look.height = (view-1)*4+1, 13-view*4
            look.color, look.skin = i%7+1, (i+body)%6+1
            if view == 3 then look.hatColor = i end
            check(look)
            p.id, p.yaw, p.state.look = 1, angle, Look.encode(look)
            local distance, target = Studio.portrait(p, look, 4)
            return distance, target + 0.083*Stature.scale(body, look.height), 0
        end, function(i, ...) label(Headwear.names[i+1], ...) end)
    end
end

-- A closer crop shows the crown and bill. The reversed cap needs less room in front of the face.
local function close(p, look, angle)
    check(look)
    p.id, p.yaw, p.state.look = 1, angle, Look.encode(look)
    local distance, target = Studio.portrait(p, look, 2)
    local offset = look.headwear == 25 and 0.4 or 1.65
    if look.headwear >= 26 and look.headwear ~= 27 then offset = 1 end
    p.center = p.center*offset
    return distance*0.91, target + 0.086*Stature.scale(look.body, look.height), 0
end

window.resize(1680, 1000)
for body = 1, 2 do
    for view, angle in ipairs({0, 1.52, -0.65, 3.14}) do
        Studio.sheet(renderer, ("caps-%d-%d"):format(body, view), 4, 2, function(p, i)
            local look = Look.neutral()
            look.body, look.headwear, look.hatColor = body, i+17, caps[i]
            look.hair, look.skin, look.color = view == 2 and 9 or 8, (i+body)%6+1, 5
            look.profile, look.shape = (view+i)%3+1, view == 2 and 9 or 1
            if view == 2 then
                look.eyewear, look.frameColor, look.ears = 32, 3, 7
                look.nose, look.depth, look.bridge, look.noseLength = 9, 7, 7, 1
            elseif view == 3 then
                look.glasses = i%3+2
            end
            return close(p, look, angle)
        end, function(i, ...) label(Headwear.names[i+17], ...) end)
    end
end

for view, angle in ipairs({0.52, -1.51, 2.67}) do
    Studio.sheet(renderer, "alltag-"..view, 4, 2, function(p, i)
        local look = Look.neutral()
        local cut = (i-1)%4+1
        look.body, look.headwear, look.hatColor = i > 4 and 2 or 1, cut+25, everyday[cut]
        look.hair, look.skin, look.color = view == 2 and 9 or 8, (i+1)%6+1, 3
        look.profile, look.shape, look.height = (view+i)%3+1, (view-1)*4+1, i+1
        if view == 2 then look.eyewear, look.frameColor = 32, 3 end
        return close(p, look, angle)
    end, function(i, ...) label(Headwear.names[(i-1)%4+26], ...) end)
end

window.resize(1260, 1000)
for view, angle in ipairs({0.39, 1.32, 2.71}) do
    Studio.sheet(renderer, "betriebsmode-kopf-"..view, 3, 2, function(p, i)
        local look, cut = Look.neutral(), (i-1)%3+1
        look.body, look.headwear, look.hatColor = i > 3 and 2 or 1, cut+29, shops[cut]
        look.hair, look.skin, look.color = view == 3 and 9 or 8, (i+1)%6+1, 3
        look.profile, look.shape, look.height = (view+i)%3+1, (view-1)*4+1, i+1
        if view == 2 then look.eyewear, look.frameColor = 32, 3 end
        return close(p, look, angle)
    end, function(i, ...) label(Headwear.names[(i-1)%3+30], ...) end)
end
for view, angle in ipairs({0, 1.52}) do
    Studio.sheet(renderer, "hats-"..view, 3, 2, function(p, i)
        local look = Look.neutral()
        look.body, look.hat, look.hair = i > 3 and 2 or 1, (i-1)%3+2, 8
        if view == 2 then look.eyewear, look.frameColor = 32, 3 end
        return close(p, look, angle)
    end, function(i, ...) label(Clothing.labels.hat[(i-1)%3+2], ...) end)
end
assert(not window.visible())
for body = 1, 2 do
    for i = 1, #Headwear.names - 32 do
        local dye = revier[i] or kaizeug[i-#revier] or 3
        local look = Look.neutral()
        look.body, look.headwear, look.hair, look.hatColor = body, i+32, 8, dye
        check(look)
        look.hair, look.eyewear = 9, 32
        check(look)
    end
end
print(("PASS headwear | %d cuts, original hats, both rigs, tucked hair, shaved heads, glasses and two detail levels"):format(#Headwear.names-1))
