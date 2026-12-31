-- Runs with plain LuaJIT. A stand-in moves the real joints and the skin of both hands.
if not ... then package.path = "./?.lua;./?/init.lua;" .. package.path end
local Double = require("tests.skinned_double")
local silent = {__index=function() return function() end end}
Rig = Double.Rig
for _,name in ipairs({"Surface","SkinBatch","Geometry","SheerMap","StrapBed"}) do
    _G[name] = {new=function() return setmetatable({},silent) end}
end
local Game = require("games.linden")
local Avatar = require("games.linden.avatar")
local Sites = require("games.linden.klint.clubs.sites")
local Bartenders = require("games.linden.klint.clubs.bartenders")
local DJs = require("games.linden.klint.clubs.djs")
local Fixtures = require("games.linden.scenery.fixtures")
local Look = require("games.linden.character.look")

-- "walks" lead past the bartender. "front" and "plinth" are the cabinet faces above and below 0.2 m.
-- "things" stand upright on the counter as {x, z, half width, half depth}, all relative to the threshold.
local bars = {
    rubyrooms={front=-4.625,plinth=-4.57,
        walks={{-5.45,-0.99,-5.45,-3.2},{-5.45,-3.2,-5.45,-4.9},{-5.06,-0.97,-5.06,-2.36}},
        things={{-4.12,-3.2,0.295,0.468},{-4.28,-4.26,0.046,0.046},{-4.28,-4.43,0.046,0.046},{-4.28,-4.6,0.046,0.046}}},
    aftercut={front=-5.105,plinth=-5.05,
        walks={{-5.74,-1.2,-5.74,-4.8},{-5.94,-4.8,-5.94,-7},{-5.46,-1.2,-5.46,-3.96}},
        things={{-4.6,-4.8,0.295,0.468}}},
    velvetfinch={front=-15.22,plinth=-15.145,
        walks={{0,-16.1,-4.05,-16.1},{-4.05,-16.1,-5.4,-16.1},{0,-15.71,-3.21,-15.71}},
        things={{-3.36,-14.94,0.07,0.07},{-4.05,-14.62,0.069,0.069}}},
}

-- Measured on the drawn models, right of the DJ and ahead: the middle of the record and both controls, the latter as
-- {right, ahead, half width, half depth}. "desk" is the face of the booth.
local decks = {
    rubyrooms={record={0.176,0.59},controls={{0.025,0.448,0.021,0.021},{0.176,0.59,0.157,0.157}},desk=0.25},
    aftercut={record={0.086,0.67},controls={{-0.312,0.61,0.0275,0.0135},{-0.312,0.451,0.019,0.019}},desk=0.29},
    velvetfinch={record={-0.194,0.66},controls={{0.327,0.58,0.0275,0.0135},{0.327,0.421,0.019,0.019}},desk=0.315},
}

local function near(a,b,limit,message)
    assert(math.abs(a-b)<=limit,("%s: %.4f instead of %.4f"):format(message,a,b))
end

-- Count what each pass hands to the renderer.
local function recorder()
    local seen = {pose=0,contact=0,draw=0}
    local pass = {seen=seen}
    function pass:visible() return true end
    for name in pairs(seen) do pass[name] = function() seen[name] = seen[name]+1 end end
    return setmetatable(pass,silent)
end

-- Walk in small steps with the full width of a player, there and back alike.
local function walkway(world,o,walk,name)
    local x,z,u,w = unpack(walk)
    for i=0,40 do
        local t = i/40
        assert(not world:blocked(o.x+x+(u-x)*t,o.z+z+(w-z)*t,Game.radius),name.." has no way past")
    end
end

-- The post is solid by itself. No other body, shelf or counter reaches into it.
local function presence(world,set,site,bar)
    local a,own = set.actor
    assert(world:blocked(a.x,a.z,0.01),a.name.." is not solid")
    for _,box in ipairs(world.grid:at(a.x,a.z).solids) do
        if box.x==a.x and box.z==a.z and box.w==0.38 then
            assert(not own,"Two bodies at one post")
            own = box
        elseif box.y and box.y<1.7 then
            local gap = math.max(math.abs(box.x-a.x)-(box.rx or box.w/2),math.abs(box.z-a.z)-(box.rz or box.d/2))-0.19
            assert(gap>0.02,("%s stands %.3f m inside furniture"):format(a.name,-gap))
        end
    end
    assert(own)
    for _,walk in ipairs(bar.walks) do walkway(world,site.origin,walk,site.name) end
