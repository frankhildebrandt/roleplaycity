if not ... then package.path = "./?/init.lua;" .. package.path end

local Plan = require("games.linden.walkways.plan")
local Draw = require("games.linden.walkways.draw")
local structure = require("games.linden.walkways.structure")
local M = require("games.linden.scenery.materials")
local abs, min, max = math.abs, math.min, math.max
local epsilon = 1e-6

-- Each end cap and the folded strip must still fit the original 52 by 34 mm nosing.
local function profile(faces, y, z)
    local count, bevel, worn = 0, 0, false
    for _, face in ipairs(faces) do
        local x,p,q, u,r,s, a,t,v = unpack(face)
        p, r, t = p-y, r-y, t-y
        q, s, v = q-z, s-z, v-z
        local height, depth = max(abs(p),abs(r),abs(t)), max(abs(q),abs(s),abs(v))
        if height <= 0.017 + epsilon and depth <= 0.026 + epsilon then
            local nx = (r-p)*(v-q) - (s-q)*(t-p)
            local ny = (s-q)*(a-x) - (u-x)*(v-q)
            local nz = (u-x)*(t-p) - (r-p)*(a-x)
            assert(nx*x + ny*p + nz*q > 0, "Inward tread face")
            if ny > 0 and nz < 0 then bevel = bevel+1 end
            count = count+1
        elseif height <= 0.019 + epsilon and depth <= 0.028 + epsilon then
            assert((s-q)*(a-x) >= (u-x)*(v-q) and (u-x)*(t-p) <= (r-p)*(a-x))
            worn = true
        end
    end
    assert(count == 16 and bevel == 2, "Incomplete tread profile")
    return worn
end

for _, site in ipairs(Plan.sites) do
    local g, faces, s = {}, {}, site.facing
    local n, joints, treads, damp, worn, faded = 0, 0, 0, 0, 0, 0
    function g:box(x,y,z, w,h,d)
        n = n+12
        if h == 0.054 and w == 2*site.half then
            assert(abs(y+h/2 - Plan.rise(site,s*z)) < epsilon and abs(d - (Plan.tread-0.006)) < epsilon)
            treads = treads+1
        end
    end
    function g:joint() n, joints = n+2, joints+1 end
    function g:tube(_, _, _, _, _, _, _, tip, sides) n = n+sides*(tip == 0 and 2 or 4) end
    function g:triangle(x,y,z, u,v,w, a,b,c, color)
        n = n+1
        if min(y,v,b) == 0 and max(y,v,b) < 0.38 then damp = damp+1 end
        if color == M.planks+0xc8ac88 and abs(y-site.height-0.002) < epsilon then
            assert(site.timber and abs(s*z+1.5*site.bay) > site.bay/2+0.36, "Bleaching below shelter")
            faded = faded+1
        end
        faces[#faces+1] = {s*x,y,s*z, s*u,v,s*w, s*a,b,s*c}
    end
    Draw.tile(g, {x=site.x, z=site.z, walkway=site}, 0)
    structure(site, function(kind, x, y, z, w, h, d)
        if kind == "step" and profile(faces, y+h/2-0.015, z-d/2+0.015) then worn = worn+1 end
    end)
    assert(treads == 2*site.steps and damp == 12*8)
    assert(worn > site.steps and worn < treads)
    if site.timber then assert(faded > 0) end
    assert(joints == (site.timber and 81 or 16))
    assert(n <= (site.timber and 8726 or 8352))
    print(("%s: %d steps, %d worn edges, %d joints, %d triangles"):format(site.sign, treads, worn, joints, n))
end
