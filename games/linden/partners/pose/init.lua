local Access = require("games.linden.partners.access")
local Catalog = require("games.linden.partners.catalog")
local Frame = require("games.linden.partners.pose.frame")
local State = require("games.linden.partners.state")
local pulse = require("games.linden.character.interactions.pose").pulse
local hands = require("games.linden.partners.pose.hands")
local hug = require("games.linden.partners.pose.hug")
local period = State.period

-- A culled avatar, a reused slot or a partial snapshot must never become the other end of a pose.
local function arrange(avatars, actor, peer, p, world)
    local q = peer and peer.state.partner
    if not q or q.lead or q.peer ~= actor.id or q.action ~= p.action or q.start ~= p.start
        or q.passed ~= p.passed or actor.tick ~= peer.tick or not actor.tick then return end
    local dx, dz = peer.x-actor.x, peer.z-actor.z
    local gap = math.sqrt(dx*dx+dz*dz)
    if gap < 0.58 or gap > Catalog.reach + 0.02 or world and not Access.clear(world, actor, peer, p.action) then return end
    local elapsed = ((actor.sampleTick or actor.tick) - p.start + period/2) % period - period/2
    local duration = Catalog.duration(p.action)
    if elapsed < 0 or elapsed >= duration then return end
    local a = Frame.new(avatars[actor.id], actor, dx/gap, dz/gap)
    local b = Frame.new(avatars[peer.id], peer, -dx/gap, -dz/gap)
    local pose = p.action == "hug" and hug or hands
    pose(a, b, elapsed/60, duration/60, gap, p)
    local center = {x = (a.m.x+b.m.x)/2, z = (a.m.z+b.m.z)/2, ground = (a.m.ground+b.m.ground)/2,
        start = p.start, weight = pulse(elapsed, 0, 46, duration-49, duration-15)}
    a.avatar.pair, b.avatar.pair = center, center
end

-- Pose each pair exactly once, after both ordinary skeletons have sampled the same network frame.
return function(avatars, actors, world)
    for _, avatar in pairs(avatars) do avatar.held, avatar.pair = nil, nil end
    for _, actor in pairs(actors) do
        local p = actor.state.partner
        if p and p.lead then arrange(avatars, actor, actors[p.peer], p, world) end
    end
end
