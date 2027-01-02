local Ornament = {}
local brass,dark,cream = 0xb59961,0x24282a,0xe6dec9

-- Inlaid city seal with the skyline above the water.
function Ornament.seal(k,color)
    for i,ring in ipairs({{1.7,brass},{1.62,color},{1.24,brass},{1.19,0xcbbf9f}}) do
        k:post(0,0.002+i*0.002,0,ring[1],0.002,ring[2],nil,32)
    end
    if k.detail>0 then return end
    for i,h in ipairs({0.3,0.55,0.42,0.86,0.62,1.02,0.7,0.5,0.66,0.34}) do
        k:box((i-5.5)*0.19,0.0135,0.3-h/2,0.15,0.003,h,color)
    end
    for i=0,2 do k:box(0,0.0135,0.46+i*0.16,1.9-i*0.42,0.003,0.05,0x3d7a86) end
    for i=0,15 do
        local a = i*math.pi/8
        k:box(1.43*math.sin(a),0.0115,1.43*math.cos(a),0.07,0.003,0.2,brass,i*22.5)
    end
end

-- A flag on an indoor pole hangs in folds.
function Ornament.flag(k,colors)
    k:post(0,0,0,0.19,0.05,brass,0.15,16)
    k:post(0,0.05,0,0.017,2.4,0x7d5a38,nil,8)
    k:ball(0,2.49,0,0.045,brass)
    for i=0,5 do
        local w = 0.11
        k:box(0.05+i*0.066,1.76-i*0.05,(i%2-0.5)*0.05,w,1.3-i*0.05,0.012,colors[i%3==1 and 2 or 1],i%2==0 and 28 or -28)
    end
end

-- Brass posts with a belt between them.
function Ornament.queue(k,item)
    for i=0,item.posts-1 do
        local z = i*item.gap
        k:post(0,0,z,0.16,0.02,dark,0.15,14)
        k:post(0,0.02,z,0.025,0.94,brass,nil,8)
        k:post(0,0.9,z,0.034,0.08,dark,nil,8)
        if i>0 then k:box(0,0.93,z-item.gap/2,0.006,0.05,item.gap-0.05,item.color) end
    end
end

-- Kiosk that hands out the waiting numbers.
function Ornament.tickets(k,color)
    k:box(0,0.02,0,0.4,0.04,0.34,dark)
    k:box(0,0.6,0,0.12,1.14,0.1,brass)
    k:box(0,1.2,0.015,0.34,0.36,0.15,color)
    k:box(0,1.26,0.092,0.26,0.17,0.006,0x01356a6d)
    k:box(0,1.09,0.093,0.14,0.022,0.008,dark)
    if k.detail==0 then k:box(0.01,1.06,0.11,0.09,0.06,0.003,cream) end
end

-- Steel cabinets for files. One drawer stands open.
function Ornament.files(k,count)
    for i=1,count do
        local x = (i-(count+1)/2)*0.5
        k:box(x,0.68,0,0.48,1.36,0.6,0x7f8a86)
        if k.detail==0 then
            for j=0,3 do
                local out = i==2 and j==2 and 0.26 or 0
                k:box(x,0.2+j*0.33,0.306+out/2,0.44,0.3,0.012+out,0x8e9994)
                k:box(x,0.27+j*0.33,0.318+out,0.12,0.018,0.018,0xc9ccc4)
                k:box(x,0.2+j*0.33,0.315+out,0.11,0.04,0.004,cream)
            end
        end
    end
    k:box(0.1,1.43,0,0.38,0.14,0.3,0xa98a5c)
end

-- Blossoms and greenery over the place where couples say yes.
function Ornament.arch(k)
    local x,y = -1.6,0
    for i=0,16 do
        local a = math.pi*i/16
        local u,v = -1.6*math.cos(a),1.5+1.25*math.sin(a)
        k:rod(x,y,0,u,v,0,0.035,0xe9e2cf,7)
        x,y = u,v
        if k.detail==0 then
            for j=0,3 do
                local b = (i*5+j*7)%11
                k:ball(u+(b-5)*0.022,v+(j-1.5)*0.07,(b%4-1.5)*0.06,0.055+b%3*0.016,
                    ({0xf0e6dc,0x5c7c4e,0xe2a9a4,0x6f8f5a})[(i+j)%4+1])
            end
        else k:ball(u,v,0,0.12,i%2==0 and 0x5c7c4e or 0xe2a9a4) end
    end
    k:rod(x,y,0,1.6,0,0,0.035,0xe9e2cf,7)
end

-- Planners discuss the eastern waterfront over a model of the city.
function Ornament.model(k,color)
    k:box(0,0.38,0,2.3,0.76,1.5,color)
    k:box(0,0.79,0,2.5,0.06,1.7,0x6f4b32)
    k:box(0,0.825,0,2.36,0.012,1.56,0xcfc8b2)
    k:box(0.86,0.833,0,0.5,0.008,1.56,0x3d7a86)
    for i=0,5 do
        for j=0,4 do
            local n = (i*7+j*5)%9
            if n>0 and (k.detail==0 or n>4) then
                local h = 0.04+n*n*0.0042
                k:box(-1.03+i*0.29,0.831+h/2,-0.6+j*0.3,0.14+n%3*0.03,h,0.15,n==5 and 0xc98a4a or 0xe7e1d0)
            end
        end
    end
    k:box(0.86,0.87,-0.28,0.56,0.014,0.06,0x8d3f34)
end

return Ornament
