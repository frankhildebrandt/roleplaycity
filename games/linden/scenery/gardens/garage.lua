local Garages = require("games.linden.island.gardens.garages")
local drive = require("games.linden.scenery.gardens.drive")
local Shutters = require("games.linden.scenery.gardens.shutters")
local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local C = require("games.linden.scenery.traces.palette")
local pitch, depth = Garages.pitch, Garages.depth
local walls = {
    brick = M.palette(M.salt, {0x984f3f, 0x9b563e, 0x874432}),
    render = M.palette(M.exterior(M.plaster), {0xd4c4a0, 0xc5c2ae, 0xe2d6bc}),
    timber = M.palette(M.planks, {0x834c3a, 0x576c64, 0x826345}),
}
local zinc, felt = M.iron + 0x5b6566, M.asphalt + 0x505150

-- The timber sheds have a tiled ridge and bargeboards. Both gables close against the soffit.
local function gable(k, color)
    local tiles = M.roof + 0x8e4632
    for side = -1, 1, 2 do
        local roof = k:at(side*1.16,3.257,-depth/2)
        k.g:box(roof.x,roof.y,roof.z, 2.56,0.14,depth+0.42,tiles,k.yaw,0,-0.4*side)
        local endWall = k:at(0,0, side > 0 and 0 or -depth, side > 0 and 0 or 180)
        endWall:tri(-2.2,2.782,0, 2.2,2.782,0, 0,3.68,0,color)
        if k.detail < 2 then
            for s = -1, 1, 2 do
                endWall:rod(s*2.35,2.76,0.204, 0,3.757,0.204, 0.093,C.paper)
            end
            Paint.face(endWall,0,3.08,0.012, 0.57,0.31,C.coal)
            for i = 1, 4 do Paint.face(endWall,0,2.92+i*0.068,0.017, 0.57,0.032,C.wood) end
        end
    end
    k:box(0,3.77,-depth/2, 0.19,0.16,depth+0.5,tiles)
end

local function trim(k, width, timber, color)
    for side = -1, 1, 2 do
        local panel = k:at(side*(width/2+0.1),0,-depth/2,side*90)
        panel:box(0,-0.09,0, depth,0.63,0.038,C.stone)
        if timber then
            for i = -5,5 do panel:box(i*0.623,1.336,0.018, 0.042,2.53,0.03,color-0x0b0b0b) end
        end
        local u = 2.86*side
        panel:post(u,0.074,0.079, 0.059,2.69,zinc)
        panel:box(u,2.67,0.084, 0.195,0.253,0.18,zinc)
        if k.detail == 0 then
            panel:rod(u,0.14,0.08, u,0.035,0.17,0.06,zinc)
            for j = 0,2 do panel:box(u,0.3+j*0.95,0.07, 0.151,0.048,0.152,C.coal) end
            Paint.face(panel,u-side*0.235,0.57,0.009, 0.21,0.69,color-0x10100f)
            Paint.face(panel,u-side*0.346,0.362,0.014, 0.053,0.274,0x82735d)
            Paint.face(panel,u,0.11,0.023, 0.62,0.052,0x69704e,6*side)
        end
    end
end

return function(k, site, _, mesh)
    local row = site.row
    local width = row.roofed*pitch
    local body = k:at((row.roofed-1)*pitch/2,0,0)
    local palette = walls[row.style]
    local color = palette[site.seed%#palette+1]
    local timber = row.style == "timber"
    drive(mesh,site)
    body:box(0,1.09,-depth+0.1, width+0.2,3.28,0.2,color)
    body:box(0,2.53,-0.09, width+0.2,0.28,0.18,color)
    body:box(0,2.78,-depth/2, width+0.46,0.22,depth+0.4,timber and C.oak or felt)
    if timber then
        gable(body,color)
    elseif k.detail < 2 then
        body:box(0,2.793,0.18, width+0.47,0.21,0.103,zinc)
        body:box(0,2.902,0.185, width+0.49,0.039,0.128,C.zinc)
    end
    if k.detail < 2 then trim(body,width,timber,color) end
    for i = 0, row.roofed do
        local x = (i-0.5)*pitch
        k:box(x,1.06,-depth/2+0.1, 0.2,3.22,depth-0.2,color)
        if k.detail < 2 then
            k:box(x,0.043,-0.095, 0.224,0.67,0.234,C.stone)
            if row.style == "brick" then k:box(x,2.301,-0.1, 0.26,0.136,0.248,C.paper) end
        end
        if i > 0 then Shutters.draw(k:at((i-1)*pitch,0,0),row.bays[i],site.seed+i,i,row.doors and row.doors[i]) end
    end
end
