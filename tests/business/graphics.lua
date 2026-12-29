local Tablet = require("tests.business.tablet")
local Apps = require("games.linden.devices.apps")
local display = require("games.linden.devices.display")
local previous = Apps.screens.business
Apps.screens.business = require("games.linden.business.app")
assert(os.ensureDirectory("build"))
window.open(1280, 800, "Lindenholm · Unternehmen", true)
window.minimum(560, 420)
window.limit(0)
local fonts = require("engine.client.fonts").new()

for _, size in ipairs({{1280, 800}, {560, 420}}) do
    window.resize(unpack(size))
    window.begin()
    window.finish()
    assert(not window.visible())
    Tablet.exercise(function(t, capture)
        local hud = t.hud
        hud.app, hud.device, hud.fonts = "business", "tablet", fonts
        hud.bannerView = function() end
        window.begin()
        overlay.clear(0x32484e)
        display(hud, t.view, 1)
        if capture then assert(window.screenshot("build/business-" .. capture .. "-" .. size[1] .. ".png")) end
        window.finish()
        return hud.frame
    end)
end
Apps.screens.business = previous
print("PASS business | tablet, contract, stock, price confirmation, delivery, invoice at two window sizes")
