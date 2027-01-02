local Fixture = require("tests.economy.fixture")
local Game = require("games.linden")
local Server = require("engine.server")
local Protocol = require("engine.protocol")

-- Bind synthetic role records to simulation slots, without reading any account or profile directory.
return function(store, database)
    local f = Fixture.new(store, database)
    local admissions = {records = {}}
    function admissions:name(_, id)
        local entry = self.records[id]
        if entry then return entry.name, false, entry.roles end
    end
    local server = setmetatable({sim = f.sim, admissions = admissions, admin = Game.admin, pending = {}}, Server)
    function f:roles(p, roles)
        admissions.records[p.id] = {name = p.name, roles = roles}
        p.teamRoles = roles
        Game.admin.sync(server, p)
    end
    function f:admin(p, action, expected)
        local inbox = self.inbox[p.id]
        local before = inbox.admin
        self.sim.tick = self.sim.tick + 15
        server:receive(p.id, Protocol.events, "app admin " .. action)
        if expected == "off" then
            assert(before and not inbox.admin)
        elseif expected then
            assert(inbox.admin ~= before and inbox.admin.status == expected,
                ("%s returned %s instead of %s"):format(action, inbox.admin and inbox.admin.status or "-", expected))
        else
            assert(inbox.admin == before)
        end
        return inbox.admin
    end
    local player, inbox = f:join(1, "Test")
    f:roles(player, {leadership = true})
    return f, player, inbox, server
end
