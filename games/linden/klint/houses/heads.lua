-- Lintels above the windows of the tenements. They are flat stones with an outline of their own, the same on both near levels.
local Heads = {}

-- A segmental arch of brownstone.
local function arch(k,x,y,z,w,color)
    local a,low,high = (z>0 and 1 or -1)*(w/2+0.14),0.2,0.36
    k:tri(x-a,y,z,x+a,y,z,x+a,y+low,z,color)
    k:tri(x-a,y,z,x+a,y+low,z,x-a,y+low,z,color)
    k:tri(x-a,y+low,z,x+a,y+low,z,x+a*0.5,y+high,z,color)
    k:tri(x-a,y+low,z,x+a*0.5,y+high,z,x-a*0.5,y+high,z,color)
end

-- A flat stone below a moulded ledge.
local function cap(k,x,y,z,w,color)
    k:panel(x,y+0.13,z,w+0.22,0.26,color)
    if k.detail==0 then k:box(x,y+0.3,z+(z>0 and 1 or -1)*0.05,w+0.42,0.1,0.2,color) end
end

-- A small pediment on every other window, which rests on the band of its storey.
local function gable(k,x,y,z,w,color,key)
    if key%2==0 then return end
    local a = (z>0 and 1 or -1)*(w/2+0.2)
    k:tri(x-a,y+0.26,z,x+a,y+0.26,z,x,y+0.62,z,color)
end

local kinds = {arch=arch,cap=cap,gable=gable}

function Heads.draw(k,kind,x,y,z,w,color,key)
    kinds[kind](k,x,y,z+(z>0 and 1 or -1)*0.062,w,color,key)
end

return Heads
