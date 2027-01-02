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
local Payphones = require("games.linden.payphone.sites")
local Interactions = require("games.linden.character.interactions")
local Tend = require("games.linden.aid.tend")
local Ragdoll = require("games.linden.character.ragdoll")
local Rest = require("games.linden.rest.pose")
local Influence = require("games.linden.influence")
local Wetness = require("games.linden.character.wetness")
local Swim = require("games.linden.diving.pose")
local Gear = require("games.linden.diving.gear")
local Appearance = require("games.linden.gear.appearance")
local Slots = require("games.linden.gear.slots")
local Straps = require("games.linden.gear.straps")
local push = require("games.linden.aid.litter.grip")
local Bandage = require("games.linden.aid.bandage")
local pilot = require("games.linden.character.tops").procedural
local Fitting = require("games.linden.character.fitting")
local Outfit = require("games.linden.character.outfit")
local Underwear = require("games.linden.character.underwear")
local Avatar = {}
Avatar.__index = Avatar
local hairRange = 14 -- metres, where the shader has faded the last body hair
local packed = 0.3 -- share of its swing that long hair keeps between the back and a pack

-- Keep the same transition distances across outfits, cameras and shadow passes.
function Avatar.new(id)
    return setmetatable({lodId = id, want = {dressed = false}}, Avatar)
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

-- Only figures in reach grow their body hair, once per outfit. The shader has just faded it in there, so a patient figure
-- can let it grow over a few frames.
local function sprout(self)
    if self.patient then
        self.growth = self.growth or Fitting.growth(self.look, self.pose, self.parts)
        if not self.growth:step(self.time) then return end
        self.growth = nil
    else
        Wardrobe.grow(self.look, self.pose, self.parts)
    end
    self.shaved = true
    for i, part in ipairs(self.parts) do
        if part.kind == 19 then attach(self, i) end
    end
end

-- Start a figure in a new body or in clothes that move differently. "width" is that of a loose hem.
local function embody(self, look, pose, loose, width)
    self.pose = pose
    local skirt = self.parts[self.parts.skirt]
    self.motion = Motion.new(pose, look.body, look.height, Wardrobe.collar(look), self.parts.sole, look, width,
                             skirt and skirt.mesh:short())
    local slot = self.parts.skirt and self.motion.skirt
    self.hem = (slot or loose) and Hem.new(self.parts.skirt, slot, look[slot], self.parts.border, loose)
    self.motion.lapRest = slot and Hem.armRest(look, self.motion) or self.parts.lapRest
    self.interactions, self.tend = Interactions.new(pose, look), Tend.new(pose)
    self.ragdoll, self.rest = Ragdoll.new(pose, look), Rest.new()
end

