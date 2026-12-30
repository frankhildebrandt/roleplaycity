local Glimmer = require("games.linden.scenery.glimmer")
local Cape = require("games.linden.places.cape.world")
local Scenery = require("games.linden.scenery")

-- Count submitted primitives including end caps, and reject collapsed faces.
local function measure(site, detail)
    local g, count, peak = {}, 0, -math.huge
    function g:box(x,y,z,w,h,d)
        assert(w > 0 and h > 0 and d > 0)
        peak, count = math.max(peak,y+h/2), count+12
    end
    function g:tube(x,y,z,u,v,w,base,tip,n)
        assert(base > 0 and tip >= 0 and n >= 3 and (x-u)^2+(y-v)^2+(z-w)^2 > 1e-8)
        peak, count = math.max(peak,y,v), count+n*(tip > 0 and 4 or 2)
    end
    function g:triangle(x,y,z,u,v,w,p,q,r)
        local a,b,c,d,e,f = u-x,v-y,w-z,p-x,q-y,r-z
        assert((b*f-c*e)^2 + (c*d-a*f)^2 + (a*e-b*d)^2 > 1e-12)
        peak, count = math.max(peak,y,v,q), count+1
    end
    function g:vertexCount() return 0 end
    function g:flag() end
    if detail < 3 then
        site:draw(g,detail,site.x,site.z)
    else
        Cape.horizon(g,{x=site.x-24, z=site.z-24, size=48, lamps=Glimmer.new()})
    end
    return count, peak-site.y
end

local function lighting(cell)
    local site, renderer, lights, labels = cell.cape, {}, 0, 0
    function renderer:light(x,y,z,radius,color,power)
        if math.abs(x-site.x) < 24 and math.abs(z-site.z) < 24 then
            assert(y > site.y and radius > 0 and power > 0)
            lights = lights+1
        end
    end
    function renderer:sign(text,x,y,z,height,yaw)
        assert(#text > 0 and height > 0 and yaw == site.target.yaw and y > site.y)
        labels = labels+1
    end
    local tiles = {{cell=cell}}
    Scenery.lights(renderer,tiles,{lamps=0})
    assert(lights == 0)
    Scenery.lights(renderer,tiles,{lamps=1})
    assert(lights == #site.lamps and lights >= 2 and lights <= 7)
    Scenery.labels({bold=renderer,body=renderer,serif=renderer},cell)
    local expected = {stern=0, seefunk=3, bergwacht=1, kapelle=2, schiefer=1}
    assert(labels == #site.signs and labels == expected[site.target.id], site.target.id)
end

return function(cell)
    local site, previous, peak = cell.cape, math.huge
    for level, limit in ipairs({6000,2800,950,400}) do
        local count, height = measure(site, level-1)
        peak = peak or height
        assert(height > 7 and math.abs(peak-height) < 0.1, "Silhouette changed at " .. site.target.id)
        assert(count > 0 and count < previous and count <= limit, "Detail budget at " .. site.target.id)
        previous = count
    end
    lighting(cell)
end
