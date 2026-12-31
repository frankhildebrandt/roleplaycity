local Stations = require("games.linden.island.stations")
local grate = require("games.linden.scenery.stations.grate")
local Residue = require("games.linden.scenery.stations.residue")
local M = require("games.linden.scenery.materials")
local rubber = M.asphalt+0x495252
local mud, sand = M.soil+0x75593d, M.sand+0xbda577

-- Join (x, z, half-width) sections without overlapping faces at the bends.
local function strip(k, color, points)
    local x, z, w = points[1], points[2], points[3]
    for i = 4, #points, 3 do
        local u, v, r = points[i], points[i+1], points[i+2]
        if w > 0 then k:tri(x-w,0,z, u-r,0,v, x+w,0,z, color) end
        if r > 0 then k:tri(x+w,0,z, u-r,0,v, u+r,0,v, color) end
        x, z, w = u, v, r
    end
end

-- Each lane faces its approach. Two successive zero widths leave clean pavement between prints.
local function tracks(k, track, color, points)
    for wheel = -1, 1, 2 do
        strip(k:at(wheel*track,0,0),color,points)
    end
end

-- Rubber catches the painted end cap and exposes the concrete at its corner.
local function scrape(k, side)
    local function scuff(x, y, z, w, h, color)
        local u, v = side*x, side*h*0.75
        k:tri(u-w,y-v,z, u+side*w*0.2,y-h,z, u+w,y+v,z, color)
        k:tri(u-w,y-v,z, u+w,y+v,z, u+side*w*0.6,y+h,z, color)
    end
    scuff(0.42,0.095,0.003,0.176,0.024,rubber)
    scuff(0.525,0.108,0.005,0.071,0.021,M.concrete+0xb7af97)
    scuff(0.195,0.071,0.003,0.03,0.011,rubber)
end

local function salt(k, x)
    Residue.patch(k,x,0.016,0.216,0.47,0.21,M.asphalt+0x787c72,M.sand+0xc0bcab)
end

local sites = {}

function sites.fjord_nordwall(k, approach)
    local lane, _, drain = approach("fuel",-1,0.9)
    tracks(lane,0.765,rubber,{0,1.31,0.054, 0.03,1.83,0.093, 0.04,2.62,0.071, 0.18,3.51,0})
    strip(drain:at(0,0.016,0,-90),0x354240,{
        0.26,0.41,0.021, 0.39,0.56,0.013, 0.42,1.02,0.011, 0.76,1.31,0,
    })
    Residue.spill(k,-1.82,0.94,0.25)
    Residue.spill(k,-1.68,-0.79,0.13)
end

function sites.fjord_westbogen(k, approach)
    local lane, head = approach("service",1,1.18)
    tracks(lane,0.83,rubber,{
        0,1.68,0, 0,2.95,0.096, -0.07,3.8,0.11, -0.31,4.67,0.092, -0.84,5.76,0.035,
    })
    Residue.patch(head,0.27,0.015,0.25,0.4,0.24,M.gravel+0x928770,M.gravel+0x797366)
    Residue.spill(k,12.77,-0.28,0.41)
end

function sites.fjord_suedhafen(k, approach)
    local lane, head, drain = approach("service",-1,1.08)
    tracks(lane,0.91,rubber,{0,1.97,0.119, 0.016,3.19,0.143, 0.08,4.48,0.14, 0.21,5.73,0.086})
    salt(head,-0.18)
    strip(drain:at(0,0.016,0,-90),0x354240,{
        -0.27,0.42,0.024, -0.46,0.8,0.02, -0.37,1.19,0.014, -0.52,1.55,0,
    })
    Residue.spill(k,11.96,-1.48,0.48)
    Residue.spill(k,-1.92,-1.17,0.18)
end

-- The positive Z approach descends from the pass onto the level slab.
function sites.fjord_kamm(k, approach)
    local lane, head = approach("fuel",1,1.34)
    tracks(lane,0.895,mud,{
        0,2.51,0, -0.01,2.83,0.062, -0.04,3.34,0, -0.07,3.58,0,
        -0.13,3.93,0.087, -0.18,4.17,0, -0.26,4.55,0, -0.37,5.03,0.102, -0.62,5.83,0.126,
    })
    Residue.patch(head,0.01,0.015,0.42,0.64,0.41,mud,M.soil+0x73634e)
    for i = 1, 6 do
        Residue.patch(k,-0.84-0.089*i,0.019,3.55+0.34*i,0.053+i*0.014,0.073,mud)
    end
    Residue.spill(k,-1.77,-0.88,0.17)
end

function sites.fjord_forst(k, approach)
    local lane, head, drain = approach("fuel",-1,1.26)
    tracks(lane,0.84,rubber,{0.03,3.14,0, 0.14,3.88,0.097, 0.43,4.8,0.088, 0.95,5.61,0})
    Residue.needles(head,0.22,0.19,6)
    Residue.needles(drain,0.09,-0.48,4)
    Residue.spill(k,-1.78,1.12,0.19)
end

function sites.fjord_silbersee(k, approach)
    local lane, head = approach("electric",-1,0.96)
    tracks(lane,0.803,rubber,{-0.17,0.76,0, -0.11,1.05,0.08, 0.08,1.87,0.076, 0.16,2.56,0})
    Residue.needles(head,-0.24,0.2,5)
    Residue.patch(k,5.21,0.016,-1.63,0.25,0.41,M.soil+0x635e46,M.soil+0x686655)
end

function sites.fjord_oststrand(k, approach)
    local lane, head, drain = approach("electric",1,1.14)
    tracks(lane,0.754,sand,{
        0,3.07,0.026, -0.02,3.51,0.077, -0.057,4.22,0,
        -0.09,4.63,0, -0.16,5.09,0.082, -0.31,5.8,0.072,
    })
    salt(head,0.23)
    Residue.patch(drain,0.16,0.016,-0.44,0.41,0.25,sand,M.sand+0x95886e)
end

return function(k, site, cap)
    local function approach(kind, side, distance)
        local x, yaw = site.bays[kind].offset, side == 1 and 0 or 180
        local head = k:at(x-Stations.spacing/2,0,side*cap,yaw)
        local drain = head:at(0,0,distance)
        scrape(head,side)
        Residue.patch(drain,0,0.015,0,0.63,0.51,M.gravel+0x5c5950,M.asphalt+0x605f57,distance*13)
        grate(drain,side)
        return k:at(x,0.017,0,yaw), head, drain
    end
    sites[site.id](k, approach)
end
