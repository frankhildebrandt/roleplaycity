if not ... then package.path = "./?/init.lua;" .. package.path end

local Frame = require("games.linden.scenery.city.frame")
local Kit = require("games.linden.scenery.buildings.kit")
local Stoop = require("games.linden.klint.oldtown.stoop")
local Sites = require("games.linden.klint.hospitality.sites")
local Venue = require("games.linden.klint.hospitality.front")
local Ireland = require("games.linden.klint.quarters.ireland")
local front = require("games.linden.klint.oldtown.front")
local Lanes = require("games.linden.klint.lanes")
local min, max, abs = math.min, math.max, math.abs
local pavement, person, gap = 0.172, 2 * require("games.linden").radius, 0.005
local Mesh = {vertexCount = function() return 0 end}
Mesh.__index = Mesh
setmetatable(Mesh, {__index = function() return function() end end})

-- Bounds run along the facade, upwards and out of the wall.
function Mesh:add(x, y, z, u, v, w)
    self[#self + 1] = {low = {x, y, z}, high = {u, v, w}}
end

function Mesh:box(x, y, z, w, h, d, _, yaw)
    local c, s = abs(math.cos(yaw or 0)), abs(math.sin(yaw or 0))
    local u, v = (w*c + d*s) / 2, (d*c + w*s) / 2
    self:add(x-u, y-h/2, z-v, x+u, y+h/2, z+v)
end

-- A disc reaches less far along its own axis, so upright posts keep their exact height.
function Mesh:tube(x, y, z, u, v, w, r, tip)
    local dx, dy, dz = u-x, v-y, w-z
    local square = dx*dx + dy*dy + dz*dz
    local a, b, c = math.sqrt(1-dx*dx/square), math.sqrt(1-dy*dy/square), math.sqrt(1-dz*dz/square)
    self:add(min(x-r*a, u-tip*a), min(y-r*b, v-tip*b), min(z-r*c, w-tip*c),
        max(x+r*a, u+tip*a), max(y+r*b, v+tip*b), max(z+r*c, w+tip*c))
end

function Mesh:oval(x, y, z, rx, ry, rz)
    self:add(x-rx, y-ry, z-rz, x+rx, y+ry, z+rz)
end

function Mesh:triangle(x, y, z, u, v, w, a, b, c)
    self:add(min(x,u,a), min(y,v,b), min(z,w,c), max(x,u,a), max(y,v,b), max(z,w,c))
end

-- Draw at the origin without the rotation of the lot, which only the pavement needs.
local function capture(b, draw)
    local g = setmetatable({}, Mesh)
    local k = Frame.new(g, {x=0, z=0}, {x=0, y=b.y or 0, z=0, yaw=0}, 0)
    k.b, k.panel = b, Kit.panel
    draw(k, b)
    return g
end

local function facade(k, b)
    local site = Sites.match(b)
    if site then return Venue.draw(k:at(0, 0, b.d/2), site) end
    front(k, b)
    local quarter = Ireland[b.address]
    if quarter then quarter(k:at(0, 0, b.d/2), b) end
end

-- The widest separation of two bounds along one axis, negative once they overlap.
local function distance(a, b)
    local best = -math.huge
    for i = 1, 3 do best = max(best, a.low[i]-b.high[i], b.low[i]-a.high[i]) end
    return best
end

-- Entrances, shutters and workshop doors rise from the ground to the canopy. The bar has a threshold plate instead.
local function isDoor(p, wall)
    local width = p.high[1] - p.low[1]
    if width < 1.4 or width > 6 or p.high[3] < wall or p.low[2] > 0.05 then return false end
    return p.high[2] > 2.9 or p.high[2] < 0.05
end

local function lift(b, u, v)
    return Lanes.lift(b.x + u*b.cos + v*b.sin, b.z - u*b.sin + v*b.cos)
end

local tight, narrow = math.huge, math.huge

local function check(b)
    local wall, doors, props = b.d/2, 0, {}
    local house = capture(b, facade)
    for _, p in ipairs(capture(b, Stoop.draw)) do
        if p.high[2] < 1.6 then props[#props + 1] = p end
    end
    assert(#props > 0, b.address)
    for _, solid in ipairs(house) do
        local door = isDoor(solid, wall)
        if door then doors = doors + 1 end
        for _, prop in ipairs(props) do
            local free = distance(prop, solid)
            assert(free >= gap, ("%s: %.0f mm between a prop and its surroundings"):format(b.address, free*1000))
            tight = min(tight, free)
            assert(not door or max(prop.low[1]-solid.high[1], solid.low[1]-prop.high[1]) > 0.1, b.address .. ": a prop blocks the door")
        end
    end
    assert(doors > 0, b.address .. ": no door found")
    for _, prop in ipairs(props) do
        for _, u in ipairs({prop.low[1], prop.high[1]}) do
            assert(abs(lift(b, u, prop.low[3]) - pavement) < 0.002, b.address .. ": a prop leaves the pavement")
            local v = prop.high[3]
            while abs(lift(b, u, v) - pavement) < 0.003 do v = v + 0.005 end
            assert(v - prop.high[3] >= person, ("%s: only %.2f m left to walk"):format(b.address, v - prop.high[3]))
            narrow = min(narrow, v - prop.high[3])
        end
    end
end

local count = 0
for _, b in ipairs(require("games.linden.klint.oldtown").houses) do
    if b.plaque then
        check(b)
        count = count + 1
    end
end
assert(count == 12)
print(("Klint · props of %d stoops clear by %.1f mm, at least %.3f m left to walk"):format(count, tight*1000, narrow))
