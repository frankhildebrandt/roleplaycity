local Frame = require("games.linden.scenery.city.frame")
local Signals = require("games.linden.klint.signals")
local signalBase = require("games.linden.klint.signal_base")
local quayLantern = require("games.linden.scenery.city.quay_lantern")
local abs = math.abs

-- Check the flange and hatch against the original square collider, including rotated corners.
local function probe(x, z, width, ground)
    local g = {anchors = 0, bottom = math.huge}
    local function point(u, y, v, dx, dz)
        if y >= 4 then return end
        assert(abs(u-x)+(dx or 0) <= width/2 and abs(v-z)+(dz or 0) <= width/2, "Overhanging base")
        g.bottom = math.min(g.bottom, y)
    end
    function g:box(u, y, v, w, h, d, color, yaw)
        local c, s = abs(math.cos(yaw)), abs(math.sin(yaw))
        point(u, y-h/2, v, (c*w+s*d)/2, (s*w+c*d)/2)
    end
    function g:triangle(a,b,c, d,e,f, h,i,j)
        point(a,b,c)
        point(d,e,f)
        point(h,i,j)
    end
    function g:tube(a,b,c, d,e,f, r, tip, sides)
        point(a,b,c,r,r)
        point(d,e,f,tip,tip)
        if sides == 6 and r < 0.02 and b > ground then self.anchors = self.anchors+1 end
    end
    function g:joint(u, y, v, w, d, darkness, angle)
        self:box(u, y, v, w, 0, d, nil, math.rad(angle))
    end
    function g:check()
        assert(self.anchors == 4 and self.bottom < ground and self.bottom > ground-0.03)
    end
    return g
end

return function(world, town, bounds)
    local count, quay = 0, 0
    for i = math.floor(bounds.left/48), math.ceil(bounds.right/48) do
        for j = math.floor(bounds.top/48), math.ceil(bounds.bottom/48) do
            local head = Signals.at(i*48, j*48)
            if head then
                local c = world.grid:at(head.x, head.z)
                assert(c.signal == head and c.lamp.w == 0.38 and c.lamp.d == 0.38)
                local g = probe(head.x-c.x, head.z-c.z, c.lamp.w, world:height(head.x,head.z))
                local k = Frame.new(g, c, {x=head.x, y=0, z=head.z, yaw=head.yaw}, 0)
                signalBase(k, head)
                g:check()
                count = count+1
            end
        end
    end
    for c in pairs(town) do
        if c.quay then
            for side = -1, 1, 2 do
                local x, z = side*4.8, 8.6
                local g = probe(x, z, 0.36, world:height(c.x+x, c.z+z))
                quayLantern(g, x, z)
                g:check()
                quay = quay+1
            end
        end
    end
    assert(count == 112 and quay == 6)
    print(("Footings: %d signal poles and %d quay lamps seated with four anchors each"):format(count, quay))
end
