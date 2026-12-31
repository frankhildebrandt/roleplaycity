assert(... == "examples.klint.spielabend" and not net, "Bitte mit python3 examples/klint/spielabend.py starten.")
package.path = "./?.lua;./?/init.lua"
clock = {now = os.clock, unix = os.time}

local Fixture = require("tests.economy.fixture")
local Profiles = require("engine.profiles")
local Spielabend = {}

-- Use the two names from the local launcher and the public-world start from the economy tests.
local function guests(restore)
    local home = assert(os.getenv("HOME"))
    local directory = assert(os.getenv("RPC_PROFILES"))
    assert(not os.getenv("RPC_ROSTER") and directory == home .. "/profiles"
        and home == os.getenv("CFFIXED_USER_HOME") and home == os.getenv("TMPDIR"))
    local f = Fixture.new(Profiles.new(directory))
    for i, name in ipairs({"Frank", "Mira"}) do
        local p = f:join(i, name, restore)
        assert(p.created and (p.restored or false) == restore and f.sim.game.characters.ready(p))
        assert(f.sim.game.location(f.sim.world, p) == "Lindenkai")
    end
    return f
end

-- Registration is saved before the fixture places the guests at the café.
function Spielabend.prepare()
    assert(guests(false).sim:flush())
end

-- A second process must be able to join without creating either character.
function Spielabend.restore()
    return guests(true)
end

return Spielabend
