local Ceiling = {}
local tile,bar,metal = 0xe3e1d8,0xbfc0b9,0xcdcfca

-- Hang two by four foot lay-in panels in one run of T-bars. Neighbouring fields share the same lines, and partitions that
-- reach the slab divide them. Far away only the field itself remains.
function Ceiling.grid(b,left,back,right,front,y,color)
    local w,d = right-left,front-back
    local x,z = (left+right)/2,(back+front)/2
    b:box(x,y+0.01,z,w,0.02,d,color or tile)
    if (b.detail or 0)>0 then return end
    for i=math.ceil(back/0.61),math.floor(front/0.61) do b:box(x,y-0.004,i*0.61,w,0.008,0.024,bar) end
    for i=math.ceil(left/1.22),math.floor(right/1.22) do b:box(i*1.22,y-0.005,z,0.024,0.01,d,bar) end
end

-- Three sunken rings of a supply register.
function Ceiling.diffuser(k)
    k:box(0,-0.006,0,0.6,0.012,0.6,metal)
    if k.detail>0 then return end
    for i=1,3 do
        local w = 0.6-i*0.15
        k:box(0,-0.008-i*0.004,0,w,0.008,w,i%2==1 and 0x6d7472 or metal)
    end
end

function Ceiling.detector(k)
    k:post(0,-0.045,0,0.062,0.045,0xf0eee6,0.074,10)
    if k.detail==0 then k:post(0.03,-0.049,0,0.007,0.006,0x01ff4b3a,nil,5) end
end

function Ceiling.sprinkler(k)
    if k.detail>0 then return end
    k:post(0,-0.008,0,0.034,0.008,metal,nil,8)
    k:post(0,-0.05,0,0.007,0.043,0xb08d55,nil,5)
    k:post(0,-0.054,0,0.021,0.004,0xb08d55,nil,8)
end

function Ceiling.speaker(k)
    k:post(0,-0.009,0,0.12,0.009,metal,nil,14)
    if k.detail==0 then k:post(0,-0.012,0,0.093,0.004,0x8e9390,nil,14) end
end

return Ceiling
