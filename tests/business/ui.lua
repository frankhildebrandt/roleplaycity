local App = require("games.linden.business.app")
local Tablet = require("tests.business.tablet")
local oldOverlay, oldClock = overlay, clock
local now = 100
local function noop() end
overlay = {rect = noop, circle = noop}
clock = {now = function() return now end}

for _, size in ipairs({{795, 520}, {1009, 660}, {1028, 672}}) do
    local ui = {w = size[1], h = size[2]}
    function ui:area(id, x, y, w, h)
        assert(x > 0 and x+w <= self.w and y >= 90 and y+h <= self.h-28, id)
        for _, box in ipairs(self.areas) do
            assert(x+w <= box.x or box.x+box.w <= x or y+h <= box.y or box.y+box.h <= y, id .. " / " .. box.id)
        end
        self.areas[#self.areas+1] = {id = id, x = x, y = y, w = w, h = h}
    end
    function ui:button(id, _, x, y, w, h) self:area(id, x, y, w, h) end
    function ui:text(value, x, y, _, _, width)
        assert(type(value) == "string" and x > 0 and x < self.w and y > 90 and y < self.h-28 and width > 0)
    end
    local boss = Tablet.exercise(function(t)
        ui.areas = {}
        App.draw(ui, t.view, t.hud, 0)
        return ui
    end)

    -- Neither a second click nor a lost response may cause an automatic payment retry.
    boss:press("tab bank")
    boss:press("withdraw")
    boss:type("1,20", true)
    boss.hud.hold = true
    boss:press("commit")
    local sent = boss.hud.sent
    boss:press("commit")
    assert(boss.hud.sent == sent)
    now = now + 5
    boss:draw()
    assert(boss.hud.sent == sent and not boss.view.me.mail.state)
    boss.hud.hold = false
    boss:press("refresh")
    assert(boss.view.me.mail.state.firm.bank == 1150)
    boss:press("tab bank")
    boss:press("withdraw")
    boss:type("1,234", true)
    assert(boss.view.me.mail.desk.page.id == "form" and boss.view.me.mail.state.firm.bank == 1150)
    boss:press("back")
    boss:press("withdraw")
    boss:type("11,50", true)
    boss:press("commit")
    assert(boss.view.me.mail.state.firm.bank == 0)
    boss:press("tab team")
    boss:press("staff 1")
    boss:press("commit")
    assert(not next(boss.view.me.mail.state.firm.staff))
    boss:press("tab overview")
    boss:press("close")
    boss:press("commit")
    assert(not boss.view.me.mail.state.firm)
end
overlay, clock = oldOverlay, oldClock
