if not ... then package.path = "./?/init.lua;" .. package.path end

local Arcade = require("games.linden.klint.arcade")
local Frame = require("games.linden.scenery.city.frame")
local stall = require("games.linden.klint.arcade.stall")
local limits = {news=1660, tires=6488, keys=5614, deli=3488, radio=3214, coffee=3283, tools=6830, watches=4750}

local function projected(x,z,angle)
    local c, s = math.cos(math.rad(angle)), math.sin(math.rad(angle))
    return x*c-z*s, x*s+z*c
end

-- Check the exposed steel in the frame of the stock, including the rotated tray.
local function clear(trade, x, z)
    assert(z >= -0.718 and z <= 0.13801 and math.abs(x) < 0.85, trade)
    local a, b = projected(x+0.24, z+0.31, -7)
    local u, v = projected(x-0.57, z+0.32, 16)
    if trade == "keys" then
        u, v = math.abs(u), math.abs(v)
        assert((u > 0.139 or v > 0.096) and u < 0.22 and v < 0.18, "Filings outside the tray area")
    elseif trade == "tires" then
        assert(a*a+b*b > 0.326^2, "Rubber mark under the tyre")
        assert(math.abs(u) > 0.136 or math.abs(v) > 0.068, "Rubber mark under the oil can")
    elseif trade == "coffee" then
        assert(a*a+b*b > 0.10^2 and u*u+v*v > 0.10^2)
    elseif trade == "watches" then
        assert(x > -0.14 and x < 0.40, "Felt overlaps the glasses or tray")
    elseif trade == "radio" then
        assert(a > 0.162 and u < -0.13, "Insulation under the battery or cable drum")
    elseif trade == "tools" then
        assert((a > 0.265 or b > 0.135) and u < -0.097, "Scratches under the toolbox or hammer")
    elseif trade == "news" then
        assert(b > 0.127, "Ink under the paper")
    elseif trade == "deli" then
        assert(b > 0.084, "Crumbs under the sandwich")
    end
end

-- Work in local coordinates for both street sides. The receipt starts beyond x = 0.85.
local function measure(site, detail)
    local g, n, top, bend, lip = {}, 0, 0, 0, 0
    local s, face = site.side, site.face
    function g:box() n = n+12 end
    function g:tube(_, _, _, _, _, _, _, tip, sides) n = n+sides*(tip == 0 and 2 or 4) end
    function g:triangle(x,y,z, u,v,w, a,b,c)
        n = n+1
        x, u, a = s*x, s*u, s*a
        z, w, c = s*z-face, s*w-face, s*c-face
        if math.min(x,u,a) > 0.85 then return end
        if math.min(y,v,b) >= 1.15 and math.max(y,v,b) > 1.1501 and math.max(y,v,b) < 1.16 then
            assert((w-z)*(a-x) > (u-x)*(c-z), "Inverted worktop detail")
            clear(site.trade,x,z)
            clear(site.trade,u,w)
            clear(site.trade,a,c)
            top = top+1
        elseif math.min(z,w,c) > 0.13 and math.max(z,w,c) > 0.151 and math.max(y,v,b) > 1.15 then
            assert((w-z)*(a-x) > (u-x)*(c-z) and (u-x)*(b-y) > (v-y)*(a-x))
            assert(math.abs(y+z-1.29) + math.abs(v+w-1.29) + math.abs(b+c-1.29) < 1e-6)
            bend = bend+1
        elseif math.min(z,w,c) > 0.151 and math.min(y,v,b) >= 1.05 and math.max(y,v,b) <= 1.15 then
            assert((u-x)*(b-y) > (v-y)*(a-x) and math.max(z,w,c) < 0.16, "Detached counter edge")
            lip = lip+1
        end
    end
    stall(Frame.new(g,site,site,detail),site)
    assert((top > 0) == (detail == 0), site.name)
    local worn = detail == 0 and site.trade == "coffee"
    assert((bend > 0) == worn and (lip > 0) == worn, site.name)
    assert(n <= limits[site.trade], site.name)
    if detail == 0 then print(("%s: %d worktop faces, %d triangles"):format(site.trade, top+bend+lip, n)) end
end

for _, site in ipairs(Arcade) do
    for detail = 0, 3 do measure(site, detail) end
end
