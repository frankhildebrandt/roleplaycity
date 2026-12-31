-- Aftercut's open record crate, seen from the floor on +Z and from the decks on -Z.
local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local shell,rim = M.wear+0x26303d,M.iron+0x434b54
local paper,vinyl,groove = 0xb69b77,M.lacquer+0x12131c,M.lacquer+0x39374b
local Jacket = {}
Jacket.__index = Jacket

-- Turn the artwork, vinyl and folds about the same bottom edge.
function Jacket:tri(a,b,d, u,v,t, i,j,l, ink)
    local x,y,z,c,s = self.x,self.y,self.z,self.c,self.s
    self.k:tri(x+a,y+b*c-d*s,z+b*s+d*c, x+u,y+v*c-t*s,z+v*s+t*c, x+i,y+j*c-l*s,z+j*s+l*c, ink)
end

function Jacket:fold(a,b,u,v)
    self:tri(a,0,b, u,0,v, u,self.h,v, self.color)
    self:tri(a,0,b, u,self.h,v, a,self.h,b, self.color)
end

-- A cutaway pocket shows the upper half of the record, down to the centre label.
local function pocket(f)
    local x,y = math.cos(0.14),-math.sin(0.14)
    for i=1,16 do
        local a = i*(math.pi+0.28)/16-0.14
        local u,v = math.cos(a),math.sin(a)
        f:tri(0,0.164,0, x*0.15,0.164+y*0.15,0, u*0.15,0.164+v*0.15,0, vinyl)
        f:tri(0,0.164,0.001, x*0.05,0.164+y*0.05,0.001, u*0.05,0.164+v*0.05,0.001, 0xc06342)
        if i>=4 and i<=6 or i>=11 and i<=13 then
            local r = i<8 and 0.135 or 0.112
            local t = r+0.003
            f:tri(x*r,0.164+y*r,0.001, x*t,0.164+y*t,0.001, u*r,0.164+v*r,0.001, groove)
            f:tri(x*t,0.164+y*t,0.001, u*t,0.164+v*t,0.001, u*r,0.164+v*r,0.001, groove)
        end
        x,y = u,v
    end
    Paint.face(f,0,0.164,0.002,0.007,0.007,vinyl,45)
    Paint.face(f,0,0.079,0.003,0.316,0.158,0x236868)
    f:tri(-0.158,0.158,0.003, -0.062,0.158,0.003, -0.158,0.304,0.003, 0x236868)
    f:tri(0.062,0.158,0.003, 0.158,0.158,0.003, 0.158,0.304,0.003, 0x9c4844)
    f:tri(-0.158,0.303,0.004, -0.158,0.282,0.004, -0.138,0.272,0.004, paper)
    f:tri(0.158,0.189,0.004, 0.154,0.225,0.004, 0.151,0.214,0.004, paper)
end

-- The lowest corner of the tilted paper rests on the 14 mm crate floor.
local function sleeve(k,x,z,angle,h,color,open)
    local c,s = math.cos(math.rad(angle)),math.sin(math.rad(angle))
    local t = open and 0.003 or 0.002
    local y,w = 0.014+t*math.abs(s),h/2
    local f = setmetatable({k=k,x=x,y=y,z=z,c=c,s=s,h=h,color=color},Jacket)
    f:fold(w,t,w,-t)
    f:fold(w,-t,-w,-t)
    f:fold(-w,-t,-w,t)
    if open then
        Paint.face(f,0,w,-0.002,h,h,color)
        pocket(f)
    else
        f:fold(-w,t,w,t)
        Paint.sheet(f,0,h,0,h,2*t,paper)
    end
end

-- The open slats leave room for a hand. The paint has rubbed off under the fingers.
return function(k)
    k:box(0,0.007,0,0.384,0.014,0.3,shell)
    for s=-1,1,2 do
        k:box(s*0.184,0.086,0,0.016,0.144,0.3,shell)
        k:box(0,0.051,s*0.143,0.352,0.074,0.014,shell)
        k:box(0,0.144,s*0.143,0.352,0.028,0.018,rim)
    end
    Paint.face(k,-0.017,0.133,0.153,0.072,0.004,0x787777,-1)
    Paint.face(k,0.047,0.134,0.153,0.029,0.003,0x77706a,5)
    sleeve(k,-0.005,-0.081,-19,0.326,0x596687)
    sleeve(k,0.007,-0.073,-14,0.319,0x8e4845)
    sleeve(k,-0.008,-0.061,-12,0.316,0xb17b3d)
    sleeve(k,0.004,-0.049,-10,0.315,0x28555a)
    sleeve(k,-0.004,-0.037,-5,0.313,0x795b78)
    sleeve(k,0.006,0.036,6,0.319,0x9b563f)
    sleeve(k,-0.009,0.055,9,0.319,0x394467)
    sleeve(k,0.008,0.066,14,0.317,0xb78645)
    sleeve(k,0,0.078,20,0.316,0x648f85,true)
end
