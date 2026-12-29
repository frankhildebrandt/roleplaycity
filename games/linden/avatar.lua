local Look = require("games.linden.character.look")
local Wardrobe = require("games.linden.character.wardrobe")
local Motion = require("games.linden.character.motion")
local Hair = require("games.linden.character.hair_motion")
local Coat = require("games.linden.character.coat_motion")
local Hem = require("games.linden.character.skirt_motion")
local Levels = require("games.linden.levels")
local Accessories = require("games.linden.character.accessories")
local prop = require("games.linden.devices.prop")
local Interactions = require("games.linden.character.interactions")
local Ragdoll = require("games.linden.character.ragdoll")
local Rest = require("games.linden.rest.pose")
local Avatar = {}
Avatar.__index = Avatar

function Avatar.new()
    return setmetatable({}, Avatar)
end

-- A fastening changes neither the fitted meshes nor the current step, grip or seat.
local function closureOnly(before, after)
    if before.coatClosure == after.coatClosure then return false end
    for _, key in ipairs(Look.fields) do
        if key ~= "coatClosure" and before[key] ~= after[key] then return false end
    end
    return true
end

local function batch(parts)
    local result = SkinBatch.new()
    for _, part in ipairs(parts) do
        result:add(part.mesh, part.texture, part.kind, part.color, part.accent or 0,
                   part.variant or 0, part.transparent, part.near or false)
    end
    return result
end

local function dress(self, player, look)
    self.duty = player.state.duty
    if self.duty then look = require("games.linden.duty.appearance").dress(look, self.duty) end
    self.ink, self.studio, look.studio = player.ink, player.studio, player.studio
    look.picking = player.region ~= nil
    self.pose, self.parts = Wardrobe.fit(look, self.ink)
    self.batch, self.inside = batch(self.parts), nil
    self.motion = Motion.new(self.pose, look.body, look.height, Wardrobe.collar(look), self.parts.sole, look)
    self.motion.flex = Hair.flex(look)
    self.hem = self.parts.skirt and Hem.new(self.parts.skirt, look.skirt)
    if self.hem then self.motion.skirtRest = Hem.armRest(look, self.motion) end
    self.interactions = Interactions.new(self.pose, look)
    self.ragdoll, self.rest = Ragdoll.new(self.pose, look), Rest.new()
    return look
end

function Avatar:animate(player, time, actors, world)
    local code = player.state.look
    local replace = self.duty ~= player.state.duty or self.ink ~= player.ink or self.studio ~= player.studio
    if self.code ~= code or replace then
        local look = Look.decode(code)
        if replace or not self.coat or not closureOnly(self.look, look) then
            look = dress(self, player, look)
        end
        self.coat = Coat.new(self.parts, look, self.coat, time)
        self.look, self.code = look, code
    end
    local layer = world and Levels.view(world, player.state.floor)
    Hair.forces(self.motion, player, world, time)
    local motion = self.motion
    if self.coat then self.coat:update(self.batch, motion, time, player.state) end
    self.interactions:prepare(player, time, motion)
    motion:apply(self.rest:actor(player), time, actors, layer)
    if self.hem then self.hem:update(self.batch, motion, player.speed) end
    motion.ground = (layer and layer:height(motion.x, motion.z) or 0) + (player.lift or player.state.lift or 0)
    self.interactions:apply(player, time, motion, layer)
    self.rest:apply(player, time, motion, layer)
    motion.vehicle = nil
    if player.state.car and world and world.vehicles then
        world.vehicles:pose(player, motion)
        motion.sitting.ground = motion.ground
    elseif motion.sitting.car and motion.sitting.ground and motion.seated > 0 then
        motion.ground = motion.ground + (motion.sitting.ground-motion.ground)*motion.seated
    end
    self.ragdoll:apply(player, time, motion, layer)
    if actors then player.eyeY = motion.eyeY end
    if player.region then require("games.linden.tattoos.pose")(self.pose, player.region) end
end

-- Move the visual load with the hands. Keep the centre close to the server's swept collision box.
function Avatar:grip(body)
    local motion, action = self.motion, self.interactions
    local x, y, z = motion:grasp()
    local t = action.elapsed or 0
    local weight = action.id == 3 and (t-0.64)/0.17 or action.id == 4 and (0.82-t)/0.18 or 1
    weight = math.max(0, math.min(1, weight))
    local function limit(n, range) return math.max(-range, math.min(range, n)) * weight end
    local rise = body.item.shape.seats and 0.07 or 0
    return limit(x-body.x, .13), limit(y+rise-body.y, .19+rise), limit(z-body.z, .13)
end

-- Keep the local hands and clothing in the cabin. The mirror and shadows still see the complete head.
function Avatar:drawInside(renderer, player, time)
    if not self.motion.vehicle then return end
    if not self.inside then
        local _, parts = Wardrobe.fit(self.look, self.ink, true)
        self.inside = batch(parts)
    end
    if self.coat then self.coat:drape(self.inside) end
    self:draw(renderer, player, time, nil, self.inside)
end

function Avatar:draw(renderer, player, time, distance, inside)
    local motion = self.motion
    local height = motion.ground + motion.offset
    -- Allow for outstretched limbs, long hair and held props even at the edge of a shadow cascade.
    if distance and not self.ragdoll.rig
        and not renderer:visible(motion.x, height + 0.9, motion.z, 3.0 * motion.scale) then return end
    renderer:pose(self.pose, motion.x, height, motion.z, motion.yaw,
                  motion.blink, motion.jaw, motion.smile, motion.brow, motion.scale)
    local parts = inside or self.batch
    parts:draw(renderer, not distance or distance < 7)
    if not self.studio and not inside then Accessories.draw(renderer, self.pose, self.look, distance) end
    prop(renderer, self.pose, motion.hold)
end

-- Transform the same heel and toe points as the gait solver, including the stride and seat pose.
function Avatar:contacts(renderer, eye)
    local motion, pose = self.motion, self.pose
    if (eye.x - motion.x)^2 + (eye.z - motion.z)^2 > 12^2 then return end
    local c, s = math.cos(motion.yaw) * motion.scale, math.sin(motion.yaw) * motion.scale
    local function world(x, y, z)
        return motion.x + x*c + z*s, motion.ground + motion.offset + y * motion.scale, motion.z + z*c - x*s
    end
    for i, foot in ipairs(motion.gait.feet) do
        local x, y, z, u, v, w = foot:contacts(pose, motion.gait.legs[i])
        x, y, z = world(x, y, z)
        renderer:contact(x, y, z, world(u, v, w))
    end
end

function Avatar:studioShadow(renderer, player, time, target, span, world)
    self:animate(player, time, nil, world)
    renderer:beginShadow(0, 0, 0.65, 0.78, -0.75, span, target, 2)
    self:draw(renderer, player, time)
    renderer:endShadow()
end

return Avatar
