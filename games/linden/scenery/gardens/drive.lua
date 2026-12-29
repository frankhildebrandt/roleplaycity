local Garages = require("games.linden.island.gardens.garages")
local M = require("games.linden.scenery.materials")
local pitch, depth = Garages.pitch, Garages.depth
local chalk = M.chalk + 0xd7cfaf
local granite = M.concrete + 0x918b7c
local aprons = {brick = M.pavers+0xa28b78, render = M.flags+0xb7ae9c, timber = M.gravel+0xb3a68e}

local function ground(mesh, site, x, z, y)
    local u, v = site:point(x,z)
    return mesh:point(u,v,y)
end

-- Sample both sides of each strip on the natural grade. The far edge follows the road independently.
local function strip(mesh, site, x, width, from, to, color, lift)
    local step = mesh.detail == 2 and 1.15 or 0.48
    local nx = site.flat and (to or site.row.kerb) and 1 or math.ceil(width/step)
    local endZ = to or site:edge(x)
    local nz = site.flat and 1 or math.ceil((endZ-from)/step)
    local last
    for i = 0, nx do
        local u = x + width*(i/nx-0.5)
        local limit = to or site:edge(u)
        local points = {}
        for j = 0, nz do
            local v = from + (limit-from)*j/nz
            points[j] = ground(mesh, site, u,v, lift or 0.014)
            if last and j > 0 then
                mesh:face(last[j-1],last[j],points[j],points[j-1],color)
            end
        end
        last = points
    end
end

-- Give oil marks a broken edge and a darker core. Small droplets cling to the rough slab.
local function stain(mesh, site, x, z, r, seed)
    local center = ground(mesh, site, x,z,0.029)
    local last
    for i = 0, 10 do
        local a = i * math.pi/5
        local radius = r * (0.77 + 0.24*math.sin(seed + (i%10)*4.7))
        local point = ground(mesh, site, x+radius*math.cos(a),z+radius*math.sin(a)*0.81,0.028)
        if last then mesh:face(last,center,center,point,M.wear + 0x605a50) end
        last = point
    end
end

local function exterior(mesh, site, x, space, seed)
    local row = site.row
    local finish = aprons[row.style]
    if row.style == "timber" and not row.kerb then
        strip(mesh, site, x, pitch, 0,0.81, finish)
        for side = -1, 1, 2 do
            strip(mesh, site, x+side*0.84, 0.85, 0.81,nil, finish)
        end
        return
    end
    local field = #row.bays == 1 and 3.58 or pitch
    strip(mesh, site, x, field, 0,nil, finish)
    if mesh.detail == 2 then return end
    for side = -1, 1, 2 do
        if field < pitch then strip(mesh, site, x+side*1.86, 0.14, 0,nil,granite) end
        if space then strip(mesh, site, x+side*1.68, 0.082, -5.9,-0.28,chalk,0.032) end
        if mesh.detail == 0 and seed%5 ~= 0 then
            local worn = finish - (seed%2 == 0 and 0x121312 or 0x0d0e0e)
            local length = site:edge(x)*(0.48+0.17*math.sin(5*seed+side*0.61))
            strip(mesh, site, x+side*0.81, 0.24, 0.11,length,worn,0.03)
        end
    end
    if space then strip(mesh, site, x, 3.36, -5.93,-5.85,chalk,0.032) end
end

return function(mesh, site)
    for i, bay in ipairs(site.row.bays) do
        local x, seed = (i-1)*pitch, site.seed+i
        local space = bay == "space"
        strip(mesh, site, x, pitch, -depth,0, space and granite or M.concrete+0x9b988d)
        exterior(mesh, site, x, space, seed)
        if mesh.detail == 0 and bay ~= "shut" then
            if seed%4 ~= 0 then
                local offset = x+0.43*math.sin(seed)
                local z = -4.37+0.29*math.cos(seed)
                stain(mesh, site, offset,z,0.13+0.085*(seed%4),seed)
                stain(mesh, site, offset+0.29,z+0.19,0.13,seed+7)
                stain(mesh, site, offset+0.07,z+0.52,0.059,seed+9)
            end
            if not space then
                strip(mesh, site, x, 3.86, -0.07,0.09,0x596361,0.029)
                for j = -19, 19 do
                    strip(mesh, site, x+j*0.096, 0.045, -0.046,0.07,0x293533,0.033)
                end
            end
        end
    end
end
