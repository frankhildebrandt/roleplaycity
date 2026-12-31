local Frame = require("games.linden.scenery.city.frame")
local M = require("games.linden.scenery.materials")
local Grime = require("games.linden.klint.grime")
local Walk = require("games.linden.klint.sidewalk")
local Profile = require("games.linden.klint.lanes.profile")
local origin = {x=0,y=0,z=0,yaw=0}
local abs = math.abs
local function ignore() end

local function capture(detail)
    local faces,joints = {},{}
    local g = {box=ignore,tube=ignore,oval=ignore}
    function g:triangle(...) faces[#faces+1]={...} end
    function g:joint(x) joints[x]=true end
    return Frame.new(g,origin,origin,detail),faces,joints
end

local function facing(p,t)
    local x,y,z,u,v,w,a,b,c = unpack(p)
    local up = (w-z)*(a-x)-(u-x)*(c-z)
    local street = ((v-y)*(a-x)-(u-x)*(b-y))*t
    assert(up>0 or abs(up)<1e-9 and street>0)
    return up/2
end

-- The cast plate starts behind the dropped kerb. Every rib must close back onto its surface.
local function tactile(s,t,detail)
    local k,faces = capture(detail)
    Walk.draw(k,s,t,42,{{Profile.corner,Profile.past+1}},nil,"tenement")
    local plate,ribs,count,peaks = 0,0,0,{}
    for _,p in ipairs(faces) do
        if p[1]*s<Profile.past and p[3]*t>Profile.corner then
            local area = facing(p,t)
            count=count+1
            assert(math.min(p[2],p[5],p[8])==0.153)
            if detail==1 then
                assert(p[10]==M.pavers+0xc39553)
            else
                assert(detail==0 and p[10]-p[10]%0x1000000==M.concrete)
                if math.max(p[2],p[5],p[8])==0.153 then
                    assert(p[10]==M.concrete+0xc39553)
                    plate=plate+area
                else
                    ribs=ribs+area
                end
            end
            for i=1,7,3 do
                local x,y,z = p[i]*s-Profile.crossing,p[i+1],p[i+2]*t-Profile.road-1.44
                assert(abs(x)<0.75501 and abs(z)<0.22501)
                if y>0.153 then
                    local n = math.floor(z/0.09+0.5)
                    assert(y==0.159 and abs(z-n*0.09)<1e-8)
                    peaks[n]=true
                end
            end
        end
    end
    assert(count==(detail==0 and 32 or detail==1 and 14 or 0))
    if detail==0 then
        assert(abs(plate-1.51*0.45)<1e-8 and abs(ribs-5*1.466*0.052)<1e-8)
        for i=-2,2 do assert(peaks[i]) end
    end
end

-- Check the actual grate at 16 metres. Both ends of the leaf's fold must touch a bar.
local function drain(s,t,seed,style,detail)
    local k,faces = capture(detail)
    Grime.street(k,s,t,seed,style,48)
    if detail>0 then assert(#faces==0) return end
    local signature = {}
    local lo,hi,ridge = math.huge,-math.huge,0
    for _,p in ipairs(faces) do
        if p[1]*s>15.47 and p[1]*s<17.85 and p[2]<0.08 then
            facing(p,t)
            local leaf = p[1]*s<16.51
            for i=1,7,3 do
                local x,y,d = p[i]*s-16,p[i+1],Profile.road-p[i+2]*t
                if leaf then
                    assert(abs(x)<0.52 and d>=0.06 and d<=0.4 and y>=0.048-1e-8)
                    local offset = abs(x-0.11*math.floor(x/0.11+0.5))
                    if abs(y-0.048)<1e-8 then
                        assert(offset<0.025)
                        lo,hi = math.min(lo,d),math.max(hi,d)
                    elseif offset<0.001 then
                        ridge = math.max(ridge,y)
                    end
                else
                    assert(x>=0.52-1e-8 and d>0 and d<0.36 and y>0.035 and y<0.083)
                    assert(abs(y-0.039)<1e-8 or abs(d-0.004)<1e-8)
                end
            end
            signature[#signature+1]=table.concat(p,",")
        elseif p[10]>=M.wear and p[10]<M.wear+0x1000000 then
            for i=1,7,6 do
                local floor = p[i+2]*t<Profile.road-0.175 and Walk.road or 0.035
                assert(abs(p[i+1]-floor)<1e-8 and p[5]>floor)
            end
        end
    end
    if seed%3~=1 then assert(hi-lo>0.09 and ridge>0.06) end
    assert(#signature>=18 and #signature<=32)
    return table.concat(signature,"/")
end

-- Cut the walk twice for driveways. Neither a plant nor a repair may bridge the opening.
local cuts = {{Profile.corner,24},{28,36},{44,48}}
local function pavement(s,t,detail)
    local leaves,heels,tyres,cutsFound = 0,0,0,0
    for seed=1,32 do
        local k,faces,joints = capture(detail)
        Walk.draw(k,s,t,seed,cuts,nil,"tenement")
        local rooted = {}
        for _,p in ipairs(faces) do
            local layer = p[10]-p[10]%0x1000000
            if layer==M.leaves or layer==M.wear or layer==M.asphalt and p[2]>0.15 then
                assert(detail==0)
                facing(p,t)
                if layer==M.leaves then
                    if p[2]==0.15 then
                        assert(joints[p[1]])
                        rooted[p[4]],rooted[p[7]]=p[6],p[9]
                    else
                        assert(rooted[p[1]]==p[3])
                    end
                end
                for i=1,7,3 do
                    local x,y,d = p[i]*s,p[i+1],p[i+2]*t-Profile.road
                    assert(x>=Profile.past and (x<=24 or x>=28 and x<=36 or x>=44 and x<=48))
                    if layer==M.leaves then
                        local rear = d>=1.44 and d<=Profile.slab-Profile.road
                        assert((d>=0.32 and d<=1 or rear) and y>=0.15 and y<0.28)
                        leaves=leaves+1
                    elseif layer==M.wear and y>0.15 then
                        assert(x<Profile.past+2 and d>=1.2 and d<=2)
                        heels=heels+1
                    elseif layer==M.wear then
                        assert(abs(d)<1e-8 and y>0.023 and y<0.149)
                        tyres=tyres+1
                    elseif d<0.32 then
                        assert(abs(d-0.042)<1e-8 and y>0.181)
                        cutsFound=cutsFound+1
                    else
                        assert(d<=Profile.slab-Profile.road and y>0.15)
                    end
                end
            end
        end
    end
    if detail==0 then assert(leaves>0 and heels>0 and tyres>0 and cutsFound>0) end
end

for s=-1,1,2 do
    for t=-1,1,2 do
        local first = drain(s,t,12,"mill",0)
        assert(first==drain(s,t,12,"mill",0) and first~=drain(s,t,12,"quay",0))
        for seed=1,32 do drain(s,t,seed,"mill",0) end
        for detail=0,3 do
            if detail>0 then drain(s,t,12,"mill",detail) end
            tactile(s,t,detail)
            pavement(s,t,detail)
        end
    end
end
