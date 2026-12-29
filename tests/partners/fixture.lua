local Fixture = require("tests.economy.fixture")
local Protocol = require("engine.protocol")
local Game = require("games.linden")

-- Use the real dispatcher and a store with two saved characters, including the last network slot.
return function()
    local f = Fixture.new()
    local a, one = f:join(1, "Nora")
    local b, two = f:join(128, "Emil")
    a.x, a.z, b.x, b.z = 0, 5, 1, 5
    f.sim.tick = 60
    function f:request(p, message)
        self.sim.service:receive(p, "partners " .. message)
    end
    function f:payload(to, action)
        return ("offer %d %d %s %s"):format(to.id, self.sim.tick, to.publicName or to.name, action)
    end
    function f:offer(action)
        self:request(a, self:payload(b, action))
        local invite = assert(two.partners.current)
        assert(invite.incoming and not one.partners.current.incoming and invite.key == one.partners.current.key)
        return invite.key
    end
    function f:start(action)
        local key = self:offer(action)
        self:request(b, "accept " .. key)
        return key
    end
    function f:update(ticks)
        self.sim.tick = self.sim.tick + ticks
        self.sim.service:update()
    end
    function f:snapshot()
        return assert(Protocol.readSnapshot(Protocol.snapshot(self.sim, a), Game)).players
    end
    function f:done()
        assert(not a.partnership and not b.partnership and not a.state.partner and not b.state.partner)
        assert(not one.partners.current and not two.partners.current and not next(self.sim.service.partners.active))
    end
    return f, a, b, one.partners, two.partners
end
