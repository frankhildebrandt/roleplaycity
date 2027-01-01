local Framing = require("games.linden.pause.framing")
local Optics = require("games.linden.photos.optics")
local Panel = require("games.linden.ui.panel")
local Path = require("games.linden.pause.path")
local PhotoCamera = require("games.linden.photos.camera")
local Portrait = require("games.linden.pause.portrait")
local Pose = require("games.linden.pause.pose")
local Reach = require("games.linden.pause.reach")
local Spring = require("games.linden.pause.spring")
local ease = require("games.linden.ease")
-- The drive of the camera between the view of the game and the portrait, with the light and the lens that belong to it.
local Film = {}
Film.__index = Film
local pace, quick, settling = 4.8, 15, 4
local stop, dark, veil = 0.7, 0.7, 0.42

function Film.new()
    return setmetatable({travel = Spring.new(), mood = Spring.new()}, Film)
end

local function aspect()
    local width, height = window.size()
    return width / math.max(height, 1)
end

-- Leave the side of the menu free.
local function composed(shot, point)
    local width, height = window.size()
    return Portrait.pose(shot, point, width, height, Panel.layout(1, 1).stage)
end

local function own(client)
    local id = client.session.id
    local avatar = client.scene.avatars[id]
    return client.session.players[id], avatar and avatar.motion
end

-- Ceilings and walls of an upper storey only exist in its own view of the world.
local function surroundings(client, player)
    local storey = client.scene.style.storey
    return storey and storey(client.world, player) or client.world
end

local function room(client, player)
    return Reach.new(surroundings(client, player), player, Portrait.margin(aspect()))
end

-- Look for a portrait and the way there from the present view.
local function plan(client)
    local player, motion = own(client)
    if not motion or not client.camera.eye then return end
    local reach, point, framing, face = room(client, player), Framing.read(player.state, motion)
    local shot = Portrait.find(reach, point, framing, face)
    if not shot then return end
    local from, to = Pose.read(client.camera, client.scene:fov(), point), composed(shot, point)
    return {shot = shot, point = point, path = Path.new(reach, point, from, to)}
end

-- Drive towards the portrait or back. "dim" asks for the darkness around the figure and "haste" for a quick return.
-- Somebody who prefers less motion gets a cut.
function Film:advance(client, wanted, dim, haste, dt)
    if wanted and self.plan == nil then self.plan = plan(client) or false end
    local away = wanted and self.plan and 1 or 0
    if client.scene.graphics and client.scene.graphics.calm then self.travel:rest(away)
    else self.travel:follow(away, dt, haste and quick or pace) end
    self.mood:follow(away == 1 and dim and 1 or 0, dt, haste and quick or pace)
    self.dt = dt
    if not wanted and self.travel.value == 0 then self.plan = nil end
end

function Film:away()
    return self.plan and self.travel.value > 0
end

-- Breathing and dancing move the figure in the picture, not the picture.
local function follow(from, to, dt)
    local share = 1 - math.exp(-settling * dt)
    for _, axis in ipairs({"x", "y", "z"}) do from[axis] = from[axis] + (to[axis] - from[axis]) * share end
    return from
end

-- Only a graded picture can lower its exposure. The others get a dark sheet over everything, which takes less light.
local function graded(graphics)
    local film = graphics and graphics.film
    return film and film.hdr and film.grading
end

local function shade(mood)
    local width, height = window.size()
    overlay.rect(0, 0, width, height, 0, math.max(1, math.floor(veil * mood * 255)) * 0x1000000 + 0x0a1418)
end

-- A warm light from beside the camera and a cool one from behind. Both reach little more than the figure.
local function lamps(view, point, mood)
    local yaw = view.yaw
    local function shine(renderer, aside, up, distance, color, power)
        local x, z = point.x - math.sin(yaw + aside) * distance, point.z + math.cos(yaw + aside) * distance
        renderer:movingLight(x, point.y + up, z, distance + 1.1, color, power * mood)
    end
    return function(renderer)
        shine(renderer, 0.7, 0.75, 1.5, 0xffe3c6, 5.5)
        shine(renderer, -2.4, 0.9, 1.4, 0xbcd8ff, 3)
    end
end

-- The blur of a fast lens that is set to the figure. It needs the light of the HDR picture.
local function lens(view, graphics, distance, share)
    if not (graphics and graphics.film and graphics.film.hdr) then return end
    local across = Optics.crop(window.size())
    return {disc = across * share * Optics.disc(Optics.focal(view.fov, across), stop, distance), focus = distance}
end

-- The camera for this frame, or nothing while the game has its own view.
function Film:view(client)
    local player, motion = own(client)
    if not self:away() or not motion then return end
    local share, mood = ease(self.travel.value), ease(self.mood.value)
    local point, path = follow(self.plan.point, Framing.read(player.state, motion), self.dt), self.plan.path
    local from, to = Pose.read(client.camera, client.scene:fov(), point), composed(self.plan.shot, point)
    local pose = Pose.blend(from, to, path:steer(from, to), share)
    local view = PhotoCamera.new(client.camera, pose.fov)
    view.eye, view.yaw, view.pitch = Pose.eye(pose), pose.yaw, pose.pitch
    path:clear(room(client, player), point, view.eye, share)
    view:place(surroundings(client, player), player, true, motion, aspect())
    view.gain, view.lamp = 1 - dark * mood, lamps(view, point, mood)
    view.optics = mood > 0 and lens(view, client.scene.graphics, pose.distance, mood) or nil
    return view
end

-- Draw the world through this camera. The next frame places the camera of the game as if nothing had happened.
function Film:render(client, player, time)
    local scene = client.scene
    scene.photoCamera = self:view(client)
    scene:render(player, client.actors.visible, client.camera, time)
    scene.photoCamera = nil
    if not graded(scene.graphics) and self.mood.value > 0 then shade(ease(self.mood.value)) end
end

return Film
