local Frame = require("games.linden.scenery.city.frame")
local M = require("games.linden.scenery.materials")
local Leaves = require("games.linden.klint.homes.leaves")
local residence = require("games.linden.klint.breakers.residence")
require("games.linden.klint.lanes")
require("games.linden.klint.breakers.gardens")
require("games.linden.klint.homes.stock").all()
local origin = {x=0,y=0,z=0,yaw=0}
local min,max,abs = math.min,math.max,math.abs

-- Read the outward rectangles in house coordinates. No lit or furnished panes at this distance.
local function draw(b,detail)
    local mesh = {boxes=0,count=0}
    local function material(color)
        local layer = color-color%0x1000000
        assert(layer~=M.pane and layer~=0x18000000 and (not M.isPane(color) or layer==M.glass),b.address)
    end
    function mesh:box(_,_,_,_,_,_,color)
        material(color)
        assert(detail~=2 or not b.residents or color~=b.palette.glass,b.address.." glass box")
        self.boxes,self.count = self.boxes+1,self.count+12
    end
    function mesh:triangle(x,y,z,u,v,w,a,h,c,color)
        material(color)
        self.count = self.count+1
        if y~=v or h<=y or a~=u or c~=w then return end
        local side = x==u
        local left,right = side and w or x,side and z or u
        local at,from,to = side and x or z,min(left,right),max(left,right)
        for _,q in ipairs(self) do
            if q.side==side and abs(q.at-at)<0.004 and min(q.high,h)>max(q.low,y)+0.001 then
                assert(min(q.to,to)<=max(q.from,from)+0.001,b.address.." overlapping panels")
            end
        end
        self[#self+1] = {side=side,at=at,from=from,to=to,low=y,high=h,out=right>left and 1 or -1,color=color}
    end
    residence(Frame.new(mesh,origin,origin,detail),b)
    return mesh
end

-- Probe the real room outlines, including the offset entrance, high bath windows and recessed decks.
local function check(b,mesh)
    local home,p = b.residents,b.palette
    local function at(side,line,u,y,out)
        for _,q in ipairs(mesh) do
            if q.side==side and q.out==out and abs(q.at-line)<0.001
                and q.from<=u and q.to>=u and q.low<y and q.high>y then return q.color end
        end
    end
    for n=0,home.top do
        local y = home.heights[n]
        for _,f in ipairs(home.outline(n)) do
            local side = f.upright or false
            assert(at(side,f.at,(f.from+f.to)/2,y+1.3,f.out),b.address.." open wall")
            for _,o in ipairs(home.plans[n].openings) do
                if o.face==f.name then
                    local height = home.y-b.y+(o.low+o.high)/2
                    assert(at(side,f.at,o.at,height,f.out)==p.glass,b.address.." window")
                    if f.space.kind=="bath" then
                        assert(at(side,f.at,o.at,y+1,f.out)==p.stone,b.address.." bath sill")
                    end
                end
            end
        end
        if n>0 then
            local front = home.form.decks[n].z2-0.02
            assert(at(false,front,0,y+home.y-b.y+1.07,1)==p.metal,b.address.." railing")
        end
        if n==1 and home.form.name=="pier" then
            local pier = home.form.blocks[1]
            for i=-1,1 do
                local u = pier.x+i*pier.w*0.45
                assert(at(false,home.form[n].z2,u,y+1.3,1)==p.stone,b.address.." split pier")
            end
        end
    end
    for _,d in ipairs(home.plans[0].doors) do
        if d.style=="house" then
            assert(at(false,d.z,d.x,1.3,1)==Leaves.tint(home,d),b.address.." door")
            assert(at(false,d.z,d.x+d.width/2+0.24,1.3,1)==p.wood,b.address.." door surround")
        end
    end
    local wing = -home.form.side*(b.w+3.58)/4
    local front = b.d/2-(b.garage and 0 or 0.18)
    assert(at(false,front,wing,1.3,1)==(b.garage and p.metal or p.wood),b.address.." wing")
end

local lived,closed,extra = 0,0,0
for _,b in ipairs(require("games.linden.klint.oldtown").houses) do
    if b.home=="villa" then
        local mesh,far = draw(b,2),draw(b,3)
        if b.residents then
            check(b,mesh)
            assert(mesh.boxes<far.boxes and mesh.count<2*far.count,b.address)
            lived,extra = lived+1,extra+mesh.count-far.count
        else
            assert(mesh.boxes==far.boxes and mesh.count==far.count,b.address)
            closed = closed+1
        end
    end
end
assert(lived>0 and closed>0)
print(("PASS Breakers L2 · %d occupied, %d unchanged, %+d triangles"):format(lived,closed,extra))
