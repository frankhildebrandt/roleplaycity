local Details = {}
local steel,dark,white,brass = 0xaeb3b0,0x1f2426,0xe9e6dc,0xb59961

-- Flat screen above a low board with the kettle tray.
function Details.media(k,wood)
    k:box(0,0.3,0.2,1.5,0.42,0.4,wood)
    k:box(0,0.52,0.2,1.56,0.03,0.43,0x2f2723)
    for s=-1,1,2 do
        k:box(s*0.38,0.3,0.405,0.7,0.34,0.012,wood)
        k:box(s*0.38,0.41,0.416,0.16,0.016,0.014,brass)
        k:box(s*0.68,0.045,0.2,0.05,0.09,0.34,dark)
    end
    k:box(0,1.42,0.04,1.24,0.72,0.045,dark)
    k:box(0,1.42,0.064,1.2,0.68,0.004,0x2c3a42)
    k:box(0.46,0.545,0.2,0.34,0.016,0.26,0x7d5a3c)
    k:post(0.38,0.553,0.2,0.07,0.17,steel,0.055,12)
    for i=0,1 do k:post(0.52+i*0.08,0.553,0.24-i*0.08,0.032,0.08,white,0.036,10) end
    k:box(-0.5,0.545,0.24,0.2,0.012,0.28,white,8)
end

-- Evacuation plan, switch and the sign guests hang on the handle.
function Details.entry(k,color)
    k:box(0,1.55,0.008,0.24,0.32,0.016,brass)
    k:box(0,1.55,0.017,0.21,0.29,0.004,white)
    k:box(-0.03,1.58,0.02,0.11,0.13,0.002,0x9fb3b4)
    k:box(0.05,1.5,0.02,0.05,0.05,0.002,0xc2453b)
    k:box(0.26,1.15,0.008,0.085,0.085,0.016,white)
    k:box(0.26,1.38,0.012,0.1,0.07,0.024,white)
    k:box(0.26,1.385,0.025,0.05,0.03,0.002,color+0x01000000)
end

function Details.hanger(k,color)
    k:box(0,0.98,0.012,0.085,0.21,0.006,color)
    k:box(0,0.96,0.016,0.055,0.014,0.002,white)
    k:box(0,0.93,0.016,0.045,0.014,0.002,white)
end

-- What is left of a late dinner waits outside the door.
function Details.tray(k)
    k:box(0,0.045,0,0.48,0.018,0.34,0x5b4031)
    k:post(-0.08,0.055,0.02,0.12,0.014,white,0.13,16)
    k:post(-0.08,0.07,0.02,0.1,0.07,steel,0.02,16)
    k:post(0.15,0.055,-0.07,0.03,0.1,0xbfd3d4,0.035,10)
    k:box(0.14,0.06,0.09,0.12,0.012,0.1,white,20)
end

-- Towels, sheets and a laundry bag on the cart of the housekeeper.
function Details.cart(k,color)
    for s=-1,1,2 do
        for t=-1,1,2 do k:ball(s*0.5,0.06,t*0.18,0.06,dark) end
        k:box(s*0.56,0.62,0,0.03,1.02,0.46,0x6a4a35)
    end
    for i=0,2 do
        k:box(0,0.15+i*0.42,0,1.12,0.03,0.46,0x6a4a35)
        if i<2 then
            for j=-1,1 do for f=0,2+(i+j)%2 do k:box(j*0.34,0.19+i*0.42+f*0.06,0,0.29,0.052,0.36,(i+j)%2==0 and white or 0xcfd9d6) end end
        end
    end
    for i=0,4 do k:post(-0.44+i*0.1,1.005,0.06,0.026,0.13,i%2==0 and 0x9fc3b4 or 0xd8c48f,0.02,8) end
    k:box(0.3,1.07,0,0.3,0.13,0.3,white)
    k:box(0.72,0.66,0,0.26,0.84,0.42,color)
    k:box(0.72,1.09,0,0.3,0.03,0.46,steel)
end

-- Brass bellman's cart with the bags of a group that has just arrived.
function Details.luggage(k,color)
    k:box(0,0.19,0,1.14,0.05,0.62,color)
    k:box(0,0.16,0,1.2,0.04,0.68,brass)
    for s=-1,1,2 do
        for t=-1,1,2 do k:ball(s*0.48,0.07,t*0.25,0.07,dark) end
        local x,y = s*0.55,0.2
        for i=1,8 do
            local a = math.pi/2*i/8
            local u,v = s*0.55*math.cos(a),1.35+0.45*math.sin(a)
            k:rod(x,y,0,u,v,0,0.021,brass,8)
            x,y = u,v
        end
    end
    k:box(-0.26,0.5,0.02,0.46,0.58,0.26,0x364b5c)
    k:box(-0.26,0.82,0.02,0.16,0.04,0.03,dark)
    k:box(0.24,0.42,0.03,0.5,0.4,0.3,0x8c5a3a)
    k:box(0.24,0.7,0.03,0.44,0.16,0.26,0x6f7f5a)
    for s=-1,1,2 do k:box(0.24+s*0.14,0.42,0.185,0.035,0.4,0.01,0x5b3926) end
end

-- Pigeonholes and drawers on the clerks' side of the desk.
function Details.deskBack(k,color)
    for i=0,7 do
        local x = (i-3.5)*0.88
        k:box(x,0.5,0.01,0.82,0.86,0.02,color)
        if i%3==0 then
            k:box(x,0.62,0.024,0.72,0.5,0.01,dark)
            for j=0,2 do k:box(x,0.47+j*0.16,0.035,0.72,0.014,0.03,color) end
            for j=0,5 do k:box(x-0.28+j*0.11,0.53+j%3*0.16,0.034,0.09,0.07,0.02,white) end
        else
            for j=0,2 do k:box(x,0.24+j*0.27,0.026,0.72,0.23,0.014,color) k:box(x,0.28+j*0.27,0.038,0.16,0.014,0.016,brass) end
        end
    end
end

return Details
