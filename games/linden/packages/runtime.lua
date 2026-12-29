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
    if objects.scope == packs.active then return end
    local hud = client.hud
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
