local Blinkers = require("games.linden.vehicles.blinkers")
local Signals = {}
local patience = 0.14
local waiting

-- Press the left stick for the left indicator, the right one for the right and both for the hazard lights. A single
-- press waits a moment for the other stick.
function Signals.read(pad, driving, dt)
    if not driving then waiting = nil return end
    local left, right = pad.pressed("leftstick"), pad.pressed("rightstick")
    local choice = left and Blinkers.left or right and Blinkers.right
    if left and right or choice and waiting and waiting.choice ~= choice then
        waiting = nil
        return Blinkers.hazard
    end
    if choice then waiting = {choice = choice, time = 0} return end
    if not waiting then return end
    waiting.time = waiting.time + dt
    if waiting.time < patience then return end
    choice, waiting = waiting.choice, nil
    return choice
end

return Signals
