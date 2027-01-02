local Menu = require("games.linden.gamemaster.menu")
-- Capture the figures of an account, alone and beside the tools of the game masters, and the registration of a new one.
return function(client, game, f, session)
    local hud, cast = client.hud, f.sim.service.cast
    local function draw(name)
        client.actors:update(session.players, 1)
        client:render(clock.now(), "build/gamemaster-" .. name .. ".png")
    end
    local list = {}
    cast.accounts.Test = list
    for i, name in ipairs({"Friederike von Hohenstein", "Özlem Kaya", "Kapitän Hinnerk Brandt-Petersen", "Mila Sand",
                           "Ove Jansen", "Wilhelmina Petersen-Lütt", "Jonte Ahlers", "Ida Sörensen"}) do
        list[i] = {number = i, key = i == 1 and "Test" or "neben-" .. i, name = name}
    end
    list.main = list[1]
    for _, size in ipairs({{1280, 800}, {560, 420}}) do
        window.resize(unpack(size))
        for name, roles in pairs({figuren = {team = true}, ["figuren-spielleitung"] = {team = true, gamemaster = true}}) do
            f:roles(session.players[1], roles)
            cast:update()
            f.sim.service.gamemaster:update()
            hud.device, hud.app = "gamemaster", "gamemaster"
            hud.counter = Menu.open(hud, client.style.view(client))
            hud.counter:select(#hud.counter.tabs)
            hud.counter:go(4)
            draw(name .. "-" .. size[1])
            hud:dismiss()
        end
        session.profile = game.characters.parse(game.characters.packet(session.players[1], "figure"))
        session.profile.created = false
        for _, figure in ipairs(session.inbox.cast.figures) do figure.here = false end
        client.editor:sync(session)
        draw("registrierung-" .. size[1])
        client.editor:finish()
    end
    f:roles(session.players[1], {gamemaster = true})
    cast:update()
end
