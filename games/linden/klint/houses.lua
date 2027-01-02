local Addresses = require("games.linden.klint.houses.addresses")
local Retail = require("games.linden.klint.houses.retail")
local Kit = require("games.linden.scenery.buildings.kit")
local Frame = require("games.linden.scenery.buildings.coastline.frame")
local Wall = require("games.linden.scenery.buildings.wall")
local M = require("games.linden.scenery.materials")
local Shops = require("games.linden.klint.houses.shops")
local windows = require("games.linden.klint.houses.windows")
local tower = require("games.linden.klint.houses.towers")
local roof = require("games.linden.klint.houses.roofs")
local street = require("games.linden.klint.houses.street")
local Gilt = require("games.linden.klint.houses.gilt.design")
local Ground = require("games.linden.klint.houses.gilt.ground")
local Houses = {shops = Shops.list, label = Shops.label}

local stone, brick, granite = M.exterior(M.concrete), M.exterior(M.brick), M.concrete
local finishes = {
    finance = {granite+0x9b9586, granite+0x51575a, granite+0xb6ab95, granite+0x42494d, granite+0x717777},
}
local Masonry = require("games.linden.klint.houses.masonry")
local Walls = require("games.linden.klint.houses.front.walls")
local slate = M.iron+0x303638

-- Only the horizon replaces the street front by a row of windows. The side keeps its small barred ones.
-- Front and sides bring their own paint and band, the front its recessed entrances too.
local function ground(face, b, side, street)
    if face.kit.detail < 3 and Gilt.clad(b) and (side or face.offset < 0 or Gilt.whole(b)) then
        return Ground.wall(face, b, side)
    end
    local upper = face.color
    face.bottom, face.color = -0.5, Masonry.scheme(b).base
    if side and not b.club then Walls.side(face, b, street)
    elseif street then Walls.street(face, b) end
    if face.kit.detail > 2 then
        local w = face.half*2
        local count = side and math.floor(b.d/3.2) or math.max(3, math.floor(w/5))
        local glass = b.shop and M.lit+0x3e4e53 or M.glass+0x354047
        face:row(1.97, side and 1.65 or 2.26, count, w/count, w/count*(side and 0.64 or 0.72), glass)
    end
    face:fill(4.12)
    face.color = upper
end

-- Beside a shop front stands the limestone of Gilt Terrace, the painted iron of a loft or else the wall of the house.
local function surround(b, color)
    local scheme = Masonry.scheme(b)
    if Gilt.clad(b) then return scheme.base end
    return scheme.works and scheme.works.front.pier or color
end

-- Keep the same setbacks and parapets in the horizon mesh as on the street.
local function tier(k, b, scale, low, high, color)
    local w, d = (b.w-0.24)*scale, (b.d-0.24)*scale
    local cap = 0.39
    for s = -1, 1, 2 do
        local front = Wall.new(k, w, s*d/2, color)
        local side = Wall.new(Frame.turn(k), d, s*w/2, color)
        front.bottom, side.bottom = low, low
        if low == 0 then
            if b.club and s == 1 and k.detail < 3 then front.bottom = 4.12
            elseif b.store and s == 1 and k.detail < 3 then Retail.opening(front, surround(b, color))
            else ground(front, b, false, s == 1 and not b.club) end
            ground(side, b, true, s == b.flank)
        end
        windows(front, b, low == 0 and 4.12 or low, high-cap)
        windows(side, b, low == 0 and 4.12 or low, high-cap, true)
    end
    k:box(0, high-cap/2, 0, w+0.22, cap, d+0.22, slate)
end

function Houses.color(b)
    local scheme = Masonry.scheme(b)
    return scheme.wall or Masonry.finish(b, scheme.walls or finishes[b.style])
end

-- A course closes the ground floor. In a club it only runs around the walls, so a hall can reach through it.
local function course(k, b)
    local trim = Masonry.scheme(b).trim
    if not b.club then return k:box(0, 4.02, 0, b.w, 0.26, b.d, trim) end
    for s = -1, 1, 2 do
        k:box(0, 4.02, s*(b.d/2-0.1), b.w, 0.26, 0.2, trim)
        k:box(s*(b.w/2-0.1), 4.02, 0, 0.2, 0.26, b.d-0.4, trim)
    end
end

function Houses.draw(g, b, detail)
    local k = Kit.new(g, b, detail)
    local first = g:vertexCount()
    local color = Houses.color(b)
    if b.style == "finance" then
        tower(k, b, color, tier)
    else
        tier(k, b, 1, 0, b.h, color)
        roof(k, b, color)
    end
    if detail < 3 then
        course(k, b)
        if Gilt.whole(b) then Ground.draw(k, b)
        elseif not b.club then street(k, b) end
        if b.frontage then Addresses.draw(k,b) end
        g:wallUV(first, b.x, b.y, b.z, b.w, b.d)
    end
end

return Houses
