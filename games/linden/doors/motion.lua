local Collision = require("engine.world.collision")
local Breach = require("games.linden.doors.breach")
local Leaf = require("games.linden.doors.leaf")
local Motion = {opening = 0.32, closing = 0.68}

-- Instances share the layout. Animation progress and physical poses belong to a single world.
function Motion.state(world, door)
    world.doorState = world.doorState or {}
    local state = world.doorState[door.id]
    if not state then
        state = {phase = 0}
        world.doorState[door.id] = state
    end
    return state
end

local function occupied(door, pose, players, radius)
    for _, player in pairs(players) do
        if not player.flight and (player.state.floor or 0) == (door.floor or 0)
            and Collision.overlaps(pose, player.x, player.z, radius) then return true end
    end
end

-- Check both panels before moving either one. A blocked closer can reverse from its current angle. The leaf of a broken
-- door waits for the way to be free.
function Motion.advance(world, door, dt, players, radius)
    local state = Motion.state(world, door)
    local opening = world.open[door.id]
    local phase = opening and 1 or Breach.gap(world, door)
    world.poses = world.poses or {}
    local previous = world.poses[door.leaves[1].box]
    if players and not previous and not opening and phase == 0 and (door.quay or door.travel) then return true end
    if dt and (players or previous) then
        if opening then phase = math.min(1, state.phase + dt / Motion.opening)
        elseif phase > state.phase then phase = math.min(phase, state.phase + dt / Motion.opening)
        else phase = math.max(phase, state.phase - dt / Motion.closing) end
    end
    if phase ~= state.phase or not previous then
        local amount = phase * phase * (3 - 2 * phase)
        for i, leaf in ipairs(door.leaves) do
            local check = state[i] or setmetatable({}, {__index = leaf.box})
            state[i] = Leaf.pose(leaf, amount, check)
            if players and phase ~= state.phase and occupied(door, check, players, radius) then
                return not opening and phase > state.phase
            end
        end
        for i, leaf in ipairs(door.leaves) do
            state[i], world.poses[leaf.box] = world.poses[leaf.box], state[i]
        end
        state.phase = phase
    end
    if not players then
        for _, leaf in ipairs(door.leaves) do
            if leaf.object then Leaf.display(leaf, world.poses[leaf.box]) end
        end
    end
    return true
end

-- Put a door that nobody has moved yet into its closed position, so that it swings open from there.
function Motion.shut(world, door)
    world.poses = world.poses or {}
    Motion.state(world, door).phase = 0
    for _, leaf in ipairs(door.leaves) do world.poses[leaf.box] = Leaf.pose(leaf, 0, setmetatable({}, {__index = leaf.box})) end
end

-- An untimed model preview uses the threshold's immediate open/closed collision.
function Motion.preview(world, doors)
    for _, door in ipairs(doors or {}) do
        local leaf = door.leaves[1]
        Leaf.display(leaf, Leaf.pose(leaf, world.open[door.id] and 1 or 0, {}))
        if world.poses then world.poses[leaf.box] = nil end
    end
end

-- A first snapshot starts at the authoritative position without an entrance animation.
function Motion.display(world, time)
    local dt = time and world.doorTime and time - world.doorTime
    world.doorTime = time
    if not time then
        Motion.preview(world, world.objects.slidingDoors)
        Motion.preview(world, world.objects.polizeiDoors)
        Motion.preview(world, world.objects.motelDoors)
        return
    end
    if dt and dt < 0 then dt = nil end
    for _, door in ipairs(world.objects.klintDoors or {}) do Motion.advance(world, door, dt) end
    for _, door in pairs(world.objects.entrances or {}) do Motion.advance(world, door, dt) end
    for _, door in ipairs(world.objects.slidingDoors or {}) do Motion.advance(world, door, dt) end
    for _, door in ipairs(world.objects.polizeiDoors or {}) do Motion.advance(world, door, dt) end
    for _, door in ipairs(world.objects.motelDoors or {}) do Motion.advance(world, door, dt) end
end

return Motion
