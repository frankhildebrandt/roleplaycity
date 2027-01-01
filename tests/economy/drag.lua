-- Exercise the running editor and its real client input path. No simulated click bypasses a control.
return function(ui, session, player, step)
    local function layout() return ui:layout() end
    local function click(r, button) step({x = r.cx, y = r.cy, button = button}) end
    local function press(code) step({key = code}) end
    local function begin(source, dst)
        step({x = source.cx, y = source.cy, hold = true})
        step({x = dst.cx, y = dst.cy, hold = true, move = true})
        assert(ui.drag and ui.drag.moved)
    end
    local function release(dst) step({x = dst.cx, y = dst.cy, move = true}) end
    local function drag(source, dst)
        begin(source, dst)
        release(dst)
        assert(not ui.drag)
    end
    local function checkMenuFocus()
        session.sent = nil
        local revision = player.economy.revision
        for i = 1, 8 do press(48+i) end
        assert(not session.sent and player.economy.revision == revision)
    end

    local l = layout()
    local src, dst = l.stock[2], l.basket
    checkMenuFocus()
    drag(src, l.close)
    begin(src, dst)
    press(key.escape)
    release(dst)
    begin(src, dst)
    click(dst, 1)
    release(dst)
    begin(src, dst)
    step({blur = true})
    release(dst)
    begin(src, dst)
    local size = window.size
    window.size = function() return 560, 420 end
    release(dst)
    window.size = size
    assert(not next(ui.cart) and not ui.drag and not session.sent)

    drag(src, dst)
    click(src)
    assert(ui.cart.apple == 2 and layout().total == 170)
    click(layout().lines[1])
    assert(ui.cart.apple == 1)
    click(src)
    click(layout().lines[1], 1)
    assert(not next(ui.cart))
    click(l.stock[1])
    click(layout().review)
    assert(ui.page.kind == "checkout" and layout().cash)
    press(key.enter)
    assert(ui.page.kind == "locality" and ui.cart.water == 1)
    click(layout().review)
    press(key.escape)
    assert(ui.cart.water == 1)
    press(key.escape)
    assert(not next(ui.cart) and ui.page.kind == "locality")
    for _ = 1, 10 do
        for i = 1, 3 do click(l.stock[i]) end
    end
    assert(ui.cart.apple == 8 and ui.cart.water == 8 and ui.cart.bread == 8)
    click(layout().review)
    assert(ui.page.full and not layout().cash and not layout().bank)
    checkMenuFocus()
    click(layout().cancel)
    click(layout().clear)
    assert(not session.sent and not next(ui.cart))

    click(l.tabs[1])
    l = layout()
    assert(l.slots[1] == l.slots[9] and l.slots[2] == l.slots[3])
    assert(l.slots[1].h > l.slots[4].h*2 and l.slots[2].w > l.slots[4].w*2)
    assert(l.jacket.y + l.jacket.h <= l.side.y)
    drag(l.slots[2], l.slots[8])
    drag(l.slots[1], l.slots[32])
    drag(l.slots[1], l.places.hip)
    assert(not session.sent)
    local bread = l.slots[2]
    drag({cx = bread.x+bread.w*.25, cy = bread.cy}, {cx = bread.x+bread.w*.75, cy = bread.cy})
    assert(session.sent:match(" drop pocket 2 pocket 3$"))
    drag(layout().slots[3], layout().slots[2])
    assert(session.sent:match(" drop pocket 3 pocket 2$"))

    l = layout()
    drag(l.slots[1], l.quick[1])
    drag(l.slots[2], l.quick[8])
    drag(layout().quick[1], layout().quick[8])
    assert(player.economy.quick[1] == "bread" and player.economy.quick[8] == "water")
    checkMenuFocus()
    click(layout().slots[1], 1)
    checkMenuFocus()
    assert(ui.menu)
    press(key.escape)
    click(layout().quick[8], 1)
    local menu = require("games.linden.economy.ui.menu")
    click(menu.layout(ui.menu, layout()).rows[2])
    assert(not player.economy.quick[8] and player.economy.quick[1] == "bread")
    click(l.tabs[4])
    checkMenuFocus()
end
