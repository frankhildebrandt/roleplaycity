local Frame = require("games.linden.scenery.city.frame")
local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local Surface = require("games.linden.klint.airport.airfield.surface")
local Parts = {
    iron=M.iron+0x343a3b, zinc=M.iron+0x8f928a, steel=M.iron+0xa9a79d, bare=0x99958a,
    seal=0x17191a, dark=0x26292a, rubber=0x1d1f20, red=0xa32c22, amber=0xb9691f, clear=0xd8d0b8,
}

-- Draw one fixed shape per detail level in its own frame. Only the palette and
-- placement can vary between copies. Weak values let Lua collect the meshes
-- even while the finished tiles are still visible.
local origin = {x=0,y=0,z=0,yaw=0}
function Parts.form(draw)
    local sources = setmetatable({}, {__mode="v"})
    return function(k,colors,plan)
        if not k.g.stamp then return draw(k,colors,plan) end
        local source = sources[k.detail]
        if not source then
            local slots = {}
            for i=1,#colors do slots[i] = i end
            source = Geometry.new()
            draw(Frame.new(source,origin,origin,k.detail),slots,plan)
            sources[k.detail] = source
        end
        k.g:stamp(source,k.x,k.y,k.z,k.yaw,colors)
    end
end

-- Paint on a flank. X is the distance from the centre line, so both sides use the same places along the vehicle.
function Parts.mark(k,side,x,y,z,w,h,color,angle)
    Paint.face(k:at(side*x,0,0,side*90),-side*z,y,0,w,h,color,side*(angle or 0))
end

-- Bright metal around the places where hands and boots meet the paint: height, Z, length, thickness and angle of each.
function Parts.worn(k,side,x,marks)
    for _,m in ipairs(marks) do Parts.mark(k,side,x,m[1],m[2],m[3],m[4],Parts.bare,m[5]) end
end

-- A block with soft edges in the near view.
function Parts.block(k,x,y,z,w,h,d,color,r)
    if k.detail>0 then return k:box(x,y,z,w,h,d,color) end
    k:bevel(x,y,z,w,h,d,color,r)
end

-- A bent tube. It stays round in the near view.
function Parts.rail(k,r,color,points)
    local sides = k.detail==0 and 5 or 3
    for i=1,#points-3,3 do
        k:rod(points[i],points[i+1],points[i+2],points[i+3],points[i+4],points[i+5],r,color,sides)
    end
end

-- A folded sheet that faces local +Z. Each of its slats runs along X and stands out by the depth.
function Parts.slats(k,x,y,z,w,h,depth,count,color)
    local rows = {{},{}}
    for i=0,count*2 do
        for j=1,2 do rows[j][i+1] = {x+(j*2-3)*w/2,y+h*i/count/2,i%2==1 and z+depth or z} end
    end
    Surface.skin(k,rows,color,true)
end

-- A roller shutter on a flank. The lowest bar carries the handle.
function Parts.shutter(k,side,x,z,y,w,h,color)
    local f = k:at(side*x,0,0,side*90)
    Parts.slats(f,-side*z,y,0,w,h,0.012,k.detail==0 and 11 or 2,color)
    if k.detail>0 then return end
    f:box(-side*z,y+0.05,0.02,w,0.1,0.022,Parts.zinc)
    f:rod(-side*z-w*0.32,y+0.06,0.047,-side*z+w*0.32,y+0.06,0.047,0.011,Parts.steel,5)
    f:box(-side*z,y+0.005,0.02,w,0.012,0.03,Parts.seal)
end

-- A round lamp with a dark bezel, a reflector and a shallow front glass. It faces local +Z.
function Parts.lamp(k,x,y,z,r)
    local silver,glass = M.iron+0xaaa698,M.glass+0xc9c6b4
    if k.detail>0 then return k:box(x,y,z,1.8*r,1.8*r,0.03,glass) end
    Surface.turn(k,x,y,z,{
        {-0.01,r*1.22},{0.02,r*1.1,Parts.dark},{0.008,r*0.92,silver},{0.016,0,glass},
    },12)
end

-- A low domed lamp on a rubber collar.
function Parts.beacon(k,x,y,z,color)
    if k.detail>0 then return k:box(x,y+0.06,z,0.12,0.12,0.12,color) end
    k:post(x,y,z,0.085,0.025,Parts.seal,0.075,8)
    k:post(x,y+0.025,z,0.064,0.08,color,0.054,8)
    k:post(x,y+0.105,z,0.054,0.018,color,0.026,8)
end

-- Rubber mirror housing on a bent bracket. The glass looks back along the flank.
function Parts.mirror(k,side,x,y,z)
    local out = side*(x+0.24)
    Parts.block(k,out,y,z+0.03,0.2,0.46,0.1,Parts.dark,0.04)
    if k.detail>0 then return k:rod(side*x,y+0.33,z-0.06,out,y+0.2,z,0.018,Parts.dark,3) end
    k:cord(0.016,Parts.dark,{side*x,y+0.33,z-0.06, out,y+0.3,z, out,y-0.3,z, side*x,y-0.34,z-0.02})
    local glass = k:at(out,y,z-0.021,180)
    Paint.face(glass,0,0.05,0,0.165,0.29,M.glass+0x78868a)
    Paint.face(glass,0,-0.165,0,0.165,0.095,M.glass+0x78868a)
end

return Parts
