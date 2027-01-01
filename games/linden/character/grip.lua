local Grip = {}
Grip.__index = Grip
local shown = 0.16

-- Upper arm, forearm and wrist rotations fitted to the right palm of each rig.
-- The tablet pose mirrors to the other hand. Angles are pitch, yaw and roll.
local poses = {
    {
        {0.402, 0.273, -0.365, 0.813, 0.418, -0.515, -0.280, -0.526, 0.015},
        {0.277, 0.189, -0.365, 0.829, 0.354, -0.480, -0.415, -0.490, -0.110},
        {1.134, -0.232, -0.577, 1.115, 1.212, -0.459, -0.040, 0.592, 0.708},
    },
    {
        {0.409, 0.249, -0.400, 0.860, 0.397, -0.498, -0.247, -0.535, 0.136},
        {0.288, 0.157, -0.395, 0.846, 0.315, -0.456, -0.378, -0.482, -0.013},
        {1.243, -0.243, -0.592, 1.284, 1.202, -0.441, -0.151, 0.446, 0.611},
    },
}

-- Rigid mounts in the same bind space as the character mesh.
local mounts = {
    {
        {0.5158, 1.0307, -0.3209, -1.1890, -0.1718, 1.2713},
        {0.4924, 0.9493, -0.3391, -1.1850, -0.1763, 1.2606},
        {0.5419, 1.0438, -0.3161, -1.6764, 0.9104, 2.6941},
    },
    {
        {0.4494, 0.9519, -0.2546, -1.1909, -0.3150, 1.3437},
        {0.4160, 0.8723, -0.2621, -1.1850, -0.3299, 1.3348},
        {0.4851, 0.9606, -0.2536, -1.6599, 0.9302, 2.7295},
    },
}

-- Curl of each finger, spread and the thumb angles and thumb curl. The screen faces the thumb.
local reading = {
    {0.17, 0.35, 0.41, 0.32, -0.046, -0.285, -0.390, 0.45, 0.33},
    {0.22, 0.42, 0.48, 0.40, -0.043, -0.265, -0.272, 0.35, 0.4},
}
local calling = {
    {-0.42, -0.35, -0.27, -0.33, -0.171, 0.045, -0.472, 0.20, -0.31},
    {-0.40, -0.36, -0.31, -0.38, -0.096, 0.085, -0.434, 0.17, -0.33},
}

-- Close the hand around the device and let the thumb scroll now and then.
function Grip:shape(sign, shape, breath)
    if self.amount == 0 then return end
    local screen = self.tablet + (sign == 1 and self.phone or 0)
    local call = sign == 1 and self.ear or 0
    for i = 1, 9 do
        shape[i] = (1 - screen - call) * shape[i] + reading[self.body][i] * screen + calling[self.body][i] * call
    end
    if sign == 1 then shape[6] = shape[6] + 0.065 * screen * math.max(0, math.sin(5 * breath)) end
end

function Grip.new(body)
    return setmetatable({body = body, phone = 0, tablet = 0, ear = 0, amount = 0, rise = 0, mount = {}}, Grip)
end

-- A handset uses the right hand. Only the tablet needs both palms.
function Grip:occupied(sign)
    return (sign == 1 and self.amount or self.tablet) >= shown
end

function Grip:update(device, dt)
    if not device and self.amount == 0 then return end
    -- Stow the old device before lifting a different one. A call uses the same handset.
    local switching = (device == 2 and self.phone + self.ear > 0) or (device ~= 2 and self.tablet > 0)
    if switching and dt < 0.25 then device = nil end
    if self.target ~= device then
        self.target, self.progress = device, 0
        self.fromPhone, self.fromTablet, self.fromEar = self.phone, self.tablet, self.ear
    end
    if self.progress == 1 then return end
    local t = math.min(1, self.progress + dt / 0.36)
    self.progress = t
    local weight = t * t * (3 - 2 * t)
    local function mix(start, mode)
        return start * (1 - weight) + (device == mode and weight or 0)
    end
    self.phone = mix(self.fromPhone, 1)
    self.tablet = mix(self.fromTablet, 2)
    self.ear = mix(self.fromEar, 3)
    self.amount = self.phone + self.tablet + self.ear
    if not self:occupied(1) then return end
    local model = mounts[self.body]
    for i = 1, 6 do
        self.mount[i] = (self.phone * model[1][i] + self.tablet * model[2][i] + self.ear * model[3][i]) / self.amount
    end
end

-- Turn one joint of an arm towards the device. "rise" lifts the upper arm of somebody bent far forward off the knees.
function Grip:arm(sign, index, pitch, yaw, roll)
    if self.amount == 0 then return pitch, yaw, roll end
    local pose = poses[self.body]
    local first = 3 * (index - 1)
    local function angle(k, normal, direction)
        local i = first + k
        if sign < 0 then return normal * (1 - self.tablet) + pose[2][i] * self.tablet * direction end
        return normal * (1 - self.amount) + pose[1][i] * self.phone + pose[2][i] * self.tablet + pose[3][i] * self.ear
    end
    local rise = index == 1 and self.rise * (sign < 0 and self.tablet or self.phone + self.tablet) or 0
    return angle(1, pitch, 1) + rise, angle(2, yaw, sign), angle(3, roll, sign)
end

return Grip
