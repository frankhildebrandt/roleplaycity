local Accessories = require("games.linden.character.accessories")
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
assert(#Headwear.names == #dyes+1)

local function hair(look)
    local _, parts = Wardrobe.fit(look)
    for _, part in ipairs(parts) do
        if part.kind == 2 then return part.mesh end
    end
end

-- A saved long haircut must use the tucked mesh, and a shaved head must stay bare.
local function check(look)
    local saved = Look.decode(Look.encode(look))
    assert(saved.headwear == look.headwear and saved.hatColor == look.hatColor)
    assert(saved.hair == look.hair and Hair.flex(saved) == 0)
    local worn = hair(saved)
    saved.headwear = 1
    if saved.hair == 9 then
        assert(not worn)
    else
        assert(worn and Hair.flex(saved) > 0)
        saved.hair = 3
        assert(worn == hair(saved))
    end
    local probe = {}
    function probe:attach(model, _, joint)
        assert(not self.bytes and joint == "head" and model:bytes() > 0)
        self.bytes = model:bytes()
    end
    Accessories.draw(probe, nil, look, 1)
    local near = assert(probe.bytes)
    probe.bytes = nil
    Accessories.draw(probe, nil, look, 12)
    assert(probe.bytes and probe.bytes <= near)
end

local function label(i, x, y, w, h)
    Panel.label(font, Headwear.names[i+1], x, y+h/2-18, 18, 0xfff9ee, w-20, "center")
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
        end, label)
    end
end
assert(not window.visible())
print("PASS headwear | both rigs, tucked hair, shaved heads, glasses and two detail levels")
