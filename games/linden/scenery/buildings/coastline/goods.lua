local ivory, dark = 0xffe6b8, 0x312333
local tau = math.pi*2

-- Tiny displays sit in a single bay in front of the recessed glass.
local function disk(k, x, y, z, w, h, color)
    local u, v = w, 0
    for i = 1, 10 do
        local a = i*tau/10
        local s, t = w*math.cos(a), h*math.sin(a)
        k:tri(x,y,z, x+u,y+v,z, x+s,y+t,z, color)
        u, v = s, t
    end
end

local function glasses(k, x, z, w, accent)
    k:panel(x,0.749,z, 0.39*w,0.073,dark)
    k:panel(x,0.858,z+0.003, 0.037,0.155,ivory)
    k:panel(x,0.96,z+0.006, 0.095*w,0.032,accent)
    for s = -1, 1, 2 do
        local u = x+s*0.113*w
        disk(k,u,0.95,z+0.009,0.108*w,0.088*w,accent)
        disk(k,u,0.95,z+0.014,0.087*w,0.067*w,dark)
        k:panel(u-w*0.021,0.95+w*0.034,z+0.019, 0.043*w,0.014,ivory)
    end
end

local function boot(k, x, z, w, accent)
    local heel, toe = x+0.265*w, x-0.263*w
    k:panel(x,0.757,z, 0.76*w,0.089,0x762d47)
    k:panel(x,0.771,z+0.008, 0.744*w,0.011,accent)
    k:panel(x,0.829,z-0.004, 0.531*w,0.058,dark)
    k:tri(toe,0.854,z, heel,0.854,z, heel,1.065,z, 0x8a4432)
    k:tri(toe,0.854,z, heel,1.065,z, x+w*0.016,1.031,z, 0x8a4432)
    k:tri(toe,0.854,z, x+0.016*w,1.031,z, toe,0.926,z, 0x672c2c)
    for i = 1, 3 do
        k:panel(x+(0.138-i*0.046)*w,1.026-i*0.031,z+0.011, 0.096*w,0.012,ivory)
    end
end

local function coffee(k, x, z, w, accent)
    local r = 0.119*w
    for s = -1, 1 do
        local u = x+(0.042+s*0.257)*w
        local h = 0.306-0.081*s
        k:panel(u,0.721+h/2,z, 2*r,h, s == 0 and accent or 0x183747)
        k:panel(u,0.72+h,z+0.013, 2.08*r,0.025,ivory)
        disk(k,u,0.72+h/2,z+0.011, 0.059*w,0.068*w,ivory)
        k:panel(u,0.72+h/2,z+0.018, 0.061*w,0.018,dark)
    end
end

local function ice(k, x, z, w)
    k:panel(x,0.781,z, 0.407*w,0.138,0x04706e)
    k:tri(x,0.832,z+0.003, x+0.109*w,1.062,z+0.003, x-0.109*w,1.062,z+0.003, 0xd78332)
    disk(k,x-0.054*w,1.096,z+0.006,0.087*w,0.085*w,ivory)
    disk(k,x+0.064*w,1.092,z+0.011,0.083*w,0.085*w,0x79a358)
    disk(k,x,1.203,z+0.018,0.086*w,0.085*w,0xd54c5e)
end

local function bread(k, x, z, w)
    disk(k,x,0.826,z,0.344*w,0.114,0xe99a36)
    for i = -1, 1 do
        local u = x+i*0.142*w
        k:tri(u,0.812,z+0.012, u,0.932,z+0.012, u-0.051*w,0.903,z+0.012, ivory)
    end
end

local function fish(k, x, z, w)
    k:panel(x,0.776,z, 0.82*w,0.129,0x8b4e31)
    disk(k,x-0.066*w,0.905,z+0.006,0.275*w,0.092,0xb7d4ce)
    k:tri(x+0.167*w,0.907,z+0.003, x+0.368*w,0.792,z+0.003, x+0.368*w,1.02,z, 0x529297)
    k:panel(x-0.226*w,0.926,z+0.012, 0.029*w,0.034,dark)
end

return {glasses,glasses,glasses,glasses,boot,coffee,ice,bread,[11]=fish}
