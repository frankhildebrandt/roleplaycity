-- Cuffs and the electronic ankle monitor as both ends of the connection know them. `state.cuffs` is 1 with the hands in
-- front and 2 with the hands behind the back. `state.monitor` is 1 inside of the permitted area and 2 outside of it.
local Restraint = {walk = 3.25, radii = {25, 50, 100, 250, 500, 1000, 2500}}

-- One number for the replicated state, or nothing for a free person.
function Restraint.encode(state)
    local code = (state.cuffs or 0) + 3 * (state.monitor or 0)
    return code > 0 and code or nil
end

function Restraint.read(state, code)
    if code < 1 or code > 8 then return false end
    state.cuffs = code % 3 > 0 and code % 3 or nil
    state.monitor = code >= 3 and math.floor(code / 3) or nil
    return true
end

-- The place of a radius in the list above, or nothing for any other number.
function Restraint.step(radius)
    for i, value in ipairs(Restraint.radii) do if value == radius then return i end end
end

-- A monitor only watches. Nobody walks slower with it.
function Restraint.speed(state)
    return state.cuffs and Restraint.walk or 7.6
end

-- What cuffed hands still do. Everything else needs at least one of them free.
local cuffed = {voice = true, cancel = true, fall = true, use = true, ride = true}
local changes = {walk = true, seat = true, pose = true, lift = true}
local moving = {open = true, close = true}
local seated = {sit = true, stand = true, rest = true, pick = true}

-- Whether the cuffs leave room for the action of a key.
function Restraint.allows(state, action)
    if not state.cuffs then return true end
    return cuffed[action] or changes[action:match("^(%l+):")] or false
end

-- The same for what the key does in this very place. Hands in front still push a door handle. Behind the back that takes
-- a while, so it only works without the police around. Otherwise a closed door would hold somebody for good.
function Restraint.reaches(state, verb, guarded)
    if not state.cuffs then return true end
    return seated[verb] or moving[verb] and (state.cuffs == 1 or not guarded) or false
end

return Restraint
