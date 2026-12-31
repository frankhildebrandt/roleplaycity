local Materials = require("games.linden.scenery.materials")
local Frame = require("games.linden.scenery.city.frame")
local ground = require("tests.ground_cover")
local max, min = math.max, math.min
local stem = 0x5f7f3d
local origin = {x = 0, z = 0}

-- Collect every plant with its root, its extent in the frame of the site and its flowers.
local function probe(site)
    local c, s = math.cos(site.yaw), math.sin(site.yaw)
    local g = {count = 0, planted = 0, sum = 0, along = 0, across = 0, roots = {}, grass = ground.grass, fern = ground.fern}
    local function point(x, y, z)
        x, z = x - site.x, z - site.z
        return x*c - z*s, y - site.y, x*s + z*c
    end
    function g:oval(_, _, _, _, _, _, n) self.count, self.ball = self.count + 2*n*(math.floor(n/2) - 1), true end
    function g:tube(_, y, _, _, _, _, _, tip, n)
        self.count = self.count + n*(tip > 0 and 4 or 2)
        if self.root then self.root.low = min(self.root.low, y - site.y) end
    end
    function g:box() self.count = self.count + 12 end
    function g:card() self.count = self.count + 2 end
    function g:hem() end
    function g:vertexCount() return 3*self.count end
    function g:plant(x, y, z, height, flex)
        assert(not self.root and height > 0 and flex > 0)
        x, y, z = point(x, y, z)
        self.root = {x = x, y = y, z = z, h = height, sway = 0.028*height*flex,
            low = math.huge, top = -math.huge, back = math.huge, stems = {}, petals = {}}
    end
    function g:still()
        self.roots[#self.roots + 1] = assert(self.root)
        self.root = nil
    end
    function g:triangle(ax, ay, az, bx, by, bz, cx, cy, cz, color)
        self.count = self.count + 1
        local material = color - color % 0x1000000
        local root = self.root
        assert(root or material ~= Materials.leaves,
            "Without a plant root the leaf mask stays shut and leaves turn into plates")
        if not root then return end
        self.planted = self.planted + 1
        ax, ay, az = point(ax, ay, az)
        bx, by, bz = point(bx, by, bz)
        cx, cy, cz = point(cx, cy, cz)
        self.sum = self.sum + ax + 2*ay + 3*az + 5*bx + 7*by + 11*bz + 13*cx + 17*cy + 19*cz
        root.low, root.top = min(root.low, ay, by, cy), max(root.top, ay, by, cy)
        root.back = min(root.back, az, bz, cz)
        self.along = max(self.along, math.abs(ax), math.abs(bx), math.abs(cx))
        self.across = max(self.across, math.abs(az), math.abs(bz), math.abs(cz))
        if color == stem then
            root.stems[#root.stems + 1] = {foot = max(ay, cy), x = bx, y = by, z = bz}
        elseif material == 0 and color % 0x1000000 >= 0xa00000 then
            root.petals[#root.petals + 1] = {x = (ax+bx+cx)/3, y = (ay+by+cy)/3, z = (az+bz+cz)/3, color = color}
        end
    end
    return g
end

-- Draw a model at a place and a heading that follow its seed.
return function(model, seed, detail)
    local site = {x = 7.5 + seed, y = 3.25, z = -4.25, yaw = seed % 4 * math.pi/2}
    local g = probe(site)
    model(Frame.new(g, origin, site, detail), seed)
    assert(not g.root)
    return g
end
