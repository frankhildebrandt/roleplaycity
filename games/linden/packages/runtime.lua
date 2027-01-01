local Bridge = require("games.linden.packages.bridge")

-- Leave the committed world, simulation and camera untouched, even when removing the final package.
return function(client, me)
    local session = client.session
    local packs = session.packages
    if not packs then return end
    local inbox = session.inbox
    if not inbox.admin or session.closed then
        if packs.bridge or packs.preview then Bridge.disable(packs) end
    elseif packs.bridge then
        Bridge.poll(packs, client.world, me, client.camera)
    end
    local env = client.world.environment
    packs:tick(env and env.stamp or 0)
    local objects = client.scene.objects
    local hud, lab = client.hud, packs.labor
    if lab then
        local ready = not (hud.device or hud.admin or inbox.paused or client.settings and client.settings.active
            or client.gestures and client.gestures.active or client.photos and client.photos.mode)
        lab:advance(client.world, me, clock.now(), ready and window.focused() and not me.state.car and input.pressed(string.byte("Y")))
    end
    if objects.probe then objects:probe(lab and lab.frame) end
    if objects.scope == packs.active then return end
    local menu = packs.active.byID[hud.number]
    if hud.app == "package" and not (menu and menu.title) then
        local old = objects.scope and objects.scope.byID[hud.number]
        hud:dismiss()
        if old and old.notice then inbox:notify(old.title, old.notice) end
    elseif hud.app == "commands" and not next(packs.active.commands) then
        hud:dismiss()
    end
    objects:decorate(packs.active)
    hud.page, hud.frame = 1, nil
end
