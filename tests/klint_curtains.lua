if not ... then package.path = "./?.lua;./?/init.lua;" .. package.path end
local Frame = require("games.linden.scenery.city.frame")
local Ruby = require("games.linden.klint.clubs.ruby")
local Sites = require("games.linden.klint.clubs.sites")
local drape = require("games.linden.klint.clubs.velvet")
local budgets = {[0]={sheet=4200,total=110000},{sheet=760,total=16000}}
local stage = Ruby.stage

-- Record both sheets on the stage frame, apart from everything else the club draws around them.
local function record(detail)
    local g,wings,all,cords = {},{},0,{}
    local wing
    local function place(x,y,z) return {x-stage.x,y,z-stage.z} end
    function g:triangle(x,y,z,u,v,w,a,b,c)
        all = all+1
        if wing then wing[#wing+1] = {place(x,y,z),place(u,v,w),place(a,b,c)} end
    end
    function g:tube(x,y,z,u,v,w,r,tip,n)
        all = all+n*(tip>0 and 4 or 2)
        cords[#cords+1] = {a=place(x,y,z),b=place(u,v,w),r=math.max(r,tip)}
    end
    function g:box() all = all+12 end
    function g:triangles() return all end
    function g:smooth(degrees) if wing then wing.smooth = degrees end end
    function g:vertexCount() return 3*all end
    g.oval,g.joint,g.hem,g.flag = g.box,g.box,g.triangles,g.triangles
    local tied = drape.tied
    function drape.tied(k,side,p,tint)
        -- The doorway curtains are drawn by the same loom, but only the stage has this much cloth.
        if p.cloth~=2 then return tied(k,side,p,tint) end
        wing = {side=side,plan=p}
        tied(k,side,p,tint)
        wings[#wings+1],wing = wing,nil
    end
    local first = all
    Ruby.draw(Frame.new(g,{x=0,z=0},{x=0,y=0,z=0,yaw=0},detail),Sites["7 East Cut Avenue"])
    drape.tied = tied
    return wings,all-first,cords
end

local function key(p) return ("%.5f/%.5f/%.5f"):format(p[1],p[2],p[3]) end

local function normal(t)
    local a,b,c = unpack(t)
    local u,v,w,x,y,z = b[1]-a[1],b[2]-a[2],b[3]-a[3],c[1]-a[1],c[2]-a[2],c[3]-a[3]
    local nx,ny,nz = v*z-w*y,w*x-u*z,u*y-v*x
    local area = math.sqrt(nx*nx+ny*ny+nz*nz)
    assert(area>1e-7,"Collapsed cloth")
    return {nx/area,ny/area,nz/area}
end

-- Side edges and hems bridge the two faces, so two of their corners lie straight behind each other.
local function isRim(t)
    for i=1,3 do
        local a,b = t[i],t[i%3+1]
        if a[1]==b[1] and a[2]==b[2] then return true end
    end
end

-- Back faces are culled. Each edge needs one neighbour in the opposite direction, except inside the valance beam.
local function closed(wing)
    local edges = {}
    for _,t in ipairs(wing) do
        t.normal = normal(t)
        for i=1,3 do
            local id = key(t[i]).."|"..key(t[i%3+1])
            assert(not edges[id],"Cloth folded onto itself")
            edges[id] = t
        end
    end
    local open,sharpest = 0,1
    for _,t in ipairs(wing) do
        for i=1,3 do
            local a,b = t[i],t[i%3+1]
            local other = edges[key(b).."|"..key(a)]
            if other then
                -- Hems and side edges may turn sharply. Both faces of the sheet have to stay soft.
                if not isRim(t) and not isRim(other) then
                    local n,m = t.normal,other.normal
                    local bend = n[1]*m[1]+n[2]*m[2]+n[3]*m[3]
                    sharpest = math.min(sharpest,bend)
                end
            else
                assert(a[2]==wing.plan.top and b[2]==wing.plan.top,"Open edge below the beam")
                open = open+1
            end
        end
    end
    assert(open>0)
    return math.deg(math.acos(sharpest))
end

-- Compare with the collider and the straight wings that the audience used to look past.
local function placement(wing)
    local p,lowest,highest = wing.plan,math.huge,-math.huge
    for _,t in ipairs(wing) do
        for _,v in ipairs(t) do
            local x,y,z = v[1]*wing.side,v[2],v[3]
            lowest,highest = math.min(lowest,y),math.max(highest,y)
            assert(x<3.55 and z>1.48 and z<1.86,"Cloth leaves the portal")
            if y<=p.tie then assert(x>2.81 and x<3.45,"Cloth outside its collider") end
            local before = y>1.4 and 2.92-0.72*(y-1.4)/2.06 or 2.714+0.206*(y-stage.y)/(1.4-stage.y)
            assert(x>before-0.001,("Leading edge %.3f instead of %.3f at %.2f m"):format(x,before,y))
            if math.abs(y-p.tie)<0.001 then
                local u,w = (x-p.x)/(p.grip+0.024),(z-p.z+0.004)/0.098
                assert(u*u+w*w<1.02,"The cord cuts through the cloth")
            end
        end
    end
    assert(lowest>stage.y+0.005 and lowest<stage.y+0.03,"Hem off the stage floor")
    assert(highest>3.3 and highest<3.74,"Heading outside the beam")
end

-- Tiebacks, hooks, tassels and poles stay above the stage and within the same collider.
local function holders(cords)
    local count = 0
    for _,cord in ipairs(cords) do
        local x,z = math.abs(cord.a[1]),cord.a[3]
        if x>2.8 and x<3.5 and z>1.4 and z<1.86 and math.abs(cord.b[1])<3.5 and cord.r<0.05 then
            for _,v in ipairs({cord.a,cord.b}) do
                assert(math.abs(v[1])+cord.r<3.45 and v[3]-cord.r>1.48 and v[3]+cord.r<1.86,"Holder in the way")
                assert(v[2]>=stage.y,"Holder below the stage")
            end
            count = count+1
        end
    end
    assert(count>20,"Missing holders")
end

local counts = {}
for detail=0,1 do
    local wings,total,cords = record(detail)
    assert(#wings==2 and wings[1].side== -wings[2].side)
    for _,wing in ipairs(wings) do
        assert(#wing<=budgets[detail].sheet,"Sheet budget "..#wing)
        local bend = closed(wing)
        if detail==0 then assert(wing.smooth and bend<wing.smooth,("Hard crease of %.0f degrees"):format(bend)) end
        placement(wing)
    end
    assert(#wings[1]==#wings[2] and total<=budgets[detail].total,"Ruby budget "..total)
    holders(cords)
    -- The two wings share a cut but not their folds.
    local distinct = 0
    for i,t in ipairs(wings[1]) do
        local a,b = t[1],wings[2][i][1]
        if math.abs(a[1]+b[1])+math.abs(a[3]-b[3])>0.004 then distinct = distinct+1 end
    end
    assert(distinct>#wings[1]/2,"Mirrored folds "..distinct)
    counts[detail] = ("%d + %d of %d"):format(#wings[1],#wings[2],total)
end
print(("Ruby Rooms · stage curtains closed on both faces, triangles %s near and %s far"):format(counts[0],counts[1]))
