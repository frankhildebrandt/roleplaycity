local Avatar = require("games.linden.avatar")
local Look = require("games.linden.character.look")
local Clerk = {}
Clerk.__index = Clerk

local function attendant()
    local look = Look.neutral()
    look.profile,look.skin,look.age,look.eyes = 2,4,2,6
    look.hair,look.color,look.brows,look.beard = 17,1,4,2
    look.shape,look.jaw,look.cheeks,look.bones = 6,5,4,5
    look.outfit,look.trousers,look.dye,look.pants,look.wristL = 1,3,1,8,2
    return Look.encode(look)
end

function Clerk.new()
    local actor = {id=0,name="Avery Cole",x=131,z=13039.49,yaw=0,speed=0,
        state={look=attendant(),wave=0,floor=0}}
    return setmetatable({actor=actor,avatar=Avatar.new()},Clerk)
end

-- Turn towards the nearest customer at the service window, never towards the camera.
local function facing(actor,avatars)
    if not avatars then return 0 end
    local best,yaw = 3.6^2,0
    for _,avatar in pairs(avatars) do
        local other = avatar.motion
        if other then
            local x,z = actor.x-other.x,actor.z-other.z
            local d = x*x+z*z
            if z>1 and math.abs(x)<1.9 and d<best then
                best,yaw = d,math.atan2(x,z)*0.66
            end
        end
    end
    return yaw
end

-- Both passes share the pose. Use the kiosk floor as ground since lift triggers a jump.
function Clerk:draw(renderer,eye,time,avatars)
    local actor = self.actor
    local distance = (eye.x-actor.x)^2+(eye.z-actor.z)^2
    if distance>42^2 then return end
    if time~=self.time then
        local dt = self.time and math.max(0,time-self.time) or 1
        self.time = time
        actor.yaw = actor.yaw+(facing(actor,avatars)-actor.yaw)*(1-math.exp(-5*dt))
        self.avatar:animate(actor,time,nil,nil,nil,math.sqrt(distance))
        if self.avatar.hidden then return end
        self.avatar.motion.ground = 0.07
    end
    self.avatar:draw(renderer,actor,time,math.sqrt(distance))
end

return Clerk
