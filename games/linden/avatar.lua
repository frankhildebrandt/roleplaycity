local Ranks = require("games.linden.duty.ranks")
local KCPD = require("games.linden.duty.kcpd")
local Finish = require("games.linden.closet.finish")
local Look = require("games.linden.character.look")
local Wardrobe = require("games.linden.character.wardrobe")
local Photos = require("games.linden.character.skin_photos")
local BodyHair = require("games.linden.character.body_hair")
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
local Influence = require("games.linden.influence")
local Wetness = require("games.linden.character.wetness")
local Swim = require("games.linden.diving.pose")
local Gear = require("games.linden.diving.gear")
local Appearance = require("games.linden.gear.appearance")
local Slots = require("games.linden.gear.slots")
local Straps = require("games.linden.gear.straps")
local pilot = require("games.linden.character.tops").procedural
local Avatar = {}
Avatar.__index = Avatar
local hairRange = 14 -- metres, where the shader has faded the last body hair
local packed = 0.3 -- share of its swing that long hair keeps between the back and a pack

-- Keep the same transition distances across outfits, cameras and shadow passes.
function Avatar.new(id)
    return setmetatable({lodId = id}, Avatar)
end

-- A fastening changes neither the fitted meshes nor the current step, grip or seat.
local function closureOnly(before, after)
    if before.coatClosure == after.coatClosure or not Finish.same(before, after) then return false end
    for _, key in ipairs(Look.fields) do
        if key ~= "coatClosure" and before[key] ~= after[key] then return false end
    end
    return true
end

-- The fabric shader reads the whole number as the print. The hem finds the shoe's heel, in metres, behind the point.
local function heelLift(parts, index)
    local hanging = index == parts.skirt or index == parts.border
    return hanging and parts.sole and parts.sole.rise or 0
end

-- The unused fourth byte of a dye holds the cloth. Zero means fully opaque and as sewn.
local function dyed(part)
    return part.color + ((part.cloth or 0) > 0 and (255 - part.cloth) * 2^24 or 0)
end

local function attach(self, i)
    local part = self.parts[i]
    local span = self.batch:add(part.mesh, part.texture, part.kind, dyed(part), part.accent or 0,
        (part.variant or 0) + heelLift(self.parts, i), part.transparent, part.near or false, part.far)
    if part.folds and part.folds[1] then self.batch:fold(i, unpack(part.folds)) end
    for _, zone in ipairs(part.zones or {}) do self.batch:zone(i, zone[1], zone[2], zone[3]) end
    return span
end

-- Only figures in reach grow their body hair, once per outfit.
local function sprout(self)
    self.shaved = true
    for i = Wardrobe.grow(self.look, self.pose, self.parts) or math.huge, #self.parts do attach(self, i) end
end

