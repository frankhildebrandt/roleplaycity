-- The two in the backyards as figures. They pass the time with a padlock, and somebody in cuffs gets their full attention.
local Avatar = require("games.linden.avatar")
local Locksmith = require("games.linden.police.locksmith")
local Look = require("games.linden.character.look")
local Materials = require("games.linden.scenery.materials")
local Staff = require("games.linden.klint.clubs.staff")
local Worktop = require("games.linden.klint.clubs.worktop")
local Locksmiths = Staff.crew()
local atan, exp, pi, sin = math.atan2, math.exp, math.pi, math.sin
local brass, steel = Materials.iron + 0xb98a3a, Materials.iron + 0xaab2b5
local notice = 3.2

local looks = {
    {body = 1, skin = 2, age = 3, height = 6, hair = 25, color = 7, beard = 7, beardColor = 8, brows = 5, eyes = 4, build = 7,
     glasses = 2, top = 80, topColor = 22, bottom = 14, bottomColor = 23, shoeCut = 15, shoeColor = 3, belt = 2},
    {body = 2, skin = 5, age = 2, height = 5, hair = 49, color = 1, brows = 3, eyes = 1, cheeks = 6, coat = 120, coatColor = 22,
     top = 26, topColor = 3, bottom = 31, bottomColor = 3, shoeCut = 6, shoeColor = 17, shoeAccent = 17},
}

function Locksmiths.new()
    local set = setmetatable({}, Locksmiths)
    for i, post in ipairs(Locksmith.list) do
        local look = Look.neutral()
        for field, value in pairs(looks[i]) do look[field] = value end
        local actor = {id = i, name = post.name, x = post.x, z = post.z, yaw = post.yaw, speed = 0,
                       state = {look = Look.encode(look), walk = 1, wave = 0, floor = 0}}
        set[i] = {actor = actor, post = post, avatar = Avatar.new(), offer = 0}
    end
    return set
end

-- The closest person, and somebody in cuffs before all others.
local function guest(actor, avatars)
    local nearest, cuffed, best = nil, false, notice^2
    for _, avatar in pairs(avatars or {}) do
        local other = avatar.motion
        local distance = other and other.x and (other.x - actor.x)^2 + (other.z - actor.z)^2
        local bound = distance and other.arms.shackled.cuffs ~= nil
        if distance and distance < notice^2 and (bound and not cuffed or bound == cuffed and distance < best) then
            nearest, cuffed, best = other, bound, distance
        end
    end
    return nearest, cuffed and best < Locksmith.reach^2
end

-- The left hand holds the padlock, the right one works the pick. For a guest in cuffs both reach out to the wrists.
local function hands(work, t, offer)
    local x, y, z = 0.012, 1.14 - 0.11 * offer, 0.31 + 0.16 * offer
    work:touch(work.left, "tips", 0.058, y + 0.012, z, 0.75)
    work:touch(work.right, "tips", 0.046 + 0.006 * sin(5.3 * t), y + 0.022 + 0.004 * sin(8.1 * t), z - 0.01 + 0.008 * sin(3.1 * t), 0.55)
    return x, y, z
end

function Locksmiths.perform(set, time, avatars, distance)
    local a, v = set.actor, set.avatar
    local dt = set.time and math.max(0, time - set.time) or 1
    local other, cuffed = guest(a, avatars)
    local goal = other and atan(a.x - other.x, a.z - other.z) or set.post.yaw
    a.yaw = a.yaw + ((goal - a.yaw + pi) % (2 * pi) - pi) * (1 - exp(-3.5 * dt))
    set.offer = set.offer + ((cuffed and 1 or 0) - set.offer) * (1 - exp(-4 * dt))
    v:animate(a, time, nil, nil, nil, distance)
    if v.hidden then return end
    set.work = set.work or Worktop.new(v.motion, a)
    set.lock = {hands(set.work, time + 2 * a.id, set.offer)}
    local glance = other and not cuffed and 0.5 + 0.5 * sin(0.7 * time) or 0
    set.work:pose(0.10 + 0.08 * set.offer, 0, -0.75 * (1 - glance) - 0.05)
    set.time = time
end

local padlock

local function model()
    if padlock then return padlock end
    padlock = Geometry.new()
    padlock:box(0, -0.020, 0, 0.044, 0.040, 0.020, brass)
    for side = -1, 1, 2 do padlock:tube(side * 0.014, 0, 0, side * 0.014, 0.022, 0, 0.0035, 0.0035, 8, steel) end
    padlock:tube(-0.014, 0.022, 0, 0.014, 0.022, 0, 0.0035, 0.0035, 8, steel)
    padlock:tube(0.018, -0.018, 0.010, 0.050, 0.012, 0.050, 0.0016, 0.0016, 6, steel)
    padlock:upload()
    return padlock
end

function Locksmiths.furnish(renderer, set, distance)
    if distance > 14 or set.offer > 0.5 then return end
    local a, x, y, z = set.actor, unpack(set.lock)
    local c, s = math.cos(a.yaw), sin(a.yaw)
    renderer:draw(model(), a.x + x * c - z * s, set.avatar.motion.ground + y + 0.024, a.z - x * s - z * c, a.yaw, 0, 0)
end

return Locksmiths
