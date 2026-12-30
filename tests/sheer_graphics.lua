local Look = require("games.linden.character.look")
local Materials = require("games.linden.character.materials")
local Studio = require("tests.studio")
local Wardrobe = require("games.linden.character.wardrobe")

-- check3d sheer VIEW BODY [TOP] [BOTTOM] [COAT] renders one contact sheet of the cloths or of the slider.
local view, body = arg[3] or "stoffe", tonumber(arg[4] or 2)
local top, bottom = tonumber(arg[5] or 20), tonumber(arg[6] or 31)
window.open(view == "regler" and 1500 or view == "drehen" and 1500 or 2400, 1500, "Stoffe", true)
window.limit(0)
local renderer = Renderer.new(1024, require("engine.client.shader"))

local function figure(p, change)
    local look = Look.neutral()
    look.body, look.outfit, look.trousers, look.top, look.bottom = body, 8, 8, top, bottom
    look.bra, look.braColor, look.briefs, look.briefsColor = 5, 23, 5, 23
    look.topColor, look.bottomColor, look.shoes = 17, 17, 2
    change(look)
    p.id, p.yaw = 1, p.yaw == 0.16 and 0.35 or p.yaw
    p.state.look = Look.encode(look)
end

if view == "ink" then return require("tests.sheer_ink")(renderer, body, figure) end

local views = {
    stoffe = {6, 4, function(p, i)
        figure(p, function(look)
            look.topCloth, look.bottomCloth, look.topSheer, look.bottomSheer = i, i, 1, 1
            look.topColor, look.bottomColor = i > 20 and 23 or 9, i > 20 and 23 or 21
        end)
        return 4.2, 1.02
    end},
    -- Without underwear, nets and lace bring their own lining.
    futter = {6, 2, function(p, i)
        p.yaw = i > 6 and 2.8 or p.yaw
        figure(p, function(look)
            look.topCloth, look.bottomCloth, look.bra, look.briefs = 12 + (i - 1) % 6 + 1, 12 + (i - 1) % 6 + 1, 1, 1
            look.topColor, look.bottomColor = 9, 23
        end)
        return 4.2, body == 1 and 1.12 or 1.02
    end},
    -- Lace and net underwear from the front and the back.
    waesche = {6, 4, function(p, i)
        p.yaw = i % 2 == 0 and 2.8 or p.yaw
        figure(p, function(look)
            look.top, look.bottom, look.trousers = 1, 1, 8
            look.bra, look.briefs = top, bottom
            look.braCloth = ({5, 9, 13, 14, 15, 16, 17, 18, 19, 20, 21, 24})[math.floor((i + 1) / 2)]
            look.briefsCloth, look.braColor, look.briefsColor = look.braCloth, 9, 9
        end)
        return 3.4, body == 1 and 1.18 or 1.10
    end},
    boxer = {6, 2, function(p, i)
        p.yaw = i > 6 and 2.8 or p.yaw
        figure(p, function(look)
            look.top, look.bottom, look.trousers, look.briefs, look.lower = 1, 1, 8, 1, 2 + i % 2
            look.lowerCloth = ({5, 9, 13, 16, 17, 21})[(i - 1) % 6 + 1]
        end)
        return 3.4, body == 1 and 0.95 or 0.86
    end},
    -- Skirts and dresses in open cloths. The last two numbers choose the cuts.
    rock = {6, 2, function(p, i)
        p.yaw = i > 9 and 1.57 or p.yaw
        figure(p, function(look)
            local slot = i > 6 and "dress" or "skirt"
            look.bottom, look[slot] = 1, i > 6 and bottom or top
            look[slot .. "Cloth"], look[slot .. "Color"] = ({12, 13, 16, 17, 18, 20})[(i - 1) % 6 + 1], 9
        end)
        return 4.6, body == 1 and 0.85 or 0.8
    end},
    -- All shapes of the bare-torso Studiocover (bra 14), front and back.
    studio = {7, 2, function(p, i)
        p.yaw = i > 7 and 2.8 or p.yaw
        figure(p, function(look)
            look.top, look.bottom, look.trousers = 1, 1, 8
            look.bra, look.braColor, look.braCloth = 14, 9, 1
            look.braChestCover = (i - 1) % 7 + 1
            look.briefs, look.briefsColor = 5, 9
        end)
        return 3.2, 1.12
    end},
    -- All shapes of the lining, from the front and the back.
    formen = {7, 2, function(p, i)
        p.yaw = i > 7 and 2.8 or p.yaw
        figure(p, function(look)
            look.top, look.bottom, look.dress, look.dressCloth, look.dressColor = 1, 1, 5, 16, 9
            look.braCloth, look.briefsCloth, look.braColor, look.briefsColor = 16, 16, 9, 21
            look.braChestCover, look.briefsHipCover = (i - 1) % 7 + 1, (i - 1) % 7 + 1
        end)
        return 3.6, body == 1 and 1.08 or 0.98
    end},
    seite = {6, 2, function(p, i)
        p.yaw = i > 6 and 1.57 or 0.9
        figure(p, function(look)
            look.topCloth = ({12, 13, 16, 17, 18, 24})[(i - 1) % 6 + 1]
            look.bottomCloth, look.topColor, look.bottomColor = look.topCloth, 9, 21
        end)
        return 4.2, body == 1 and 1.12 or 1.02
    end},
    regler = {3, 2, function(p, i)
        figure(p, function(look) look.topSheer, look.bottomSheer = i + 1, i + 1 end)
        return 3.1, body == 1 and 1.18 or 1.08
    end},
    drehen = {3, 2, function(p, i)
        p.yaw = ({0.5, 1.1, 1.57, 2.1, 2.6, 3.14})[i]
        figure(p, function(look) look.topSheer, look.bottomSheer = 5, 5 end)
        return 3.1, body == 1 and 1.18 or 1.08
    end},
    jacken = {6, 4, function(p, i)
        figure(p, function(look)
            look.coat, look.coatCloth, look.coatColor = tonumber(arg[7] or 54), i, i > 20 and 23 or 9
        end)
        return 4.2, body == 1 and 1.12 or 1.02
    end},
    nah = {6, 4, function(p, i)
        figure(p, function(look)
            look.topCloth, look.topSheer, look.topColor = i, 1, i > 20 and 23 or 9
        end)
        return 1.7, body == 1 and 1.3 or 1.2
    end},
}
local columns, rows, setup = unpack(views[view])
Studio.sheet(renderer, ("stoffe-%s-%d-%d-%d"):format(view, body, view == "jacken" and tonumber(arg[7] or 54) or top, bottom), columns, rows, setup)

