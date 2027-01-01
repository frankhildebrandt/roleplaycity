local Equipment = {}
local chrome,rubber,white,teal = 0xaeb4b2,0x25292a,0xe6e6de,0x1b666b
local linen = {0xdcdfd8,0x9fc3c6,0xdcdfd8,0xb9cfd6}

-- A folding wheelchair for the transport team. Local +Z is the direction of travel.
function Equipment.wheelchair(k)
    for s=-1,1,2 do
        local x = s*0.29
        local y,z = 0.305,0.21
        for i=1,16 do
            local a = i*math.pi/8
            local v,w = 0.305+0.29*math.sin(a),-0.08+0.29*math.cos(a)
            k:rod(x*1.07,y,z,x*1.07,v,w,0.014,rubber,4)
            if k.detail==0 and i%4==0 then k:rod(x*1.07,0.305,-0.08,x*1.07,v,w,0.004,chrome,3) end
            y,z = v,w
        end
        k:rod(x,0.47,-0.2,x,0.95,-0.27,0.013,chrome,6)
        k:rod(x,0.95,-0.27,x,0.95,-0.39,0.016,rubber,6)
        k:rod(x,0.47,-0.2,x,0.47,0.24,0.013,chrome,6)
        k:rod(x,0.47,0.24,x*0.9,0.12,0.39,0.012,chrome,6)
        k:box(x,0.7,-0.02,0.045,0.035,0.3,rubber)
        k:rod(x,0.47,0.1,x,0.69,0.1,0.01,chrome,5)
        k:rod(x-0.012,0.075,0.27,x+0.012,0.075,0.27,0.075,rubber,10)
        k:rod(x,0.13,0.26,x,0.47,0.22,0.012,chrome,5)
        k:box(x*0.56,0.105,0.42,0.15,0.014,0.17,rubber)
    end
    k:box(0,0.49,0.02,0.52,0.045,0.43,teal)
    k:box(0,0.72,-0.24,0.52,0.4,0.03,teal)
end

-- Open linen shelves with a cloth over the top and folded stacks of different heights.
function Equipment.linenCart(k,seed)
    for s=-1,1,2 do
        for t=-1,1,2 do
            k:post(s*0.5,0.11,t*0.24,0.014,1.34,chrome)
            k:ball(s*0.5,0.055,t*0.24,0.055,rubber)
        end
    end
    for i=0,3 do
        local y = 0.16+i*0.38
        k:box(0,y,0,1.04,0.024,0.52,chrome)
        if i<3 then
            for j=-1,1 do
                local n = 3+(seed+i*2+j)%4
                if k.detail==0 then
                    for f=1,n do
                        k:box(j*0.33,y-0.01+f*0.042,0.01*(f%2),0.28,0.036,0.42,linen[(i+j+1)%4+1])
                    end
                else k:box(j*0.33,y+n*0.021,0,0.28,n*0.042,0.42,linen[(i+j+1)%4+1]) end
            end
        end
    end
    k:box(0,1.47,0,1.07,0.03,0.55,linen[2])
    k:box(-0.53,1.02,0,0.012,0.9,0.53,linen[2])
end

-- Charting station on wheels with its keyboard shelf and a basket of wipes.
function Equipment.workstation(k)
    for i=0,4 do
        local a = i*math.pi*0.4
        k:rod(0,0.1,0,0.27*math.sin(a),0.07,0.27*math.cos(a),0.022,chrome,5)
        k:ball(0.28*math.sin(a),0.04,0.28*math.cos(a),0.04,rubber)
    end
    k:post(0,0.1,0,0.036,1.02,chrome,nil,8)
    k:box(0,0.96,0.07,0.52,0.03,0.43,white)
    k:box(0,0.985,0.15,0.42,0.016,0.14,0x3a4144)
    k:box(0,1.34,-0.02,0.54,0.34,0.035,rubber)
    k:box(0,1.34,0.001,0.5,0.3,0.006,0x01395c70)
    if k.detail>0 then return end
    k:box(0,0.69,0.13,0.3,0.14,0.2,chrome)
    k:box(-0.05,0.79,0.13,0.1,0.13,0.1,0xc7e0e2)
    for i=0,4 do k:box(-0.06+i%2*0.03,1.44-i*0.05,0.005,0.28-i*0.03,0.016,0.003,i%2==0 and 0x0188c9c2 or 0x01d9e2db) end
end

-- The sheets and clipboards of a working counter.
function Equipment.binders(k,seed)
    k:box(0,0.02,0,0.86,0.04,0.3,chrome)
    for i=0,8 do
        local lean = (seed+i)%5==0 and 9 or 0
        k:box(-0.36+i*0.09,0.19,0,0.07,0.3,0.25,({0x1d5a78,0xb0483b,0x3f7050,0xd6d2c4})[(seed+i)%4+1],lean)
        if k.detail==0 then k:box(-0.36+i*0.09,0.25,0.127,0.045,0.09,0.004,white,lean) end
    end
end

function Equipment.screen(k,tint)
    k:box(0,0,0.03,0.94,0.56,0.05,rubber)
    k:box(0,0,0.057,0.9,0.52,0.006,0x01173844)
    if k.detail>0 then return end
    for i=0,5 do
        k:box(-0.3,0.19-i*0.07,0.061,0.22,0.028,0.003,tint)
        k:box(0.13+(i*3%4)*0.02,0.19-i*0.07,0.061,0.5-i%3*0.12,0.018,0.003,i%2==0 and 0x017fd4b8 or 0x01c8d8da)
    end
end

return Equipment