-- Put on the finished clothes. Bags change neither the body nor the cut, so with "bagged" the figure keeps its stride
-- and its grown body hair.
local function dress(self, fitting, bagged)
    local look, parts = fitting.look, fitting.parts
    for _, part in ipairs(bagged and self.parts or {}) do
        if part.kind == 19 then parts[#parts + 1] = part end
    end
    Photos.release(self.parts)
    self.parts, self.batch = parts, SkinBatch.new()
    self.bandage = look.dressed and Bandage.wrap(fitting.pose, parts) or nil
    self.shaved, self.growth = bagged and self.shaved or fitting.hairy or not BodyHair.any(look), nil
    local loose, width = nil, 0
    for i in ipairs(parts) do
        local span = attach(self, i)
        if span and i ~= parts.skirt and i ~= parts.border then
            loose = loose or {}
            loose[#loose + 1] = i
            width = math.max(width, span)
        end
    end
    if not bagged then embody(self, look, fitting.pose, loose, width) end
    local hold, skirt = self.motion.arms.gear, parts[parts.skirt]
    hold.skirt, hold.seats = skirt and skirt.mesh:flare() or 0, parts.seats or {}
    self.motion.flex = Hair.flex(look) * (hold.seats.back and packed or 1)
    self.straps = {}
    for i, part in ipairs(parts) do self.straps[part.gear or ""] = i end
end

-- Stop fitting clothes that the figure no longer needs.
local function abandon(self)
    if self.fitting then self.fitting:drop() end
    self.fitting = nil
end

-- Start CPU work as soon as the network look arrives, before terrain streaming and GPU submission.
if pilot then
    function Avatar.warm(loading)
        Wardrobe.warm(loading)
        Appearance.warm()
    end

    function Avatar:release(time)
        abandon(self)
        Photos.release(self.parts, time)
    end

    -- Retire obsolete requests even when the last waiting player has left.
    function Avatar.trim(time)
        Photos.trim(time)
        return Surface.trim()
    end

    function Avatar.prepare(player, priority)
        local code = player.state.look
        if Ranks.uniform(player.state.duty) or player.studio then
            player.cropCode, player.cropJobs = nil, nil
        elseif player.cropCode ~= code then
            player.cropCode = code
            player.cropJobs = Outfit.prepare(Look.decode(code), priority)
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

-- Everything besides the bags that decides about the clothes of a figure.
local reasons = {"code", "duty", "kit", "gear", "ink", "studio", "dressed", "bare"}

local function same(want, worn, except)
    for _, key in ipairs(reasons) do
        if key ~= except and want[key] ~= worn[key] then return false end
    end
    return true
end

local function note(worn, want, straps)
    for _, key in ipairs(reasons) do worn[key] = want[key] end
    worn.strapped = straps
end

local function resolve(player, want, straps, covered)
    local look = Look.decode(want.code)
    if covered then
        -- A new arrival always has a covered torso. Existing actors keep their last complete outfit.
        look.top, look.outfit, look.vest = 1, 4, 1
        look.shirtColor, look.shirtPrint = look.topColor, look.topPrint
    end
    if want.duty then look = require("games.linden.duty.appearance").dress(look, want.duty, want.kit) end
    if want.gear then Gear.fit(look) end
    look.straps, look.studio, look.picking, look.dressed = straps, want.studio, player.region ~= nil, want.dressed
    return look
end

-- Change the clothes at once. With a distance "afar" in metres a figure keeps its current clothes until the new ones are
-- ready, and a new arrival stays hidden.
local function change(self, player, straps, jobs, covered, time, urgent, afar)
    local want, known = self.want, self.look and not self.provisional
    local fitting = self.fitting
    if fitting and not (fitting.covered == covered and fitting.strapped == straps and same(want, fitting)) then
        abandon(self)
        fitting = nil
    end
    if not fitting then
        local look = resolve(player, want, straps, covered)
        if known and self.coat and self.strapped == straps and same(want, self, "code") and closureOnly(self.look, look) then
            self.coat, self.look = Coat.new(self.parts, look, self.coat, time), look
            return note(self, want, straps)
        end
        look.cropJobs = not covered and (jobs or afar and Outfit.prepare(look, true)) or nil
        fitting = Fitting.new(look, want.ink, (afar or hairRange) < hairRange and not (known and same(want, self)))
        fitting.covered = covered
        note(fitting, want, straps)
    end
    if afar then
        self.fitting = fitting
        if not fitting:step(time, urgent) then return end
        self.fitting = nil
    else
        fitting:finish()
        self.fitting = nil
    end
    fitting.look.cropJobs = nil
    dress(self, fitting, known and same(want, self))
    self.provisional = covered
    self.coat, self.look = Coat.new(self.parts, fitting.look, self.coat, time), fitting.look
    note(self, want, straps)
end

-- "afar" is the distance in metres of a figure whose clothes may take several frames. Until a new one has them it is
-- "hidden" and has no motion.
function Avatar:animate(player, time, actors, world, immediate, afar)
    local want, straps = self.want, Straps.needed(player.state.gear)
    want.code, want.duty, want.kit = player.state.look, Ranks.uniform(player.state.duty), player.kcpd or KCPD.kit(player)
    want.gear, want.ink, want.studio, want.bare = player.state.tank ~= nil, player.ink, player.studio, Underwear.bareMode
    -- A swimmer's state has no room for the bandage, so it stays as it was on the way in.
    if not player.state.depth then want.dressed = player.state.dressed == true end
    local jobs = player.cropCode == want.code and player.cropJobs
    local waiting = jobs and not immediate and not ready(jobs)
    self.patient, self.time = afar ~= nil, time
    if self.look and not self.provisional and self.strapped == straps and same(want, self) then
        abandon(self)
    elseif not waiting or not self.look then
        change(self, player, straps, jobs, waiting or nil, time, immediate, afar)
    end
    self.hidden = not self.look
    if self.hidden then return end
    if jobs and not waiting and not self.fitting then player.cropJobs = nil end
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
    self.tend:apply(player, time, motion)
    push(motion, player, world)
    motion.hold.receiver = world and player.state.device == 3 and Payphones.at(world, player) ~= nil
    self.rest:apply(player, time, motion, layer)
    Swim.apply(motion, player, time, world)
    motion.vehicle = nil
    if fleet and (player.state.car or motion.passage) then fleet:pose(player, motion) end
    motion.arms.shackled:bind(motion.arms)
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
    if self.hidden then return end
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
    if self.bandage and not self.studio then Bandage.draw(renderer, self.pose, self.bandage) end
    if Gear.worn(player.state) then Gear.draw(renderer, self.pose, self.look, distance, player.state.depth) end
    prop(renderer, self.pose, motion.hold)
    motion.arms.armed:draw(renderer)
    if player.state.gear or player.state.consume or player.state.pass then Appearance.wear(renderer, self.pose, motion, self.look, player.state, distance) end
    motion.arms.shackled:draw(renderer, motion, self.look, distance, time)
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