end

-- Read the drawn vertices of a part and the joint which moves each of them most.
local function points(pose,path,name)
    local all = Double.skin(Rig.new(path),name)
    for _,p in ipairs(all) do
        local most = p[4]
        for i=5,#p do if p[i].weight>most.weight then most = p[i] end end
        p.joint = pose[most.name].name
    end
    return all
end

local function skins(avatar)
    local hands = points(avatar.pose,("assets/characters/%s.glb"):format(avatar.look.body==1 and "male" or "female"),"skinHands")
    local clothes = {}
    for _,part in ipairs(avatar.parts) do
        local name = part.mesh.name
        if name:match("^top%d") or name:match("^openCoat%d") or name:match("^bottom%d") or name:match("^shoe")
            or name:match("^upper%d") or name:match("^jacket%d") or name:match("^trousers%d") then
            for _,p in ipairs(points(avatar.pose,part.mesh.path,name)) do
                if not (p.joint:match("arm") or p.joint:match("hand") or p.joint:match("clavicle")) then
                    clothes[#clothes+1] = p
                end
            end
        end
    end
    return hands,clothes
end

-- Follow a vertex through its weighted joints into the room.
local function place(m,p)
    local x,y,z = 0,0,0
    for i=4,#p do
        local u,v,w = m.pose:point(m.pose[p[i].name].name,p[1],p[2],p[3])
        x,y,z = x+u*p[i].weight,y+v*p[i].weight,z+w*p[i].weight
    end
    local c,s,k = math.cos(m.yaw),math.sin(m.yaw),m.scale
    return m.x+(x*c+z*s)*k,m.ground+m.offset+y*k,m.z+(z*c-x*s)*k
end

local function joint(m,name,ahead)
    local x,y,z = m.pose:pivot(name)
    return place(m,{x,y,z+(ahead or 0),{name=name,weight=1}})
end

-- Both hands lie on the counter or on the cloth, never in it, and keep clear of the taps and the glasses.
local function hands(set,o,bar,all)
    local m,work,low = set.avatar.motion,set.work,{l=9,r=9}
    for _,p in ipairs(all) do
        local x,y,z = place(m,p)
        local side = p.joint:match("_([lr])$")
        low[side] = math.min(low[side],y)
        for _,thing in ipairs(bar.things) do
            assert(math.abs(x-o.x-thing[1])>thing[3] or math.abs(z-o.z-thing[2])>thing[4],set.actor.name.." grips a thing")
        end
    end
    local cloth = work.fold and work.fold.height or 0
    near(low.l,work.left.y,0.0015,set.actor.name.." left hand")
    if work.right.roll==0 then
        near(low.r,work.right.y,0.0015,set.actor.name.." right hand")
    end
    assert(low.r>set.post.top+cloth-0.0015,set.actor.name.." reaches into the counter")
end

-- The folded cloth stays between the things on the counter, too.
local function cloth(set,o,bar)
    local fold,a = set.work.fold,set.actor
    if not fold then return end
    local c,s = math.cos(a.yaw+fold.turn),math.sin(a.yaw+fold.turn)
    local x,z = a.x+fold.x*math.cos(a.yaw)-fold.z*math.sin(a.yaw),a.z-fold.x*math.sin(a.yaw)-fold.z*math.cos(a.yaw)
    for _,corner in ipairs({{-1,-1},{1,-1},{-1,1},{1,1},{1,0},{-1,0}}) do
        local u,w = 0.108*corner[1],0.079*corner[2]
        local px,pz = x+u*c+w*s-o.x,z+w*c-u*s-o.z
        for _,thing in ipairs(bar.things) do
            assert(math.abs(px-thing[1])>thing[3] or math.abs(pz-thing[2])>thing[4],a.name.." pushes the cloth into a thing")
        end
    end
end

-- The body and its clothes stop in front of the cabinet, and the soles stay on the floor.
local function body(set,o,bar,all)
    local m,a,low = set.avatar.motion,set.actor,9
    local across = math.abs(math.cos(a.yaw))>0.5 and a.z-o.z or a.x-o.x
    local front,plinth = bar.front-across,bar.plinth-across
    for _,p in ipairs(all) do
        local x,y,z = place(m,p)
        low = math.min(low,y)
        local ahead = -(x-a.x)*math.sin(a.yaw)-(z-a.z)*math.cos(a.yaw)
        if y<set.post.top then
            assert(ahead<(y<0.2 and plinth or front),("%s stands in the counter by %.3f at %.2f"):format(a.name,ahead,y))
        end
    end
    near(low,0.01,0.012,a.name.." soles")
end

local function reach(set)
    local pose = set.avatar.pose
    for _,side in ipairs({"_l","_r"}) do
        local at = {}
        for i,joint in ipairs({"upperarm","lowerarm","hand"}) do at[i] = {pose:point(joint..side,pose:pivot(joint..side))} end
        local function span(p,q) return math.sqrt((p[1]-q[1])^2+(p[2]-q[2])^2+(p[3]-q[3])^2) end
        local bent = span(at[1],at[3])/(span(at[1],at[2])+span(at[2],at[3]))
        assert(bent<0.985,("%s stretches an arm to %.3f"):format(set.actor.name,bent))
    end
end

-- Fingertips rest on the record or on a control whenever a hand is down. The tone arm keeps its room.
local function decked(set,deck,all,used)
    local a,work,touch,low = set.actor,set.work,{},{l=9,r=9}
    local mx,mz = unpack(deck.record)
    for _,p in ipairs(all) do
        local x,y,z = place(set.avatar.motion,p)
        local dx,dz,c,s = x-a.x,z-a.z,math.cos(a.yaw),math.sin(a.yaw)
        local right,ahead,side = dx*c-dz*s,-dx*s-dz*c,p.joint:match("_([lr])$")
        assert(not (y<set.record+0.049 and right>mx+0.183 and right<mx+0.25 and math.abs(ahead-mz)<0.18),
            a.name.." bends the tone arm")
        low[side] = math.min(low[side],y)
        touch[#touch+1] = {side=side,right=right,ahead=ahead,y=y}
    end
    for side,hand in pairs({l=work.left,r=work.right}) do near(low[side],hand.y,0.0015,a.name.." hand "..side) end
    local cue,mix = "r","l"
    if work[set.deck.cue]==work.left then cue,mix = mix,cue end
    for _,p in ipairs(touch) do
        if p.y<low[p.side]+0.002 then
            if p.side==cue and p.y<set.record+0.002 then
                assert((p.right-mx)^2+(p.ahead-mz)^2<0.157^2,a.name.." cues beside the record")
                used.record = true
            end
            for i,c in ipairs(deck.controls) do
                local height = set.deck[i==1 and "from" or "to"][2]
                if p.side==mix and p.y<height+0.002 and math.abs(p.right-c[1])<c[3] and math.abs(p.ahead-c[2])<c[4] then
                    used[i] = true
                end
            end
        end
    end
    assert(low[cue]>set.record-0.0015 and low[mix]>math.min(set.deck.from[2],set.deck.to[2])-0.0015)
end

-- A set of forty seconds covers every touch and every change between the controls.
local function performance(djs,set,site,deck)
    local a,pass,used = set.actor,recorder(),{}
    local handSkin,clothes
    set.record = site.dj.platter
    for frame=0,40*30 do
        djs:draw(pass,{x=a.x+2,y=1.7,z=a.z},200+frame/30)
        if not handSkin then handSkin,clothes = skins(set.avatar) end
        if frame%11==0 and frame>30 then
            decked(set,deck,handSkin,used)
            reach(set)
            if frame%88==0 then
                for _,p in ipairs(clothes) do
                    local x,y,z = place(set.avatar.motion,p)
                    assert(y>0.9 or -(x-a.x)*math.sin(a.yaw)-(z-a.z)*math.cos(a.yaw)<deck.desk,a.name.." stands in the desk")
                end
            end
        end
    end
    assert(used.record and used[1] and used[2],a.name.." never touches the record and both controls")
end

-- Angle between the nose and a point in the room.
local function gaze(set,x,y,z)
    local m = set.avatar.motion
    local ax,ay,az = joint(m,"head")
    local bx,by,bz = joint(m,"head",-1)
    local dx,dy,dz = bx-ax,by-ay,bz-az
    local u,v,w = x-ax,y-ay,z-az
    return math.deg(math.acos((dx*u+dy*v+dz*w)/math.sqrt((dx*dx+dy*dy+dz*dz)*(u*u+v*v+w*w))))
end

-- Work alone first. Then a guest steps up to the counter, a little to the right.
local function shift(bartenders,set,site,bar)
    local a,pass = set.actor,recorder()
    local c,s = math.cos(a.yaw),math.sin(a.yaw)
    local guest = {motion={x=a.x+0.35*c-1.5*s,z=a.z-0.35*s-1.5*c,eyeY=1.62,ground=0}}
    local handSkin,clothes
    local alone,met,fixed = {},{},nil
    for frame=0,90*30 do
        local time = 200+frame/30
        bartenders:draw(pass,{x=a.x+2,y=1.7,z=a.z},time,frame>45*30 and {guest} or nil)
        if not handSkin then handSkin,clothes = skins(set.avatar) end
        if frame%23==0 and frame>60 then
            hands(set,site.origin,bar,handSkin)
            cloth(set,site.origin,bar)
            reach(set)
            if frame%92==0 then body(set,site.origin,bar,clothes) end
            local x,_,z = joint(set.avatar.motion,"hand_l")
            fixed = fixed or {x,z}
            near(x,fixed[1],0.002,a.name.." slides the resting hand")
            near(z,fixed[2],0.002,a.name.." slides the resting hand")
            local angle = gaze(set,guest.motion.x,1.62,guest.motion.z)
            if set.watch>0.95 and frame>47*30 then met[#met+1] = angle end
            if set.watch<0.05 then alone[#alone+1] = angle end
        end
    end
    assert(#met>5 and #alone>5,a.name.." never changes the view")
    for _,angle in ipairs(met) do assert(angle<22,a.name.." looks past the guest") end
    table.sort(alone)
    assert(alone[math.ceil(#alone/2)]>25,a.name.." stares while working")
end

-- The mirror and the main pass of one frame share a pose. Nobody works in an empty district.
local function passes()
    local bartenders = Bartenders.new()
    local a,animate,steps = bartenders[1].actor,Avatar.animate,0
    function Avatar.animate(...)
        steps = steps+1
        return animate(...)
    end
    local eye,mirror,main = {x=a.x+2,y=1.7,z=a.z},recorder(),recorder()
    bartenders:draw(mirror,eye,1,{})
    bartenders:draw(main,eye,1,{})
    assert(steps==1 and mirror.seen.pose==1 and main.seen.pose==1)
    assert(mirror.seen.contact==2 and main.seen.contact==2 and main.seen.draw==1)
    local far = recorder()
    bartenders:draw(far,{x=a.x+31,y=1.7,z=a.z},2,{})
    assert(steps==1 and far.seen.pose+far.seen.contact+far.seen.draw==0)
    Avatar.animate = animate
    local start = os.clock()
    for i=1,2000 do bartenders:draw(main,eye,10+i/60,{}) end
    return (os.clock()-start)/2
end

local world = require("engine.world").new(Game.layout)
local bartenders,djs,outfits = Bartenders.new(),DJs.new(),{}
assert(#bartenders==3 and #Fixtures.new().bartenders==3)
for i,site in ipairs(Sites) do
    local set = bartenders[i]
    local code = set.actor.state.look
    local look = Look.decode(code)
    assert(Look.encode(look)==code and look.top>1 and look.bottom>1 and look.shoeCut>1)
    for _,field in ipairs({"top","bottom","shoeCut","hair"}) do
        local key = field..look[field]
        assert(not outfits[key],"Two bartenders share "..key)
        outfits[key] = true
    end
    presence(world,set,site,bars[site.id])
    shift(bartenders,set,site,bars[site.id])
    performance(djs,djs[i],site,decks[site.id])
end
print(("Klint clubs · 3 bartenders and 3 DJs with hands on their work, clear walkways and shared passes, %.2f ms per frame"):format(passes()))
