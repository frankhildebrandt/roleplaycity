-- The movement of a handover travels behind everything else, with and without a visible thing.
local Look = require("games.linden.character.look")
local Bounds = require("engine.bounds")
local Game = require("games.linden")
local State = require("games.linden.state")

-- Read it like a client does, with the check of the alphabet in front.
local function receive(data)
    local valid, read = Bounds.read(Game, data)
    return valid and read or nil
end

local function state(change)
    local s = {floor = 0, mode = 1, wave = 0, sitting = false, look = Look.encode(Look.neutral())}
    for key, value in pairs(change) do s[key] = value end
    return s
end

local plain = State.encode(state({}))
for role = 1, 2 do
    for _, left in ipairs({false, true}) do
        for _, passed in ipairs({false, true}) do
            for _, good in ipairs({false, "pistol", "pack", "neuaaa", "neudat"}) do
                local sent = state({pass = role, passPeer = 128, passLeft = left or nil, passed = passed or nil,
                                    passGood = good or nil, gear = {back = "pack"}, sitting = role == 2,
                                    consume = left and "haze" or nil, consumeAge = left and 3 or nil})
                local got = assert(receive(State.encode(sent)))
                for _, key in ipairs({"pass", "passPeer", "passLeft", "passed", "passGood", "sitting"}) do
                    assert(got[key] == sent[key], key)
                end
                assert(got.gear.back == "pack")
            end
        end
    end
end
assert(#State.encode(state({pass = 1, passPeer = 1})) == #plain + 7 and State.decode(plain).pass == nil)
for _, broken in ipairs({"~:", "~:10100", "~:100", "~:00100", "~:30100", "~:10000", "~:G0100", "~:101VG", "~:1010:"}) do
    local read = receive(plain .. broken)
    assert(broken == "~:10100" and read or not read, broken)
end
-- Somebody who only hands something over stays visible, even if the thing is unknown.
local reported
local mended = State.mend(state({pass = 1, passPeer = 2, passGood = "unknown"}), nil, function(key) reported = key end)
assert(mended and reported == "pass" and not State.decode(mended).pass)
