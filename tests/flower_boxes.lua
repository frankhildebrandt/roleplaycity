if not ... then package.path = "./?/init.lua;" .. package.path end

local Materials = require("games.linden.scenery.materials")
local Frame = require("games.linden.scenery.city.frame")
local Garden = require("games.linden.scenery.city.garden")
local Planting = require("games.linden.klint.planting")
local max, min, sqrt = math.max, math.min, math.sqrt
local stem = 0x5f7f3d
local origin = {x = 0, z = 0}

-- The street box of the town and the troughs of Klint. The limits are the triangles of the boxes before geraniums.
local boxes = {
    {name = "town box", draw = Garden.box, w = 2.21, d = 0.82, earth = 0.523, top = 1.05, limits = {380, 98, 42}},
    {name = "trough", draw = Planting.trough, w = 2.46, d = 0.78, earth = 0.331, top = 0.94, limits = {338, 86, 0}},
    {name = "terminal trough", draw = Planting.trough, w = 4.2, d = 0.78, earth = 0.331, top = 0.94,
        style = "terminal", limits = {431, 106, 0}},
}
for _, style in ipairs({"quay", "finance"}) do
    boxes[#boxes + 1] = setmetatable({style = style}, {__index = boxes[2]})
end

local function long(ax, ay, az, bx, by, bz)
    return sqrt((ax-bx)^2 + (ay-by)^2 + (az-bz)^2)
end

-- Measure in the frame of the box, whichever of the four headings it has.
local function probe(site)
    local c, s = math.cos(site.yaw), math.sin(site.yaw)
    local g = {count = 0, sum = 0, along = 0, across = 0, top = 0, petals = {}, stems = {}, up = 0, leaves = 0, colors = {}}
    local function point(x, y, z)
        x, z = x - site.x, z - site.z
        return x*c - z*s, y - site.y, x*s + z*c
    end
    function g:oval() error("A blossom needs petals instead of a squashed ball") end
    function g:tube() error("Closed tubes waste hidden caps") end
    function g:box() self.count = self.count + 12 end
    function g:plant(_, y, _, h, flex)
        assert(not self.root and h > 0 and flex > 0)
        self.root = y - site.y
    end
    function g:still()
        assert(self.root)
        self.root = nil
    end
    function g:triangle(ax, ay, az, bx, by, bz, cx, cy, cz, color)
        ax, ay, az = point(ax, ay, az)
        bx, by, bz = point(bx, by, bz)
        cx, cy, cz = point(cx, cy, cz)
        self.count = self.count + 1
        self.sum = self.sum + ax + 2*ay + 3*az + 5*bx + 7*by + 11*bz + 13*cx + 17*cy + 19*cz
        local leaf = color - color % 0x1000000 == Materials.leaves
        assert(not leaf or self.root, "Without a plant root the leaf mask stays shut and leaves turn into plates")
        assert(leaf or color < 0x1000000 or not self.root, "The box itself must not sway")
        if not self.root then return end
        self.along = max(self.along, math.abs(ax), math.abs(bx), math.abs(cx))
        self.across = max(self.across, math.abs(az), math.abs(bz), math.abs(cz))
        self.top = max(self.top, ay, by, cy)
        if leaf then
            self.leaves = self.leaves + 1
        elseif color == stem then
            self.stems[#self.stems + 1] = {foot = max(ay, cy), x = bx, y = by, z = bz}
        elseif math.floor(color / 0x10000) > math.floor(color / 0x100) % 0x100 then
            local size = max(long(ax,ay,az, bx,by,bz), long(bx,by,bz, cx,cy,cz), long(cx,cy,cz, ax,ay,az))
            self.petals[#self.petals + 1] = {x = (ax+bx+cx)/3, y = (ay+by+cy)/3, z = (az+bz+cz)/3, size = size}
            self.up = self.up + (bz-az)*(cx-ax) - (bx-ax)*(cz-az)
            self.colors[color] = true
        end
    end
    return g
end

local function draw(box, seed, detail, yaw)
    local site = {x = 7.5, y = 3.25, z = -4.25, yaw = yaw}
    local g = probe(site)
    box.draw(Frame.new(g, origin, site, detail), {seed = seed, w = box.w, style = box.style})
    assert(not g.root)
    return g
end

-- Every petal belongs to a head at the end of a stem, and every stem starts below the earth.
local function checkHeads(box, g)
    assert(#g.stems >= 12 and #g.stems % 3 == 0, "Too few flower heads")
    for _, p in ipairs(g.stems) do
        assert(p.foot < box.earth, "A stem starts above the earth")
        assert(p.y > box.earth + 0.2, "A stem has to carry its head clear of the earth")
    end
    local crowd = {}
    for _, petal in ipairs(g.petals) do
        assert(petal.size < 0.17, ("%s: a petal is %.0f mm long"):format(box.name, petal.size * 1000))
        local nearest, best = nil, 0.19
        for i = 1, #g.stems, 3 do
            local p = g.stems[i]
            local distance = long(petal.x,petal.y,petal.z, p.x,p.y,p.z)
            if distance < best then nearest, best = i, distance end
        end
        assert(nearest, box.name .. ": a petal floats away from its stem")
        crowd[nearest] = (crowd[nearest] or 0) + 1
    end
    for i = 1, #g.stems, 3 do assert((crowd[i] or 0) >= 30, "A head needs several layered blossoms") end
end

for _, box in ipairs(boxes) do
    local shapes, palettes = {}, {}
    for seed = 0, 96 do
        for detail = 0, 2 do
            local g = draw(box, seed, detail, seed % 4 * math.pi/2)
            local limit = box.limits[detail + 1]
            assert(g.count <= limit, ("%s: %d triangles at level %d"):format(box.name, g.count, detail))
            if limit > 0 then
                assert(g.leaves > 0 and #g.petals > 0 and g.up > 0, "Blossoms show in every level and face the sky")
                assert(g.across <= 0.46 and g.along <= box.w/2 + 0.06 and g.top <= box.top,
                    ("%s: reaches %.3f / %.3f / %.3f"):format(box.name, g.along, g.top, g.across))
            else
                assert(g.count == 0)
            end
            if detail == 0 then
                checkHeads(box, g)
                local shape = ("%.5f"):format(g.sum)
                assert(not shapes[shape], "Two seeds share one planting")
                shapes[shape] = true
                for color in pairs(g.colors) do palettes[color] = true end
            end
        end
    end
    local tones = 0
    for _ in pairs(palettes) do tones = tones + 1 end
    assert(tones == 12)
end
print("PASS flower_boxes • 97 plantings in 5 boxes, three levels, masked leaves, rooted heads, reach and budget")