local function dress(self, player, look)
    self.ink, self.studio, look.studio = player.ink, player.studio, player.studio
    look.picking = player.region ~= nil
    local previous = self.parts
    self.pose, self.parts = Wardrobe.fit(look, self.ink)
    Photos.release(previous)
    self.batch, self.shaved = SkinBatch.new(), not BodyHair.any(look)
    local loose, width = nil, 0
    for i in ipairs(self.parts) do
        local span = attach(self, i)
        if span and i ~= self.parts.skirt and i ~= self.parts.border then
            loose = loose or {}
            loose[#loose + 1] = i
            width = math.max(width, span)
        end
    end
    local skirt = self.parts[self.parts.skirt]
    self.motion = Motion.new(self.pose, look.body, look.height, Wardrobe.collar(look), self.parts.sole, look, width,
                             skirt and skirt.mesh:short())
    local hold = self.motion.arms.gear
    hold.skirt, hold.seats = skirt and skirt.mesh:flare() or 0, self.parts.seats or {}
    self.motion.flex = Hair.flex(look) * (hold.seats.back and packed or 1)
    self.straps = {}
    for i, part in ipairs(self.parts) do self.straps[part.gear or ""] = i end
    local slot = self.parts.skirt and self.motion.skirt
    self.hem = (slot or loose) and Hem.new(self.parts.skirt, slot, look[slot], self.parts.border, loose)
    self.motion.lapRest = slot and Hem.armRest(look, self.motion) or self.parts.lapRest
    self.interactions = Interactions.new(self.pose, look)
    self.ragdoll, self.rest = Ragdoll.new(self.pose, look), Rest.new()
end

-- Start CPU work as soon as the network look arrives, before terrain streaming and GPU submission.
if pilot then
    local Outfit = require("games.linden.character.outfit")
    Avatar.warm = Wardrobe.warm

    function Avatar:release(time)
        Photos.release(self.parts, time)
    end

    -- Give the body image a head start so fewer faces arrive before the full outfit can be drawn.
    function Avatar.canShow(player)
        if not player.cropSkin then return true end
        Wardrobe.available(player.cropSkin, player.ink, true)
        return Wardrobe.available(player.cropSkin, player.ink)
    end

    -- Retire obsolete requests even when the last waiting player has left.
    function Avatar.trim(time)
        Photos.trim(time)
        return Surface.trim()
    end

    function Avatar.pending(player)
        return player.cropJobs ~= nil
    end

    function Avatar.prepare(player, priority)
        local code = player.state.look
        if Ranks.uniform(player.state.duty) or player.studio then
            player.cropCode, player.cropJobs, player.cropSkin = nil, nil, nil
        elseif player.cropCode ~= code then
            player.cropCode = code
            local look = Look.decode(code)
            player.cropJobs = Outfit.prepare(look, priority)
            player.cropSkin = player.cropJobs and not priority and Wardrobe.photos(look) or nil
        end
    end
end

-- Show the straps only together with their bag and let hanging bags follow the finished pose.
local function fasten(self, state, time)
    local back, hip = Slots.worn(state)
    if self.straps.strapsPack then self.batch:show(self.straps.strapsPack, back ~= nil) end
    if self.straps.strapsBelt then self.batch:show(self.straps.strapsBelt, hip ~= nil) end
    self.motion.arms.gear:follow(self.motion, time - (self.fastened or time))
    self.fastened = time
end

local function ready(jobs)
    for _, job in pairs(jobs) do
        if not job:ready() then return false end
    end
    return true
end

function Avatar:animate(player, time, actors, world, immediate, deferFit)
    local code, duty, gear = player.state.look, Ranks.uniform(player.state.duty), player.state.tank ~= nil
    local kit, straps = player.kcpd or KCPD.kit(player), Straps.needed(player.state.gear)
    local replace = self.strapped ~= straps or self.duty ~= duty or self.kit ~= kit or self.gear ~= gear or self.ink ~= player.ink or self.studio ~= player.studio
    local jobs = player.cropCode == code and player.cropJobs
    local waiting = jobs and not immediate and (deferFit or not ready(jobs)
        or player.cropSkin and not Wardrobe.available(player.cropSkin, player.ink, true))
    local applied = jobs and not waiting
    if (self.code ~= code or replace or self.provisional) and (not waiting or not self.look) then
        local look = Look.decode(code)
        if waiting then
            -- A new arrival always has a covered torso. Existing actors keep their last complete outfit.
            look.top, look.outfit, look.vest = 1, 4, 1
            look.shirtColor, look.shirtPrint = look.topColor, look.topPrint
        else
            look.cropJobs = jobs
        end
        if duty then look = require("games.linden.duty.appearance").dress(look, duty, kit) end
        if gear then Gear.fit(look) end
        look.straps = straps
        if replace or not self.coat or not closureOnly(self.look, look) then dress(self, player, look) end
        look.cropJobs = nil
        self.provisional = waiting
        self.coat = Coat.new(self.parts, look, self.coat, time)
        self.look, self.code, self.duty, self.gear, self.kit, self.strapped = look, code, duty, gear, kit, straps
    end
    if applied then player.cropJobs, player.cropSkin = nil, nil end
    Influence.advance(player, time)
    local layer = world and Levels.view(world, player.state.floor)
    Hair.forces(self.motion, player, world, time)
    Wetness.advance(player, self.motion, world, time)
    local motion = self.motion
    if self.coat then self.coat:update(self.batch, motion, time, player.state) end
    self.interactions:prepare(player, time, motion)
    local fleet = world and world.vehicles
    motion.passage = fleet and fleet.passages and fleet.passages[player.id]
    motion:apply(self.rest:actor(player), time, actors, layer)
    if self.parts.mittens then
        for side, index in pairs(self.parts.mittens) do
            self.batch:show(index, motion.arms[side].padded)
        end
    end
    if self.hem then self.hem:update(self.batch, motion, player.speed) end
    motion.ground = motion.root.ground + (player.lift or player.state.lift or 0)
    self.interactions:apply(player, time, motion, layer)
    self.rest:apply(player, time, motion, layer)
    Swim.apply(motion, player, time, world)
    motion.vehicle = nil
    if fleet and (player.state.car or motion.passage) then fleet:pose(player, motion) end
    self.ragdoll:apply(player, time, motion, layer)
    fasten(self, player.state, time)
    if actors then player.eyeY, player.earY = motion.eyeY, motion.ground + motion.eyeY end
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

function Avatar:draw(renderer, player, time, distance, owner)
    local motion = self.motion
    local height = motion.ground + motion.offset
    -- Allow for outstretched limbs, long hair and held props even at the edge of a shadow cascade.
    if distance and not self.ragdoll.rig
        and not renderer:visible(motion.x, height + 0.9, motion.z, 3.0 * motion.scale) then return end
    if not self.shaved and (not distance or distance < hairRange) then sprout(self) end
    renderer:pose(self.pose, motion.x, height, motion.z, motion.yaw,
                  motion.blink, motion.jaw, motion.smile, motion.brow, motion.scale,
                  player.wetness and player.wetness.amount or 0, owner)
    self.batch:draw(renderer, not distance or distance < 7, pilot and distance or nil, self.lodId, self.referenceLod)
    if not self.studio then Accessories.draw(renderer, self.pose, self.look, distance) end
    if Gear.worn(player.state) then Gear.draw(renderer, self.pose, self.look, distance, player.state.depth) end
    prop(renderer, self.pose, motion.hold)
    motion.arms.armed:draw(renderer)
    if player.state.gear then Appearance.wear(renderer, self.pose, motion, self.look, player.state, distance) end
end

-- Transform the same heel and toe points as the gait solver, including the stride and seat pose.
function Avatar:contacts(renderer, eye)
    local motion, pose = self.motion, self.pose
    if motion.swimming then return end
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
