local Look = require("games.linden.character.look")
local Wardrobe = require("games.linden.character.wardrobe")
local Motion = require("games.linden.character.motion")
local Avatar = {}
Avatar.__index = Avatar

function Avatar.new()
    return setmetatable({}, Avatar)
end

function Avatar:draw(renderer, player, time)
    local code = player.state.look
    if self.code ~= code then
        local look = Look.decode(code)
        self.pose, self.parts = Wardrobe.fit(look)
        self.body, self.code = look.body, code
    end
    local offset = Motion.apply(self.pose, player, self.body, time)
    renderer:pose(self.pose, player.x, offset, player.z, player.yaw, Motion.expression(player, time))
    for _, part in ipairs(self.parts) do
        renderer:part(part.mesh, part.texture, part.kind, part.color, part.accent or 0,
                      part.variant or 0, part.transparent)
    end
end

return Avatar
