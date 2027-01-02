-- The classical order of the civic fronts: a rusticated ground floor, engaged columns over two storeys, entablature and gable.
local Masonry = require("games.linden.klint.oldtown.masonry")
local Order = {foot=4.56,head=12.72}

-- Separate courses of stone with open joints between them. The smooth wall behind forms the joint.
function Order.rustic(k,x,w,low,high,color)
    local n = math.floor((high-low)/0.58+0.5)
    local pitch = (high-low)/n
    for i=1,n do Masonry.ledge(k,x,low+(i-0.5)*pitch,0,w,pitch-0.09,0.13,color) end
end

-- The ledge that carries the order projects above the heads of passers-by.
function Order.ledge(k,w,stone,xs)
    k:box(0,Order.foot-0.14,0.45,w+0.3,0.28,1.1,stone)
    if k.detail>1 then return end
    k:box(0,Order.foot-0.4,0.25,w+0.16,0.24,0.5,stone)
    for _,x in ipairs(xs) do k:box(x,Order.foot-0.52,0.45,0.5,0.48,0.72,stone) end
end

function Order.column(k,x,stone)
    local low,high = Order.foot,Order.head
    local z = 0.4
    if k.detail>1 then
        k:post(x,low,z,0.56,high-low-0.7,stone,0.48,8)
        return k:box(x,high-0.35,z,1.32,0.7,1.12,stone)
    end
    k:box(x,low+0.14,z,1.34,0.28,1.16,stone)
    k:post(x,low+0.28,z,0.66,0.2,stone,0.57,16)
    k:post(x,low+0.48,z,0.54,high-low-1.56,stone,0.46,16)
    k:post(x,high-1.08,z,0.52,0.1,stone,0.52,16)
    k:post(x,high-0.98,z,0.47,0.76,stone,0.74,16)
    k:box(x,high-0.115,z,1.46,0.23,1.24,stone)
    if k.detail>0 then return end
    for s=-1,1,2 do
        k:box(x+s*0.56,high-0.36,z+0.44,0.26,0.28,0.26,stone,s*45)
        k:box(x+s*0.27,high-0.74,z+0.42,0.2,0.34,0.14,stone,s*28)
    end
end

function Order.pilaster(k,x,w,stone)
    local low,high = Order.foot,Order.head
    k:box(x,(low+high)/2,0.14,w,high-low,0.28,stone)
    k:box(x,high-0.35,0.2,w+0.26,0.7,0.4,stone)
    if k.detail<2 then k:box(x,low+0.2,0.2,w+0.2,0.4,0.4,stone) end
end

-- Architrave, frieze and cornice run around the whole house. The frieze stays in front of the walls, the upper rooms
-- reach as high as its middle.
function Order.entablature(k,s,stone,cornice)
    local y = Order.head
    for side=-1,1,2 do
        k:box(0,y+0.5,side*(s.d/2+0.08),s.w+0.42,1,0.26,stone)
        k:box(side*(s.w/2+0.08),y+0.5,0,0.26,1,s.d-0.1,stone)
    end
    k:box(0,y+1.18,0,s.w+1.3,0.36,s.d+1.3,cornice)
    if k.detail>1 then return end
    for i=0,3 do
        local face = k:at(0,0,0,i*90)
        local w,z = i%2==0 and s.w or s.d,(i%2==0 and s.d or s.w)/2+0.21
        Masonry.ledge(face,0,y+0.36,z,w+0.42,0.1,0.07,stone)
        local n = math.floor(w/0.9)
        for j=1,n do Masonry.pier(face,(j-(n+1)/2)*w/n,y+0.87,z,0.42,0.26,0.24,stone) end
    end
end

-- A raking stone between two points with x<u, from the depth back to the depth front. Its ends stay open.
function Order.rake(k,x,y,u,v,back,front,thick,color)
    local function side(a,b,z,c,d,w)
        k:tri(x,y+a,z,u,v+b,z,u,v+d,w,color)
        k:tri(x,y+a,z,u,v+d,w,x,y+c,w,color)
    end
    side(-thick,-thick,front,0,0,front)
    side(0,0,front,0,0,back)
    side(-thick,-thick,back,-thick,-thick,front)
    k:tri(u,v-thick,back,x,y-thick,back,x,y,back,color)
    k:tri(u,v-thick,back,x,y,back,u,v,back,color)
end

-- Close the gable on both faces so it also reads from the roofs behind it.
function Order.gable(k,y,half,rise,stone,field,back)
    k:box(0,y+0.5,0.375,2*half+0.5,1,1.45,stone)
    k:box(0,y+1.18,-0.1,2*half+1.1,0.36,3,stone)
    local low,high = y+1.36,y+1.36+rise
    k:tri(-half,low,0.92,half,low,0.92,0,high,0.92,field)
    k:tri(half,low,-1.3,-half,low,-1.3,0,high,-1.3,back)
    local over = half+0.55
    local foot,peak = low+0.1,low+0.1+rise*over/half+0.2
    Order.rake(k,-over,foot,0,peak,-1.6,1.4,0.44,stone)
    Order.rake(k,0,peak,over,foot,-1.6,1.4,0.44,stone)
    if k.detail>1 then return end
    local n = math.floor(half/0.95)
    for side=-1,1,2 do
        for i=1,n-1 do
            local t = (i-0.3)/n
            Masonry.pier(k,side*over*t,peak-0.57-(peak-foot)*t,0.92,0.36,0.26,0.26,stone)
        end
    end
end

return Order
