-- Real keyboard paths, including the Escape that otherwise closes the laboratory.
return function(ui, run)
    local pressed, focused = input.pressed, window.focused
    local function press(code)
        window.focused = function() return true end
        input.pressed = function(k) return k == code end
        local move, use = ui:control(1/60)
        input.pressed, window.focused = pressed, focused
        assert(move.x == 0 and move.z == 0 and not use)
    end
    local owner = ui.admin or ui
    local before = ui.scene.graphics.range
    press(key.f3)
    assert(owner.menu == ui.settings and #ui.settings.tabs == 4)
    press(key.down)
    press(key.right)
    assert(ui.scene.graphics.range ~= before and not ui.packs.reloadMap())
    run(1, "lab-settings")
    press(key.escape)
    assert(not owner.menu and ui.scene.graphics.range == before)
    press(string.byte("O"))
    press(key.enter)
    assert(not owner.menu and not ui.settings.persist and not ui.voice)

    local original = ui.me.state.look
    press(string.byte("K"))
    assert(owner.menu == ui.editor and ui.editor.page == 5 and not ui.editor.persist)
    run(1, "lab-clothing")
    press(string.byte("F"))
    assert(ui.editor.picker and not ui.packs.reloadMap())
    run(1, "lab-picker")
    press(key.escape)
    assert(ui.editor.active and not ui.editor.picker)
    local button = ui.editor:layout().klint
    local clicked, position = input.clicked, input.position
    input.clicked = function(which) return which == 0 end
    input.position = function() return button.cx, button.cy end
    press(-1)
    input.clicked, input.position = clicked, position
    assert(ui.editor.picker and ui.editor.picker.piece == 0)
    press(key.escape)
    press(string.byte("B"))
    local rack = assert(ui.editor.picker)
    assert(#rack.ids == 100)
    rack.related[9].select()
    assert(#rack.ids == 25)
    press(key.right)
    assert(rack.draft.top == 98 and rack.draft.outfit == 8)
    run(1, "lab-klint")
    press(string.byte("E"))
    assert(#rack.ids == 5 and rack.group == 2)
    press(key.right)
    assert(rack.draft.top == 99 and rack.group == 2)
    press(string.byte("Z"))
    assert(rack.draft.top == 98)
    press(key.enter)
    assert(not ui.editor.picker and ui.editor.draft.top == 98)
    press(string.byte("F"))
    local tops = assert(ui.editor.picker)
    assert(tops.groups[tops.group].name == "Korsagen" and #tops.ids == 29)
    assert(tops.index == 5 and tops.ids[tops.index] == 98)
    tops:choose(29)
    assert(tops.draft.top == 122)
    run(1, "lab-corsets")
    press(key.escape)
    assert(ui.editor.draft.top == 98)
    press(string.byte("Z"))
    assert(require("games.linden.character.look").encode(ui.editor.draft) == original)
    press(key.tab)
    assert(ui.editor.page == 1)
    run(1, "lab-character")
    press(key.escape)
    assert(not owner.menu and ui.me.state.look == original)
    press(string.byte("K"))
    local draft = ui.editor.draft
    ui.editor:set("hat", draft.hat == 1 and 2 or 1)
    press(key.enter)
    local changed = ui.me.state.look
    assert(not owner.menu and changed ~= original)
    run(2, "lab-dressed")
    assert(ui.packs.reloadMap() and ui.me.state.look == changed)
    press(string.byte("K"))
    assert(require("games.linden.character.look").encode(ui.editor.draft) == changed)
    press(key.escape)
    print("PASS local settings, editor, wardrobe and map reload")
end
