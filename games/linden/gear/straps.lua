-- Lays the straps of worn bags over the finished clothes and finds out where the bags come to rest.
local Fabrics = require("games.linden.character.fabrics")
local Straps = {}
local bodies, rigs = {"male", "female"}, {}
local shoulder, belt = {1.454, 1.354}, {1.002, 0.907}
local webbing, leather = 0x2c3332, 0x6f4b25
local suede, hide = 304, 301
local low, top = 0.455, 0.46
local sink, hollow = 0.018, 0.016

local function library(body)
    rigs[body] = rigs[body] or Rig.new("assets/characters/gear-" .. bodies[body] .. ".glb")
    return rigs[body]
end

-- Name the straps a figure needs for the things it owns. The look keeps the result until the next fitting.
function Straps.needed(gear)
    return gear and (gear.back and "b" or "") .. (gear.hip and "h" or "") or ""
end

-- Rest the back panel on the shoulder blades and the small of the back. The bind pose spreads both arms. As they come
-- down, the cloth over the shoulder blades moves forward by "sink" and the lower back hollows by "hollow".
local function back(bed, body)
    local floor = shoulder[body] - low
    local function out(from, to) return bed:reach(0, 1, floor + from, floor + to, 0.11) end
    local upper, lower = out(0.27, top - 0.03) - sink, out(0.02, 0.20) - sink - hollow
    local pitch = math.max(-0.10, math.min(0.20, math.atan((upper - lower) / 0.24)))
    return {0, floor, math.max(upper - 0.35 * math.tan(pitch), lower - 0.11 * math.tan(pitch)) + 0.006, pitch = pitch}
end

-- Hang the holster on the belt behind the seam of the right leg, clear of the widest cloth below it.
local function hip(bed, body)
    local y = belt[body]
    local upper, lower = bed:reach(1, 0, y - 0.03, y + 0.03, 0.05), bed:reach(1, 0, y - 0.13, y - 0.04, 0.05)
    return {math.max(upper, lower - 0.02) + 0.028, y, 0.012, cant = math.max(0, math.min(0.35, (lower - upper) / 0.12))}
end

local function strap(add, look, name, color, finish, keys)
    local part = add(name, Fabrics.texture, 18, color, keys, library(look.body))
    part.accent, part.variant, part.gear = 0x8f9492, finish, name
end

function Straps.fit(look, add, parts, targets)
    local needs = look.straps
    if (needs or "") == "" then return end
    local bed, below = StrapBed.new(look.body, true), {}
    for i = 2, #parts do
        bed:add(parts[i].mesh)
        below[#below + 1] = parts[i].key
    end
    local keys = table.concat(below, "|")
    targets.strapBed = bed
    parts.seats = {}
    if needs:find("b") then
        strap(add, look, "strapsPack", webbing, suede, keys)
        parts.seats.back = back(bed, look.body)
    end
    if needs:find("h") then
        strap(add, look, "strapsBelt", leather, hide, keys)
        parts.seats.hip = hip(bed, look.body)
    end
    targets.strapBed = nil
end

return Straps
