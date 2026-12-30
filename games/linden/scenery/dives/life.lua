local Dives = require("games.linden.scenery.dives")
local Marker = require("games.linden.scenery.dives.marker")
local shoal = require("games.linden.scenery.dives.shoal")
local Water = require("games.linden.island.water")
local waves = require("games.linden.diving.waves")
local sin,cos = math.sin,math.cos
local Life = {}
Life.__index = Life

function Life.new()
    return setmetatable({fish = {}}, Life)
end

local function school(self, renderer, site, time)
    local kind = site.number == 1 and 1 or site.number == 5 and 3 or 2
    self.fish[kind] = self.fish[kind] or shoal(kind)
    local t = 0.37*time+site.number
    local x,z = 2.36*sin(t),-1.91+0.69*cos(t)
    local y = site.y+1.94+0.23*site.number+0.24*sin(2*t)
    local yaw = site.yaw+math.atan2(0.69*sin(t),2.36*cos(t))
    local c,s = cos(site.yaw),sin(site.yaw)
    renderer:draw(self.fish[kind], site.x+x*c+z*s, y, site.z+z*c-x*s, yaw+0.059*sin(10*time),0,0.07*cos(t))
end

-- Leave each exhalation where the regulator was. It drifts up even when the swimmer turns away.
local function bubbles(self, renderer, m, time)
    local stroke = m.swimming
    if not stroke.breathing or m.depth <= 0.55 then return end
    local cloud = stroke.cloud
    if not cloud or time < cloud.at or time-cloud.at > 2.6 then
        cloud = cloud or {}
        cloud.x, cloud.y, cloud.z = m.eyeX+cos(m.yaw)*0.14,m.ground+m.eyeY-0.09,m.eyeZ-sin(m.yaw)*0.14
        cloud.at, stroke.cloud = time, cloud
    end
    local t = time-cloud.at
    local y = cloud.y+t*1.14
    if y+0.47 > Water.level(cloud.x,cloud.z) then return end
    self.bubbles = self.bubbles or Marker.bubbles()
    renderer:draw(self.bubbles, cloud.x+0.10*sin(t*2),y,cloud.z+0.07*t,t,0,0)
end

-- A plain trail for those who go without the rings of scenery/wakes.
local function wake(self, renderer, m, climate)
    local stroke = m.swimming
    if m.depth > 0.14 or stroke.swim < 0.23 then return end
    self.wake = self.wake or Marker.wake()
    local c,s = cos(m.yaw),sin(m.yaw)
    local t = stroke.t*2*math.pi
    for side=-1,1,2 do
        local across,along = side*(0.39+0.14*sin(t)),0.09-0.28*cos(t)
        local x,z = m.x+c*across+s*along, m.z+c*along-s*across
        local y = Water.level(x,z)+waves(x,z,climate)
        renderer:draw(self.wake, x, y+0.015*sin(t), z, m.yaw+side*0.36, 0.064*cos(t), 0)
    end
end

function Life:draw(renderer,camera,climate,avatars,rings)
    if not climate or camera.reflected then return end
    local eye,time = camera.eye,climate.seconds
    for _, site in ipairs(Dives) do
        local x,z = site.buoyX,site.buoyZ
        local distance = (x-eye.x)^2+(z-eye.z)^2
        if distance < 190^2 then
            self.buoy = self.buoy or Marker.buoy()
            local y = Water.level(x,z)+waves(x,z,climate)
            renderer:draw(self.buoy,x,y,z,site.yaw+0.12*sin(time*0.83),0,0)
            if camera.submerged and distance < 26^2 then school(self,renderer,site,time) end
        end
    end
    if not avatars then return end
    for _, avatar in pairs(avatars) do
        local m = avatar.motion
        if m and m.swimming and (m.x-eye.x)^2+(m.z-eye.z)^2 < 22^2 then
            if camera.submerged then bubbles(self,renderer,m,time) elseif not rings then wake(self,renderer,m,climate) end
        end
    end
end

return Life
