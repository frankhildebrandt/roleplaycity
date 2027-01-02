-- The board of Bulkhead Freight in the street: a roofed frame with the slips of the day, and the parcels that wait beside
-- it. The parcels and the slips say what it is for, so it carries the mark and no words.
local Board = require("games.linden.errands.board")
local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local signet = require("games.linden.klint.gateway.signet")
local maroon, mustard, iron = M.lacquer + 0x5b1f2a, M.lacquer + 0xd8a032, M.lacquer + 0x2a2c2d
local cork, paper, ink = M.planks + 0xb08a5a, 0xf3ecd9, 0x6b6358
local kraft, tape, stone = M.plaster + 0xb98f58, 0x5b1f2a, M.concrete + 0x9a9486

local slips = {{-0.52, 1.52, -3}, {-0.17, 1.47, 2}, {0.18, 1.53, -1}, {0.53, 1.48, 3}}

-- A slip with the drawing of a parcel, a few lines and a strip at the bottom to tear off.
local function slip(k, x, y, angle)
    local s = k:at(x, y, 0.062)
    Paint.face(s, 0, 0, 0, 0.27, 0.38, paper, math.rad(angle))
    Paint.face(s, 0, 0.08, 0.002, 0.13, 0.1, 0xb98f58, math.rad(angle))
    Paint.face(s, 0, 0.08, 0.003, 0.13, 0.022, tape, math.rad(angle))
    for i = 0, 2 do Paint.face(s, 0, -0.03 - i*0.035, 0.002, 0.19 - i*0.03, 0.012, ink, math.rad(angle)) end
    s:ball(0, 0.165, 0.01, 0.014, 0xd8a032)
end

local function board(k)
    for s = -1, 1, 2 do
        k:box(s*0.86, 0.06, 0, 0.3, 0.12, 0.5, stone)
        k:box(s*0.86, 1.15, 0, 0.09, 2.3, 0.09, iron)
    end
    k:bevel(0, 1.46, 0, 1.62, 0.98, 0.1, maroon, 0.02)
    k:box(0, 1.46, 0.045, 1.46, 0.6, 0.03, cork)
    k:bevel(0, 2.2, 0, 1.94, 0.44, 0.14, maroon, 0.03)
    k:box(0, 2.46, 0.06, 2.06, 0.07, 0.5, mustard)
    k:box(0, 1.02, 0.05, 1.62, 0.035, 0.03, mustard)
    if k.detail > 1 then return end
    for turn = 0, 180, 180 do signet(k:at(0, 2.2, 0, turn):at(0, 0, 0.075), 0.34) end
    for _, s in ipairs(slips) do slip(k, unpack(s)) end
end

local function carton(k, x, y, z, w, h, d, turn)
    local c = k:at(x, y + h/2, z, turn)
    c:box(0, 0, 0, w, h, d, kraft)
    if k.detail > 1 then return end
    c:box(0, 0.001, 0, w + 0.004, h + 0.004, 0.05, tape)
    Paint.face(c, -w*0.22, h*0.1, d/2 + 0.003, w*0.3, h*0.34, paper)
end

-- What goes out next, on a low trolley.
local function load(k)
    k:bevel(0, 0.16, 0, 0.92, 0.06, 0.62, iron, 0.02)
    for s = -1, 1, 2 do
        for t = -1, 1, 2 do k:tube(s*0.36 - 0.02, 0.07, t*0.22, s*0.36 + 0.02, 0.07, t*0.22, 0.07, 0.07, 10, 0x1e2021) end
        k:rod(0.44, 0.17, s*0.27, 0.5, 0.98, s*0.27, 0.016, mustard, 8)
    end
    k:rod(0.5, 0.98, -0.27, 0.5, 0.98, 0.27, 0.016, mustard, 8)
    carton(k, -0.17, 0.19, 0.02, 0.48, 0.34, 0.44, 4)
    carton(k, 0.22, 0.19, -0.03, 0.27, 0.24, 0.38, -6)
    carton(k, -0.15, 0.53, 0, 0.32, 0.22, 0.3, -9)
end

return function(site)
    local c, s = math.cos(math.rad(Board.yaw)), math.sin(math.rad(Board.yaw))
    site.part(board, Board.x, Board.z, Board.yaw)
    site.solid(Board.x, Board.z, 1.9, 0.3, 2.4, 0, Board.yaw)
    local x, z = Board.x + 1.62*c, Board.z - 1.62*s
    site.part(load, x, z, Board.yaw + 8)
    site.solid(x, z, 1, 0.66, 0.9, 0, Board.yaw + 8)
    site.light(Board.x + 0.7*s, 2.35, Board.z + 0.7*c, 4.2, 0xffdca6, 0.8)
end
