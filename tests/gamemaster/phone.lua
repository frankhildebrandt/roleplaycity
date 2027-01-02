local Input = require("tests.admin.input")

-- An announcement goes from the server to the preview of a phone, to its page and back to the list of events.
return function()
    local ui = Input.new()
    local f, me, inbox, hud = ui.f, ui.me, ui.inbox, ui.hud
    local master = f:join(2, "Mira")
    f:roles(master, {gamemaster = true})
    f:advance(1)
    f.sim.service:update()
    local nothing = function() end
    overlay = setmetatable({}, {__index = function() return nothing end})
    function hud.fonts.body.draw(_, text) ui.labels[text] = true end
    ui.width, ui.height, ui.view.name, ui.view.players = 1280, 800, "Özlem Brandt", f.sim.players
    function hud.dispatch(data)
        f.sim.tick = f.sim.tick + 15
        f.sim.service:receive(me, data:match("^app (.+)$"))
    end
    local function direct(line, status)
        f.sim.tick = f.sim.tick + 15
        f.sim.service:receive(master, "direct " .. line)
        assert(f.inbox[2].direction.note == status, f.inbox[2].direction.note)
    end
    local function announce(sender, text) direct(("run notice all 0 5 %s\t%s"):format(sender, text), "started") end
    local function press(id)
        for _, box in ipairs(hud.frame.areas) do
            if box.id == id then
                local frame = hud.frame
                return ui:step({x = frame.x + frame.scale * (box.x + box.w / 2), y = frame.y + frame.scale * (box.y + box.h / 2)})
            end
        end
        error("Missing " .. id .. " on " .. hud.app)
    end
    local function shows(sender, text)
        ui:step()
        return hud.app == "announcement" and ui.labels["Durchsage"] and ui.labels[sender] and ui.labels["gerade eben"]
            and ui.labels[text]
    end

    -- The preview opens the page with a click or as the phone comes out.
    announce("Hafenamt", "Die Fähre fällt heute aus.")
    inbox.alert.at = clock.now() - 1
    ui:step()
    assert(hud.peekBox and ui.labels["Hafenamt"] and not hud.device)
    ui:step({x = hud.peekBox.x + 90, y = hud.peekBox.y + 40})
    assert(hud.device == "phone" and shows("Hafenamt", "Die Fähre fällt heute aus."))
    press("back")
    assert(hud.app == "notices" and #inbox.notices == 1)
    press("@open " .. inbox.notices[1].id)
    assert(shows("Hafenamt", "Die Fähre fällt heute aus."))

    -- The page that is open empties itself when the announcement is taken back.
    direct("stop notice 1", "ended")
    ui:step()
    assert(ui.labels["Nicht mehr aktuell"] and not ui.labels["Hafenamt"] and #inbox.notices == 0)
    press("close")
    announce("Rathaus", "Heute schließen wir früher.")
    ui:step()
    hud:launch("phone", ui.view)
    assert(hud.device == "phone" and shows("Rathaus", "Heute schließen wir früher."))
    press("close")

    -- On a tablet in use the banner leads to the page.
    hud:launch("tablet", ui.view)
    announce("Sturmwarte", "Bleibt bitte in den Häusern.")
    ui:step()
    assert(hud.device == "tablet" and hud.app == "home" and ui.labels["Sturmwarte"])
    press("banner")
    assert(hud.device == "tablet" and shows("Sturmwarte", "Bleibt bitte in den Häusern."))

    -- The longest text stays complete.
    press("close")
    local digits, length = {}, 0
    for i = 1, 60 do digits[i] = ("%03d"):format(i) end
    announce("Klinik", table.concat(digits))
    ui:step()
    hud:launch("phone", ui.view)
    ui:step()
    for label in pairs(ui.labels) do length = length + #(label:match("^%d+$") or "") end
    assert(length == 180, "Only " .. length .. " letters of a long announcement are there")

    -- The book shows the name from the phone profile, not the account behind it.
    hud.dispatch("app profile Özlem Brandt")
    press("home")
    press("contacts")
    ui:step()
    assert(ui.labels["Özlem Brandt"] and ui.labels["Ö"] and not ui.labels[me.name])
    ui:close()
end
