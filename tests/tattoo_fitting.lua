local Look = require("games.linden.character.look")
local Fitting = require("games.linden.tattoos.fitting")

-- The real avatar consumes the encoded preview. Every toggle must preserve the saved look.
local function toggle(fitting, slot)
    local before = Look.encode(fitting.saved)
    assert(fitting:toggle(slot))
    local view = Look.decode(Look.encode(fitting:selection()))
    assert(Look.encode(fitting.saved) == before and view.body == fitting.saved.body)
    return view
end

for body = 1, 2 do
    local saved = Look.neutral()
    saved.body, saved.hat, saved.neck, saved.jacket, saved.gloves = body, 2, 2, 3, 2
    saved.bra, saved.braColor, saved.braPrint = 4, 8, 11
    saved.briefs, saved.briefsColor, saved.briefsPrint = 7, 6, 3
    saved.wristL, saved.wristR, saved.stockings = 2, 3, 4
    local fitting = Fitting.new(saved)
    assert(#fitting.slots == 20 and not fitting:toggle(9))
    assert(toggle(fitting,3).jacket == 1)
    local top = toggle(fitting,4)
    assert(top.outfit == 8 and top.bra == 4 and top.braPrint == 11 and top.trousers == 1)
    local wrist = toggle(fitting,8)
    assert(wrist.wristL == 1 and wrist.wristR == 1 and wrist.gloves == 2)
    assert(toggle(fitting,12).briefs == 7)
    local cover = toggle(fitting,6)
    assert(cover.bra == 14 and cover.braPrint == 1 and cover.briefs == 7 and cover.briefsColor == 6)
    local base = toggle(fitting,13)
    assert(base.bra == 14 and base.lower == 5 and base.briefs == 1 and base.stockings == 4)
    local restored = toggle(fitting,6)
    assert(restored.bra == 4 and restored.braColor == 8 and restored.lower == 5)
    for _,slot in ipairs({4,8,3,13,12}) do toggle(fitting,slot) end
    assert(fitting:selection() == saved)

    local layered = Look.neutral()
    layered.body, layered.belt, layered.skirt, layered.armwear = body, 21, 21, 16
    layered.mask, layered.headwear, layered.eyewear = 16, 29, 33
    fitting = Fitting.new(layered)
    local face = toggle(fitting,20)
    assert(face.mask == 1 and face.headwear == 29 and face.eyewear == 33 and toggle(fitting,20).mask == 16)
    assert(toggle(fitting,17).belt == 1 and toggle(fitting,18).armwear == 1)
    assert(toggle(fitting,19).skirt == 1 and layered.skirt == 21)
    for suit = 17, 19 do
        local dressed = Look.neutral()
        dressed.body, dressed.costume, dressed.hat = body, suit, 2
        fitting = Fitting.new(dressed)
        assert(fitting.slots[1].name == "Kopf" and fitting.slots[1].title == require("games.linden.character.costumes").names[suit])
        assert(toggle(fitting,1).mascotHead == 2 and fitting:selection().costume == suit and fitting:selection().hat == 1)
        assert(toggle(fitting,10).mascotHead == 2)
        assert(toggle(fitting,1).mascotHead == suit-14 and fitting:selection().costume == 1)
        assert(toggle(fitting,10).costume == suit and fitting:selection() == dressed)
    end

    -- One piece occupies both slots. Released two-piece sets expand on the new wardrobe.
    local pieces = saved.swimTop and require("games.linden.character.separates")
    for cut = 2, Look.limits.swim do
        saved.swim = cut
        fitting = Fitting.new(saved)
        local upper = toggle(fitting,6)
        assert(upper.swim == 1 and upper.bra == 14)
        if pieces and pieces.isPair(cut) then
            assert(upper.swimBottom > 1 and upper.swimTop == 1)
            toggle(fitting,6)
        else
            assert(upper.lower == 5 and upper.briefs == 1)
            toggle(fitting,13)
        end
        assert(fitting:selection() == saved)
    end
    if pieces then
        saved.swim, saved.swimTopPrint, saved.swimBottomColor = 1, 7, 12
        for a = 2, Look.limits.swimTop do
            for b = 2, Look.limits.swimBottom do
                saved.swimTop, saved.swimBottom = a, b
                fitting = Fitting.new(saved)
                local lower = toggle(fitting,13)
                assert(lower.swimTop == a and lower.swimTopPrint == 7 and lower.swimBottom == 1 and lower.lower == 5)
                assert(toggle(fitting,6).bra == 14)
                local upper = toggle(fitting,13)
                assert(upper.swimBottom == b and upper.swimBottomColor == 12 and upper.swimTop == 1)
                toggle(fitting,6)
                assert(fitting:selection() == saved)
            end
        end
    end
end
