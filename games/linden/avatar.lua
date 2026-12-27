local Look = require("games.linden.character.look")
local Wardrobe = require("games.linden.character.wardrobe")
local Motion = require("games.linden.character.motion")
local prop = require("games.linden.devices.prop")
local Avatar = {}
Avatar.__index = Avatar

function Avatar.new()
    return setmetatable({}, Avatar)
end

function Avatar:animate(player, time, actors, world)
    local code = player.state.look
    if self.code ~= code then
        local look = Look.decode(code)
        self.pose, self.parts = Wardrobe.fit(look)
        self.motion = Motion.new(self.pose, look.body, look.height, Wardrobe.collar(look))
        self.code = code
    end
    self.motion:apply(player, time, actors, world)
    self.motion.ground = world and world:height(self.motion.x, self.motion.z) or 0
end

function Avatar:draw(renderer, player, time, distance)
    local motion = self.motion
    renderer:pose(self.pose, motion.x, motion.ground + motion.offset, motion.z, motion.yaw,
                  motion.blink, motion.jaw, motion.smile, motion.brow, motion.scale)
    for _, part in ipairs(self.parts) do
        if not part.near or not distance or distance < 7 then
            renderer:part(part.mesh, part.texture, part.kind, part.color, part.accent or 0,
                          part.variant or 0, part.transparent)
        end
    end
    prop(renderer, self.pose, motion.hold)
end

function Avatar:studioShadow(renderer, player, time, target, span)
    self:animate(player, time)
    renderer:beginShadow(0, 0, 0.65, 0.78, -0.75, span, target, 2)
    self:draw(renderer, player, time)
    renderer:endShadow()
end

return Avatar
