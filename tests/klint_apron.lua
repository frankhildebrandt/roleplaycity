local Street = require("games.linden.klint.streets")
local Walk = require("games.linden.klint.sidewalk")
local Profile = require("games.linden.klint.lanes.profile")
local M = require("games.linden.scenery.materials")
local Terrain = require("games.linden.island.terrain")
local Sound = require("games.linden.sound.ground")
local world = require("engine.world").new(require("games.linden").layout)
local bounds = require("games.linden.klint.plan").bounds
local road,corner = Profile.road,Profile.corner
local slab,wall,past = Profile.slab,Profile.wall,Profile.past
local function ignore() end
local mesh = {tube=ignore,joint=ignore,oval=ignore}
local min,max,abs = math.min,math.max,math.abs
local dry = {snow=0,moisture=0}

-- Collect everything a foot could rest on around the corner, seen from the two street centrelines.
function mesh:triangle(x,y,z,u,v,w,a,b,c)
    local ny = (w-z)*(a-x)-(u-x)*(c-z)
    if ny>1e-9 then self.faces[#self.faces+1] = {x,y,z,u-x,w-z,a-x,c-z,ny,v-y,b-y} end
end

function mesh:box(x,y,z,w,h,d,_,yaw)
    if h>0.2 then return end
    if yaw and abs(math.sin(yaw))>0.5 then w,d=d,w end
    self.boxes[#self.boxes+1] = {x-w/2,x+w/2,z-d/2,z+d/2,y+h/2}
end

-- Highest visible face below knee height, in the coordinates of the tile.
function mesh:top(x,z)
    local top
    for _,f in ipairs(self.faces) do
        local dx,dz = x-f[1],z-f[3]
        local s,t = (dz*f[6]-dx*f[7])/f[8],(dx*f[5]-dz*f[4])/f[8]
        if s>=-1e-7 and t>=-1e-7 and s+t<=1+1e-7 then
            local y = f[2]+s*f[9]+t*f[10]
            if y<0.4 then top = max(top or y,y) end
        end
    end
    for _,b in ipairs(self.boxes) do
        if x>=b[1] and x<=b[2] and z>=b[3] and z<=b[4] and b[5]<0.4 then top = max(top or b[5],b[5]) end
    end
    return top
end

-- Clear of the lamp post, the rounded kerb and both flares of the dropped crossing carry a foot exactly where they are drawn.
local function kerb(cell,walk,detail)
    for u=road+0.05,past-0.05,0.17 do
        for v=road+0.05,slab-0.05,0.17 do
            local post = abs(u-Profile.lamp)<0.5 and abs(v-Profile.lamp)<0.5
            if not post and (u>corner or (corner-u)^2+(corner-v)^2<(corner-road-0.05)^2) then
                for _,p in ipairs({walk.row and {u,v},walk.column and {v,u}}) do
                    local x,z = (24-p[1])*cell.sx,(24-p[2])*cell.sz
                    local lift = Walk.lift(cell.x+x,cell.z+z)
                    local top = mesh:top(x,z)
                    assert(top and abs(top-lift)<0.012,("Kerb off by %.3f m, LOD %d at %.2f, %.2f")
                        :format((top or 0)-lift,detail,cell.x+x,cell.z+z))
                end
            end
        end
    end
end

local corners,strips,set = 0,0,0
world.grid:visit(bounds.left,bounds.top,bounds.right,bounds.bottom,function(cell)
    local walk = Walk.at(cell.x,cell.z)
    if not walk or not walk.apron then return end
    local function at(u,v) return (24-u)*cell.sx,(24-v)*cell.sz end
    for detail=0,2 do
        mesh.faces,mesh.boxes = {},{}
        Street.draw(mesh,cell,detail)
        local function check(u,v)
            local x,z = at(u,v)
            local gx,gz = cell.x+x,cell.z+z
            local lift,material = Walk.surface(gx,gz)
            -- The mouth of an expressway ramp crosses the walk and is drawn with the ramp.
            if material==M.road then return lift end
            local top = mesh:top(x,z)
            local where = ("LOD %d at %.2f, %.2f"):format(detail,gx,gz)
            assert(top,"Open ground, "..where)
            assert(lift>0 and abs(top-lift)<0.006,("Step of %.3f m, %s"):format(top-lift,where))
            -- Doorways in the wall already stand on the floor of the house.
            if detail==0 and not world:blocked(gx,gz,0.01) and not Terrain.floor(gx,gz) then
                assert(Terrain.height(gx,gz)>=lift and Sound(world,gx,gz,lift,0,true,dry)=="paving",where)
            end
            return lift
        end
        if detail<2 then kerb(cell,walk,detail) end
        -- The L between both walks and the house corner belongs to one continuous slope.
        for i=0,20 do
            local d = slab+0.05+(past-slab)*i/20
            for _,e in ipairs({slab+0.05,slab+0.5,slab+1,wall-0.05}) do
                local a,b = check(d,e),check(e,d)
                assert(abs(a-b)<1e-7 and abs(a-Walk.slope(min(d,e)))<1e-7)
            end
        end
        for _,p in ipairs(walk.flanks) do
            for i=1,19 do
                local along = p.from+(p.finish-p.from)*i/20
                for _,t in ipairs({0.1,0.5,0.9}) do
                    local depth = wall+(p.depth-wall)*t
                    if p.axis=="row" then check(along,depth) else check(depth,along) end
                end
            end
        end
    end
    -- No sliver of ground stays open between the apron and a house standing just behind it.
    for _,b in ipairs(cell.houses) do
        local u = 24-(b.x-cell.x)*cell.sx-b.w/2
        if u<=wall+2 and 24-(b.z-cell.z)*cell.sz-b.d/2==wall then
            local x,z = at(u+0.15,wall+3)
            if u>wall and world:blocked(cell.x+x,cell.z+z,0.01) then
                x,z = at((wall+u)/2,wall+3)
                assert(Walk.lift(cell.x+x,cell.z+z)>0,("Gravel beside %s"):format(b.address or cell.x))
                set = set+1
            end
        end
    end
    corners,strips = corners+1,strips+#walk.flanks
end)
assert(corners==228 and strips>150 and set>100)
print(("Klint · %d corners on one slope, %d strips up to the walls, %d houses set back"):format(corners,strips,set))
