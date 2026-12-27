local Look = require("games.linden.character.look")
local Wardrobe = require("games.linden.character.wardrobe")
local Motion = require("games.linden.character.motion")
local Hair = require("games.linden.character.hair_motion")
local Levels = require("games.linden.levels")
local Accessories = require("games.linden.character.accessories")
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
        self.motion.flex, self.motion.hair = Hair.flex(look), Hair.step
        self.look, self.code = look, code
    end
    local layer = world and Levels.view(world, player.state.floor)
    Hair.forces(self.motion, player, world, time)
    self.motion:apply(player, time, actors, layer)
    self.motion.ground = layer and layer:height(self.motion.x, self.motion.z) or 0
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
    Accessories.draw(renderer, self.pose, self.look, distance)
    prop(renderer, self.pose, motion.hold)
end

-- Transform the same heel and toe points as the gait solver, including the stride and seat pose.
function Avatar:contacts(renderer, eye)
    local motion, pose = self.motion, self.pose
    if (eye.x - motion.x)^2 + (eye.z - motion.z)^2 > 12^2 then return end
    local c, s = math.cos(motion.yaw) * motion.scale, math.sin(motion.yaw) * motion.scale
    local function sole(bone, advance)
        local bx, _, bz = pose:pivot(bone)
        local x, y, z = pose:point(bone, bx, 0, bz + advance)
        return motion.x + x*c + z*s, motion.ground + motion.offset + y * motion.scale, motion.z + z*c - x*s
    end
    for _, side in ipairs({"l", "r"}) do
        local x, y, z = sole("foot_" .. side, 0.052)
        renderer:contact(x, y, z, sole("ball_" .. side, 0))
    end
end

function Avatar:studioShadow(renderer, player, time, target, span)
    self:animate(player, time)
    renderer:beginShadow(0, 0, 0.65, 0.78, -0.75, span, target, 2)
    self:draw(renderer, player, time)
    renderer:endShadow()
end

return Avatar
