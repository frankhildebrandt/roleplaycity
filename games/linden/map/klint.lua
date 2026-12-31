local Plan = require("games.linden.island.atlas").klint
local Stations = require("games.linden.island.stations")
local Oldtown = require("games.linden.klint.oldtown")
local Infill = require("games.linden.klint.infill")
local Lane = require("games.linden.klint.expressway.auxiliary")
local Width = require("games.linden.klint.expressway.width")
local avenue = require("games.linden.klint.lanes.profile").road
local Belt = require("games.linden.klint.expressway.belt")
local Feeds = require("games.linden.klint.expressway.feeds")
local Clover = require("games.linden.klint.expressway.clover")
local Shipyard = require("games.linden.klint.shipyard")
local Access = require("games.linden.klint.transit.access")
local walk = require("games.linden.klint.breakers.grade").path
local Style = require("games.linden.map.style")
local inlets = require("games.linden.map.inlets")
local road = 0xe7d9bb
local fill = {
    quay = 0x7d8f93, loft = 0x9e7664, tenement = 0x836459, mill = 0x5d6c70,
    estate = 0x787777, finance = 0x526576, luxury = 0x968d78, residential = 0xb5ab93,
}

local function streets(l)
    local s = l.scale
    for _, block in ipairs(Plan.blocks) do
        local kerb = avenue+1
        overlay.rect(l.ox+(block.left-kerb)*s, l.oy+(block.top-kerb)*s,
            (block.right-block.left+2*kerb)*s, (block.bottom-block.top+2*kerb)*s, 2*s, road)
        for x = block.left, block.right-96, 96 do
            for z = block.top, block.bottom-96, 96 do
                local _, style = Plan.district(x+48, z+48)
                local left, top = l.ox + x*s, l.oy + z*s
                if fill[style] then
                    local side = (96-2*kerb)*s
                    overlay.rect(left+kerb*s, top+kerb*s, side, side, 3*s, fill[style])
                    if l.zoom > 1.5 then
                        overlay.rect(left+12*s, top+12*s, 72*s, 72*s, 0, 0x360b252f)
                        overlay.rect(left+12*s, top+46*s, 72*s, 4*s, 0, fill[style])
                    end
                end
            end
        end
    end
end

-- A line of the right thickness is the rotated footprint of a roof.
local function roofs(l,houses)
    for _, b in ipairs(houses) do
        local x, y = l:point(b)
        local span = (b.rx+b.rz)*l.scale
        if x+span > 0 and x-span < l.stage and y+span > 0 and y-span < l.bottom then
            local w, d = b.w*l.scale/2, b.d*l.scale
            local u, v = w*b.cos, -w*b.sin
            if l.zoom >= 2 then overlay.line(x-u+1, y-v+1, x+u+1, y+v+1, d, 0x65333834) end
            overlay.line(x-u, y-v, x+u, y+v, d, fill[b.style] or 0x756f61)
        end
    end
end

local function lanes(l, width, color)
    for _, lane in ipairs(Plan.lanes) do
        local x, y = l:point(lane.points[1])
        for i = 2, #lane.points do
            local u, v = l:point(lane.points[i])
            overlay.line(x, y, u, v, width, color)
            if i < #lane.points then overlay.circle(u, v, width/2, color) end
            x, y = u, v
        end
    end
end

local function park(l)
    local x, y, s = l.ox + 408*l.scale, l.oy + 11976*l.scale, l.scale
    overlay.rect(x-88*s, y-184*s, 176*s, 368*s, 5*s, 0x447355)
    overlay.line(x, y-184*s, x, y+184*s, 8*s, 0xc2c29c)
    for i = -1, 1 do
        local v = y + i*96*s
        overlay.line(x-88*s, v, x+88*s, v, 5*s, 0xc2c29c)
    end
    overlay.circle(x, y-96*s, 42*s, 0xc2c29c)
    overlay.circle(x, y-96*s, 38*s, 0x2a5b6d)
end

local function span(x, y, u, v, width)
    overlay.line(x, y, u, v, width+2, Style.ink)
    overlay.line(x, y, u, v, width, Style.gold)
end

