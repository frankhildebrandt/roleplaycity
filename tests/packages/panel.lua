local Client = require("engine.packages.client")
local example = require("tests.packages.example")
local services = require("games.linden.packages.services")

-- Only an explicit second action may publish a preview that was seen in the world.
return function(ui)
    local p, published = Client.new(services)
    ui.view.packages = p
    assert(p:receive("0"))
    local put = "put\n" .. example()
    local dispatch = ui.hud.dispatch
    ui.hud.dispatch = function(msg)
        if msg:match("^deploy ") then
            assert(not published)
            published = msg
        else
            dispatch(msg)
        end
    end
    ui:key(key.f5)
    ui:tab(5)
    assert(ui.menu.tab == 5 and not p.bridge)
    ui:row(1)
    assert(p.bridge)
    local item = assert(p:stage(put))
    ui:click(ui.layout.next)
    assert(not p.confirm and not published)
    item.displayed = true
    ui:key(key.enter)
    ui:key(key.enter)
    assert(p.confirm and not published)
    ui:tab(1)
    ui:tab(5)
    assert(not p.confirm)
    ui:key(key.enter)
    ui:key(key.escape)
    assert(not p.confirm and not ui.menu)
    ui:key(key.f5)
    ui:tab(5)
    ui:click(ui.layout.next)
    ui:click(ui.layout.next)
    assert(p.confirm and not published)
    ui:row(6)
    assert(published == "deploy 0 " .. put and p.pending)
    ui:row(5)
    assert(p.pending)
    p:reply("Abgewiesen")
    ui:key(string.byte("R"))
    assert(not p.preview)
    ui:key(string.byte("M"))
    assert(not p.bridge)
    ui:close()
end
