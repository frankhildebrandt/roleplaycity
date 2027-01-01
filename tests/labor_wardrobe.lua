-- Shops, tailor and closet in the laboratory use the same till and closet as a registered character.
return function(ui, run)
    local Closet = require("games.linden.closet")
    local Look = require("games.linden.character.look")
    local me, editor = ui.me, ui.editor
    local x, z = me.x, me.z

    local function press(code, shift)
        local pressed, down, focused = input.pressed, input.down, window.focused
        window.focused = function() return true end
        input.pressed = function(k) return k == code end
        input.down = function(k) return shift and k == key.shift or false end
        ui:control(1/60)
        input.pressed, input.down, window.focused = pressed, down, focused
    end
    -- The till asks for the balance, orders each piece and finally puts the outfit on.
    local function settle()
        for _ = 1, 600 do
            if not editor.active then return end
            run(1)
            ui:control(1/60)
        end
        error(editor.error or editor.form and editor.form.note or "The till never answered")
    end
    local function pay()
        local kept
        local write = storage.write
        storage.write = function(_, look) kept = look return true end
        ui.hidden = false
        press(key.enter)
        assert(editor.form, "No till for the new pieces")
        for _ = 1, 5 do ui:control(1/60) end
        run(1, "lab-till")
        press(key.enter)
        settle()
        storage.write, ui.hidden = write, true
        assert(kept == me.state.look, "The paid outfit must outlive the lab")
        assert(not ui.admin.menu and not ui.wardrobe and not editor.profile)
    end

    me.x, me.z = -136, 11864
    press(string.byte("K"))
    assert(editor.mode == "shop" and editor.site.id == "klintstoop" and ui.admin.menu == editor)
    press(string.byte("G"))
    assert(editor.rack.open and #editor.rack.items > 0)
    press(key.right)
    run(1, "lab-sets")
    local outfit, bank, owned = Look.encode(editor.draft), me.economy.bank, #me.closet
    pay()
    assert(me.state.look == outfit and me.economy.bank < bank and #me.closet > owned)

    me.x, me.z = -52.8, 38
    press(string.byte("K"))
    assert(editor.mode == "tailor", "No sewing room at Zweitfaden")
    editor:set("topColor", editor.draft.topColor == 3 and 4 or 3)
    run(1, "lab-tailor")
    bank = me.economy.bank
    pay()
    assert(me.economy.bank < bank)

    me.x, me.z = x, z
    press(string.byte("P"))
    assert(editor.mode == "sheet" and #editor.closet == #me.closet)
    run(1, "lab-closet")
    press(key.escape)
    assert(not editor.active and not editor.profile)

    press(string.byte("K"))
    assert(not editor.mode and editor.page == 5, "The free editor must stay available outside the shops")
    editor:set("hat", editor.draft.hat == 1 and 2 or 1)
    press(key.enter)
    press(string.byte("P"))
    press(key.escape)
    for _, piece in ipairs(Closet.from(me.state.look)) do assert(Closet.owns(me.closet, piece.content)) end
    -- Leave the next purchase a fresh request budget.
    run(300)
    print("PASS local shop, sets, tailor and closet")
end
