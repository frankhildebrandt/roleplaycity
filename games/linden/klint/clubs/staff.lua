-- What bartenders and DJs have in common. A crew brings its own "perform" and may "furnish" its hands.
local Staff = {}
Staff.__index = Staff
local range,room = 30,3
local sqrt = math.sqrt

function Staff.crew()
    local crew = setmetatable({},Staff)
    crew.__index = crew
    return crew
end

-- Metres to the camera, or nothing for anyone too far away or well behind it. A lamp looks around without a target.
local function reach(actor,camera)
    local eye,target = camera.eye,camera.target
    local x,y,z = actor.x-eye.x,0.9-eye.y,actor.z-eye.z
    local distance = sqrt(x*x+y*y+z*z)
    if distance>range then return end
    if target then
        local u,v,w = target.x-eye.x,target.y-eye.y,target.z-eye.z
        if x*u+y*v+z*w< -room*sqrt(u*u+v*v+w*w) then return end
    end
    return distance
end

-- Shadows, mirrors and the main pass each skip whoever they cannot see. The first to see someone moves them, and
-- the others show the same pose.
function Staff:draw(renderer,camera,time,avatars)
    for _,set in ipairs(self) do
        local a = set.actor
        local distance = reach(a,camera)
        if distance and renderer:visible(a.x,0.9,a.z,room) then
            if time~=set.time then self.perform(set,time,avatars,distance) end
            set.avatar:draw(renderer,a,time,distance)
            if self.furnish and not set.avatar.hidden then self.furnish(renderer,set,distance) end
        end
    end
end

-- Darken the floor under the feet ahead of the main pass. The feet never move, so an older pose will do.
function Staff:contacts(renderer,camera)
    for _,set in ipairs(self) do
        if set.time and reach(set.actor,camera) then set.avatar:contacts(renderer,camera.eye) end
    end
end

return Staff
