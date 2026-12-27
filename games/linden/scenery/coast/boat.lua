local hull = {
    {-5, 1.57, 1.06}, {-3.4, 1.93, 1.08}, {1.6, 1.91, 1.16}, {4, 1.21, 1.39}, {5.4, 0.04, 1.68},
}
local glass, rail = 0x304f5c, 0xe7d5a9

-- Join successive cross sections with flared sides and a gently rising foredeck.
local function shell(k, color)
    for i = 2, #hull do
        local az, ax, ay = unpack(hull[i-1])
        local bz, bx, by = unpack(hull[i])
        k:tri(-ax,ay,az, -bx,by,bz, bx,by,bz, k.timber)
        k:tri(-ax,ay,az, bx,by,bz, ax,ay,az, k.timber)
        for s = -1, 1, 2 do
            local x, y, z, u, v, w = ax, ay, az, bx, by, bz
            if s == -1 then x, y, z, u, v, w = -bx, by, bz, -ax, ay, az end
            k:tri(x*0.83,-0.26,z, x,y,z, u,v,w, color)
            k:tri(x*0.83,-0.26,z, u,v,w, u*0.83,-0.26,w, color)
            k:tube(x,y,z, u,v,w, 0.102,0.102,5, rail)
            if k.detail < 2 then
                k:tube(x*0.967,y-0.31,z, u*0.967,v-0.31,w, 0.065,0.065,5, k.iron)
            end
        end
    end
    k:box(0, 0.48, -5, 3.1, 1.18, 0.11, color)
    k:box(0, 0.74, 5.38, 0.1, 1.87, 0.08, color)
end

local function cabin(k, color)
    k:box(0, 1.58, 0.12, 2.74, 1.09, 3.72, k.cream)
    k:box(0, 2.59, 0.12, 2.69, 0.96, 3.64, glass)
    k:box(0, 3.13, 0.12, 3.04, 0.2, 4, color)
    k:box(0, 3.27, 0.12, 2.88, 0.11, 3.84, k.cream)
    if k.detail == 2 then return end
    for side = -1, 1, 2 do
        for i = -1, 1 do
            k:box(side * 1.32, 2.58, i * 1.79 + 0.12, 0.104, 0.94, 0.1, k.cream)
            k:box(i * 0.69, 2.58, side * 1.81 + 0.12, 0.092, 0.94, 0.082, k.cream)
        end
        k:box(side * 1.12, 1.56, 1.98, 0.27, 0.58, 0.09, color)
        k:tube(side * 1.61, 1.14, -3.3, 0, 7.72, -2.13, 0.023, 0.023, 4, rail)
    end
    k:tube(0, 1.56, 4.5, 0, 7.72, -2.13, 0.022, 0.022, 4, rail)
    if k.detail == 0 then k:lifeRing(0.39, 1.68, 2.12) end
end

return function(k, site)
    shell(k, site.color)
    cabin(k, site.color)
    k:tube(0, 1, -2.13, 0, 8.22, -2.13, 0.127, 0.055, 7, k.cream)
    k:box(0, 5.55, -2.13, 4.6, 0.115, 0.106, k.timber)
    k:tri(0,8.17,-2.13, 0,7.53,-2.13, 1.62,7.63,-1.89, k.red)
    k:tri(0,8.17,-2.13, 1.62,7.63,-1.89, 0,7.53,-2.13, k.red)
    if k.detail == 2 then return end
    k:tube(-1.91, 1.16, 1.6, -3.08, 2.09, 3, 0.036, 0.036, 4, rail)
    k:tube(-1.93, 1.08, -3.4, -3.08, 2.09, -4.5, 0.036, 0.036, 4, rail)
    for side = -1, 1, 2 do
        k:tube(side * 2.21, 5.56, -2.13, 0, 7.75, -2.13, 0.022, 0.022, 4, rail)
        k:box(side * 0.85, 1.51, -3.68, 1.1, 0.88, 1.64, side == 1 and 0x976543 or 0xc69550)
    end
end
