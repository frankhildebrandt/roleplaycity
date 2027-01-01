local Posture = require("games.linden.posture")
local Registration = require("games.linden.vehicles.registration")
local plates = require("games.linden.vehicles.plates")
local models = require("games.linden.vehicles.catalog")

-- Collect the strokes of both plates, seen from in front of each. The strip of the first model ends 0.192 m to the left.
local function strokes(text, spec)
    local seen = {}
    local function corner(x, z)
        x = z < 0 and -x or x
        assert(x > -0.185 and x < 0.245, text .. " leaves its plate")
        seen[#seen+1] = ("%.3f"):format(x)
    end
    plates({box = function() end, triangle = function(_, ax, _, az, bx, _, bz, cx, _, cz)
        corner(ax, az) corner(bx, bz) corner(cx, cz)
    end}, text, spec)
    return table.concat(seen, " ")
end

-- Every car has a plate of its own that fits and that a police report accepts.
local seen = {}
for id = 1, Posture.maxCar do
    local text = Registration.of(id)
    assert(not seen[text] and Registration.valid(text), text)
    seen[text] = true
    strokes(text, models[1])
end
for _, spec in ipairs(models) do if spec.plateY then strokes(Registration.of(Posture.maxCar), spec) end end
for _, text in ipairs({"LH-07", "LH-112", "B 1"}) do assert(Registration.valid(text), text) end
for _, text in ipairs({"", "AB", "123", "ab 12", "AB 12345", "AB\n12"}) do assert(not Registration.valid(text), text) end
