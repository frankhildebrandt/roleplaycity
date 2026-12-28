local Dressing = require("games.linden.editor.dressing")
local Figure = require("games.linden.character.figure")
local Look = require("games.linden.character.look")
local Stature = require("games.linden.character.stature")
local Studio = require("tests.studio")
local Templates = require("games.linden.editor.templates")
local Wardrobe = require("games.linden.character.wardrobe")

assert(os.ensureDirectory("build"))
window.open(1560, 960, "Silhouetten", true)
assert(not window.visible())
window.limit(0)
local renderer = Renderer.new(1024, require("engine.client.shader"))

-- Exercise every dimension with the same checked tracksuit, including the narrow stance.
local function fitting(body, column)
    local look = Look.neutral()
    look.body, look.skin, look.hair = body, 2, body == 2 and 9 or 7
    look.outfit, look.trousers, look.bra, look.braColor = 8, 8, 3, 1
    Dressing.set(look, "bottom", 10)
    look.bottomColor, look.bottomPrint = 1, 8
    for _, key in ipairs(Figure.fields) do look[key] = ({5, 5, 7, 9, 7, 9})[column] end
    look.thighGap, look.calfSize = 5, 5
    if column == 1 then look.build, look.fitness = 1, 7 end
    if column == 4 then look.belly, look.hipWidth, look.glutes, look.armSize, look.thighSize = 5, 5, 5, 5, 5 end
    if column == 5 then look.hipWidth, look.glutes, look.belly = 9, 9, 9 end
    if column == 6 then look.build, look.fitness = 9, 1 end
    return look
end

-- A change anywhere must invalidate the affected outfit. Going back must reuse the same mesh.
local function verify(body)
    local look = fitting(body, 2)
    local _, base = Wardrobe.fit(look)
    for _, key in ipairs(Figure.fields) do
        look[key] = 9
        local _, change = Wardrobe.fit(look)
        look[key] = 5
        local _, again = Wardrobe.fit(look)
        assert(#change == #base and #base == #again)
        local cloth = false
        for i, part in ipairs(base) do
            if part.kind == 15 then
                cloth = true
                assert(change[i].mesh ~= part.mesh and again[i].mesh == part.mesh, key)
            end
        end
        assert(cloth, "missing checked trousers")
    end
end

verify(1)
verify(2)
for _, view in ipairs({"vorn", "profil", "hinten", "schritt", "sitz", "jacke"}) do
    Studio.sheet(renderer, "silhouette-" .. view, 6, 2, function(p, i)
        local body, column = i <= 6 and 2 or 1, (i - 1) % 6 + 1
        local look = fitting(body, column)
        if view == "jacke" then
            Dressing.set(look, "top", 6)
            Dressing.set(look, "jacket", 3)
        end
        p.state.look, p.state.walk, p.id = Look.encode(look), column == 1 and 4 or 1, 1
        p.yaw = view == "hinten" and math.pi or view == "profil" and math.pi / 2 or 0.1
        if view == "sitz" then p.yaw, p.state.sitting = 1.10, true end
        if view == "schritt" then p.speed, p.lead = 1.55, 110 end
        local scale = (body == 1 and 1 or 0.935) * Stature.scale(body, look.height)
        return 8.52 * scale, 0.916 * scale, 0
    end)
end

-- Compare the same legs at rest and at the same instant of a step. Only the gap changes within a trio.
for body = 1, 2 do
    Studio.sheet(renderer, "silhouette-abstand-" .. body, 6, 2, function(p, i)
        local column = (i - 1) % 6
        local look = fitting(body, column < 3 and 2 or 6)
        look.bottom, look.briefs, look.briefsColor, look.briefsPrint = 1, 5, 1, 2
        look.stockings, look.stockingsColor, look.stockingsCuff = 7, 1, 3
        look.thighGap = 1 + 4 * (column % 3)
        look.calfSize = column < 3 and 5 or 9
        p.state.look, p.state.walk, p.id, p.yaw = Look.encode(look), 1, 1, math.pi
        if i > 6 then p.speed, p.lead = 1.55, 110 end
        local scale = (body == 1 and 1 or 0.935) * Stature.scale(body, look.height)
        return 5.94 * scale, 0.689 * scale, 3
    end)
end

Studio.sheet(renderer, "silhouette-waden", 6, 2, function(p, i)
    local column, body = (i - 1) % 6, i <= 6 and 2 or 1
    local look = fitting(body, 6)
    look.bottom, look.shorts, look.shoeCut = 1, 2, column < 3 and 1 or 17
    look.calfSize = 1 + 4 * (column % 3)
    p.state.look, p.state.walk, p.id, p.yaw = Look.encode(look), 1, 1, 2.98
    local scale = (body == 1 and 1 or 0.935) * Stature.scale(body, look.height)
    return 5.63 * scale, 0.518 * scale, 3
end)

Studio.sheet(renderer, "silhouette-vorlagen", 4, 2, function(p, i)
    p.state.look = Templates.codes[14 + (i - 1) % 4]
    p.yaw = i <= 4 and 0.26 or -1.13
    return 8.85, 0.93, 0
end)
print("PASS figure | 2 rigs, 8 body sliders, cache, standing, walking, sitting, jackets and presets")