-- Building the map must not be felt while changing clothes.
local look = Look.neutral()
look.top, look.outfit, look.topSheer = 20, 8, 4
Wardrobe.fit(look)
local start = clock.now()
for bra = 2, 6 do
    look.bra = bra
    Wardrobe.fit(look)
end
local thin = clock.now() - start
look.topSheer, start = 2, clock.now()
for bra = 7, 11 do
    look.bra = bra
    Wardrobe.fit(look)
end
print(("PASS cloth | %d cloths, %.1f ms per new thin outfit, %.1f ms per opaque one"):format(#Materials.names, thin * 200, (clock.now() - start) * 200))

-- Show both new rows in the real wardrobe, in a large and in a small window.
local Editor = require("games.linden.editor")
local Ownership = require("games.linden.character.ownership")
local Slots = require("games.linden.editor.slots")
look = Look.neutral()
look.body, look.outfit, look.trousers, look.top, look.topColor = body, 8, 8, top, 17
look.bra, look.braColor, look.bottom, look.bottomCloth, look.bottomColor = 5, 23, bottom, 21, 23
local code = Look.encode(look)
for _, size in ipairs({{1640, 1050}, {960, 600}}) do
    look = Look.decode(code)
    Studio.resize(unpack(size))
    local editor = Editor.new({name = "Mika", hidden = true}, require("engine.client.fonts").new())
    editor.profile, editor.remember = {name = "Mika Albers", age = 31, code = code, owned = Ownership.initial(code)}, {}
    editor:open({x = 0, z = 0, state = {look = code}}, true)
    -- The dress has no lining picker. Its underwear owns the selectable cover.
    for _, section in ipairs({8, 10, 11, 13}) do
        if section >= 11 then
            look.dress, look.dressCloth, look.dressColor, look.bra, look.lower = 5, 16, 9, 17, 5
            look.briefs, look.briefsCloth = 5, 16
            look.top, look.bottom = 1, 1
            local worn = Look.encode(look)
            editor.profile.owned, editor.draft = Ownership.initial(worn), Look.decode(worn)
        end
        editor:focus(section)
        editor:render(renderer, 0)
        assert(window.screenshot(("build/stoffe-menue-%d-%d.png"):format(section, size[1])))
        window.finish()
        if section == 13 then
            editor:browse(Slots.position(editor.draft, "briefsHipCover"))
            for _ = 1, 12 do
                editor:render(renderer, 0.1)
                window.finish()
            end
            editor:render(renderer, 0)
            assert(window.screenshot(("build/stoffe-futter-%d.png"):format(size[1])))
            window.finish()
            editor.picker = nil
        end
    end
end
