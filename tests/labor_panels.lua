-- Real keyboard paths, including the Escape that otherwise opens the pause menu.
return function(ui, run)
    local written = {}
    local write = storage.write
    storage.write = function(name, value) written[#written+1] = {name, value} return true end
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
    ui.editor:select(5, 8)
    press(string.byte("F"))
    local tops = assert(ui.editor.picker)
    local function group(name)
        for i, list in ipairs(tops.groups) do
            if list.name == name then return tops:filter(i) end
        end
        error("Missing group " .. name)
    end
    local area = ui.editor:layout().arrangements[2]
    local clicked, position = input.clicked, input.position
    input.clicked = function(which) return which == 0 end
    input.position = function() return area.cx, area.cy end
    press(-1)
    input.clicked, input.position = clicked, position
    assert(tops.arrangement == "occasions")
    group("Abend")
    run(1, "lab-occasions")
    tops:arrange("cuts")
    group("Korsagen")
    assert(#tops.ids == 35)
    press(key.right)
    assert(tops.draft.top == tops.ids[1] and tops.draft.outfit == 8)
    press(key.right)
    assert(tops.draft.top == tops.ids[2])
    press(string.byte("Z"))
    assert(tops.draft.top == tops.ids[1])
    run(1, "lab-corsets")
    press(key.enter)
    assert(not ui.editor.picker and ui.editor.draft.top == tops.ids[1])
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
    assert(#written == 0)
    ui.hidden = false
    press(key.enter)
    local changed = ui.me.state.look
    assert(not owner.menu and changed ~= original)
    assert(#written == 1 and written[1][1] == "linden-lab-figure-v1" and written[1][2] == changed)
    press(string.byte("K"))
    press(key.escape)
    assert(#written == 1, "Only a confirmed look may be kept")
    ui.hidden = true
    run(2, "lab-dressed")
    assert(not ui.pause.page and not ui.quit)
    press(key.escape)
    assert(ui.pause.page == "menu" and not ui.quit)
    for _ = 1, 100 do press(-1) end
    run(1, "lab-pause")
    press(key.down)
    press(key.enter)
    assert(owner.menu == ui.settings and ui.pause.page)
    press(key.escape)
    assert(not owner.menu and ui.pause.page == "menu" and not ui.quit)
    press(key.escape)
    assert(not ui.pause.page and not ui.quit)
    press(key.escape)
    for _ = 1, 3 do press(key.up) end
    press(key.enter)
    press(key.down)
    press(key.enter)
    assert(ui.quit)
    ui.quit = nil
    ui.pause:close()
    for _ = 1, 100 do press(-1) end
    assert(ui.packs.reloadMap() and ui.me.state.look == changed)
    press(string.byte("K"))
    assert(require("games.linden.character.look").encode(ui.editor.draft) == changed)
    press(key.escape)
    storage.write = write
    print("PASS local settings, editor, wardrobe and map reload")
end