local function elevated(l)
    local s,w = l.scale, math.max(3,2*Lane.edge*l.scale)
    local function line(x,z,u,v,width,color)
        overlay.line(l.ox+x*s,l.oy+z*s,l.ox+u*s,l.oy+v*s,width,color)
    end
    for pass = 1,2 do
        local color = pass == 1 and Style.ink or 0xdd854c
        local width = pass == 1 and w+2 or w
        line(24,12168-Lane.loop,24,12576,width,color)
        for z=12264,12351,4 do
            line(24,z,24,z+4,width+2*s*Lane.spur(z+2),color)
        end
        for _, module in ipairs({Feeds,Clover}) do
            for _, path in ipairs(module.paths) do
                for i=2,#path do
                    local a,b = path[i-1],path[i]
                    line(a.x,a.z,b.x,b.z,width*Width.half/Lane.edge,color)
                end
            end
        end
        for _,p in ipairs(Belt.spans) do
            local u,v = p.length*p.c/2,-p.length*p.s/2
            local extra = ((p.from or 0)+(p.finish or 0))/2
            local shift = p.open=="both" and 0 or (p.open or 0)*extra/2
            local x,z = p.x+p.s*shift,p.z+p.c*shift
            line(x-u,z-v,x+u,z+v,width+s*extra*(p.open=="both" and 2 or 1),color)
        end
    end
end

local function airport(l)
    local s = l.scale
    local function area(x,z,w,d,color)
        overlay.rect(l.ox+x*s,l.oy+z*s,w*s,d*s,0,color)
    end
    area(-370,13056,602,264,0x6a765f)
    area(-108,13104,304,74,0x969892)
    area(-312,13178,484,14,0xa9a498)
    for _,x in ipairs({-312,158}) do area(x,13192,14,48,0xa9a498) end
    area(-340,13240,540,30,0x41494b)
    for x=-324,185,32 do area(x,13253,16,4,0xd3cdbf) end
    area(-354,13060,246,105,0x969892)
    area(-301,13066,64,32,0x604843)
    area(-227,13068,56,32,0x48494a)
    area(-157,13067,40,24,0x48494a)
    area(-354,13129,246,10,0x55595a)
    area(155,13060,67,44,0x969892)
    area(167,13065,40,20,0x554240)
    area(61.5,13020,45,16,0x55595a)
    for _,r in ipairs(Access) do
        overlay.line(l.ox+r[1]*s,l.oy+r[2]*s,l.ox+r[3]*s,l.oy+r[4]*s,math.max(1.7,10*s),road)
    end
    area(48,13056,72,48,0x384854)
    area(-76,13066,58,38,0x384854)
    area(-8,13074,22,30,0x384854)
end

return function(l)
    inlets(l)
    airport(l)
    streets(l)
    local function pad(x,z,w,d,color)
        overlay.rect(l.ox+x*l.scale,l.oy+z*l.scale,w*l.scale,d*l.scale,0,color)
    end
    pad(226,11986,76,76,0x55595a)
    for x=248,280,16 do pad(x-4,12005,8,38,0xc1aa72) end
    pad(994,12082,76,76,0x55595a)
    pad(996,12096,23,48,0x783c30)
    pad(1051,12094,15,23,0x918672)
    if l.zoom>=2 then
        for _,p in ipairs(Stations.klint) do
            if p.office then
                pad(p.x-18,p.z-14,36,25,0x7d8480)
                for s=-1,1,2 do pad(p.x+s*12.5-4.5,p.z+11,9,5,road) end
                pad(p.x-6.2,p.z-8.7,12.4,12.6,0x037879)
                pad(p.office.x-5.65,p.office.z,11.3,5,0x174756)
            end
        end
    end
    roofs(l,Oldtown.houses)
    roofs(l,Infill.houses)
    for _, lot in ipairs(Shipyard.lots) do
        local x,y = l:point(lot)
        local w,d = lot.w*l.scale,lot.d*l.scale
        overlay.rect(x-w/2,y-d/2,w,d,0,fill.mill)
    end
    if l.zoom >= 2 then lanes(l, 10*l.scale+2, 0x675e51) end
    lanes(l, math.max(1.7, 10*l.scale), road)
    for i=2,#walk do
        local x,y = l:point(walk[i-1])
        local u,v = l:point(walk[i])
        overlay.line(x,y,u,v,math.max(1,3.4*l.scale),road)
    end
    park(l)
    local width = math.max(3, 2*avenue*l.scale)
    for _, bridge in ipairs(Plan.bridges) do
        local x, y = l:point(bridge)
        span(x-96*l.scale, y, x+96*l.scale, y, width)
    end
    width = math.max(3, 12*l.scale)
    for _, link in ipairs(Plan.links) do
        local x, y = l:point(link.a)
        local u, v = l:point(link.b)
        span(x, y, u, v, width)
    end
    elevated(l)
end
