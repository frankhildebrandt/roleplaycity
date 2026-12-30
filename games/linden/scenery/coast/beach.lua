local bevel = require("games.linden.scenery.city.bevel")
local Beach = {}
local cane, linen = 0xc4995e, 0xeee7d6

function Beach.hut(k, site)
    k:box(0, 1.12, 0, 2.35, 2.76, 2, site.color)
    k:box(0, 0.02, 0, 2.36, 0.52, 2.02, k.timber)
    for side = -1, 1, 2 do
        local x, z = 1.18 * side, 1.01 * side
        k:tri(-x,2.49,z, x,2.49,z, 0,3.22,z, site.color)
        k:tri(x,2.49,-z, 0,3.22,-z, 0,3.22,z, linen)
        k:tri(x,2.49,-z, 0,3.22,z, x,2.49,z, linen)
        k:box(side * 1.14, 1.26, 1, 0.11, 2.55, 0.11, linen)
        k:box(side * 0.65, 1.23, 1.03, 0.11, 2.14, 0.12, linen)
        k:tube(x, 2.49, 1.04, 0, 3.22, 1.04, 0.09, 0.09, 5, linen)
    end
    k:box(0, 2.29, 1.03, 1.4, 0.11, 0.12, linen)
    if k.detail == 2 then return end
    k:box(0, 1.21, 1.035, 1.19, 2.04, 0.07, k.cream)
    for i = -2, 2 do k:box(i * 0.24, 1.21, 1.08, 0.103, 1.99, 0.034, site.color) end
    k:box(0.48, 1.1, 1.13, 0.18, 0.054, 0.11, k.iron)
    k:tube(0, 2.73, 1, 0, 2.73, 1.07, 0.176, 0.176, 10, linen)
    k:tube(0, 2.73, 1.06, 0, 2.73, 1.09, 0.127, 0.127, 10, k.iron)
end

-- Only the mast touches the walking plane. The valance stays above a standing player.
function Beach.parasol(k, site)
    k:tube(0, -0.22, 0, 0, 3.06, 0, 0.065, 0.045, 7, k.timber)
    local x, z = 2.17, 0
    for i = 1, 12 do
        local a = i * math.pi / 6
        local u, v = 2.17 * math.cos(a), 2.17 * math.sin(a)
        local color = i % 2 == 0 and site.color or linen
        k:tri(0,3,0, u,2.46,v, x,2.46,z, color)
        k:tri(0,3,0, x,2.46,z, u,2.46,v, color)
        if k.detail < 2 then
            k:tri(x,2.46,z, (x+u)/2,2.24,(z+v)/2, u,2.46,v, color)
            k:tri(x,2.46,z, u,2.46,v, (x+u)/2,2.24,(z+v)/2, color)
            if k.detail == 0 then k:tube(x, 2.45, z, 0, 2.95, 0, 0.021, 0.021, 4, linen) end
        end
        x, z = u, v
    end
end

-- End the back and side panels at the canopy underside to keep their outer faces disjoint.
function Beach.chair(k, site)
    k:box(0, 0.14, -0.05, 1.45, 0.52, 1.38, cane)
    k:box(0, 0.925, -0.63, 1.45, 1.14, 0.18, cane)
    k:box(0, 1.57, -0.24, 1.45, 0.15, 0.95, site.color)
    if k.detail == 2 then return end
    bevel(k,0,0.448,0.09,1.36,0.145,1.11,linen,0.028)
    bevel(k,0,0.99,-0.44,1.3,0.96,0.22,linen,0.029)
    for side = -1, 1, 2 do
        k:box(side * 0.67, 0.58, 0.05, 0.105, 0.46, 1.24, cane)
        k:box(side * 0.67, 1.0975, -0.44, 0.11, 0.795, 0.4, cane)
        bevel(k,side*0.67,0.8,0.06,0.137,0.071,1.26,k.timber,0.021)
        local x = side*0.315
        bevel(k,x,0.21,0.66,0.55,0.179,0.198,site.color,0.019)
        if k.detail==0 then
            k:tube(x-0.085,0.21,0.789,x+0.085,0.21,0.789,0.012,0.012,6,k.iron)
            for s=-1,1,2 do
                local u = x+s*0.083
                k:tube(u,0.21,0.749,u,0.21,0.791,0.014,0.014,6,k.iron)
            end
            for i=0,4 do
                k:box(side*0.725,0.449+i*0.071,0.045,0.012,0.014,1.208,0xa37a48)
            end
        end
    end
    for i = -3, 3 do
        k:box(i * 0.198, 1.55, -0.23, 0.091, 0.221, 0.963, linen)
        if k.detail == 0 then k:box(i * 0.185, 0.974, -0.325, 0.091, 0.93, 0.024, site.color) end
    end
end

return Beach
