local quad = require("games.linden.vehicles.surfaces").quad
local Panel = {}
Panel.__index = Panel

function Panel.doors(g, spec, width, offset)
    return setmetatable({
        g = g, width = width, height = 0.12, offset = offset or 0,
        depth = spec.stripeX+0.004, y = spec.stripeY, z = spec.stripeZ,
    }, Panel)
end

function Panel.sign(g, y, z, depth, width, height)
    return setmetatable({
        g = g, width = width, height = height, offset = 0,
        depth = depth, y = y, z = z, longitudinal = true,
    }, Panel)
end

-- Normalized artwork reads left to right from either pavement or either end of the taxi.
local function point(p, side, u, v)
    local across = side*(p.offset + (u-0.5)*p.width)
    local y = p.y + (v-0.5)*p.height
    if p.longitudinal then return {across, y, p.z + side*p.depth} end
    return {side*p.depth, y, p.z-across}
end

function Panel:patch(ink, u, v, bu, bv, cu, cv, du, dv)
    for s = -1, 1, 2 do
        local a, b, c = point(self,s,u,v), point(self,s,bu,bv), point(self,s,cu,cv)
        if du then
            quad(self.g, a, b, c, point(self,s,du,dv), ink)
        else
            self.g:triangle(a[1],a[2],a[3], b[1],b[2],b[3], c[1],c[2],c[3], ink)
        end
    end
end

function Panel:bar(ink, left, bottom, right, top, slant)
    local dx = slant or 0
    self:patch(ink, left,bottom, right,bottom, right+dx,top, left+dx,top)
end

function Panel:base(ink)
    self:bar(ink, 0,0,1,1)
    self.depth = self.depth+0.0009
end

return Panel
