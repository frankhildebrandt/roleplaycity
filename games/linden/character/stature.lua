local Stature = {}
local heights = {181, 170}
local eye = {1.70, 1.59}
local drop = {0.41, 0.34}
local seat = 0.47

function Stature.centimeters(body, height)
    return heights[body] + ((height or 5) - 5) * 4
end

function Stature.scale(body, height)
    return Stature.centimeters(body, height) / heights[body]
end

-- Keep the pelvis on the same seat while the legs and torso change length.
function Stature.seatDrop(body, scale)
    return drop[body] + seat * (1 - 1 / scale)
end

function Stature.eyeHeight(body, seated, height)
    local scale = Stature.scale(body, height)
    return (eye[body] - (seated and Stature.seatDrop(body, scale) or 0)) * scale
end

return Stature
