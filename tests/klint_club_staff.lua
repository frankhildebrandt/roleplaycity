-- Runs with plain LuaJIT. A stand-in moves the real joints and the skin of both hands.
if not ... then package.path = "./?.lua;./?/init.lua;" .. package.path end
local Double = require("tests.skinned_double")
local Surface = require("tests.drawn_surface")
local renderer = Double.stage()
local Game = require("games.linden")
local Clubs = require("games.linden.klint.clubs")
local Sites = require("games.linden.klint.clubs.sites")
local Bartenders = require("games.linden.klint.clubs.bartenders")
local DJs = require("games.linden.klint.clubs.djs")
local Fixtures = require("games.linden.scenery.fixtures")
local Look = require("games.linden.character.look")

local world = require("engine.world").new(Game.layout)

-- "walks" lead past the bartender. "front" and "plinth" are the cabinet faces above and below 0.2 m.
-- "things" stand upright on the counter as {x, z, half width, half depth}, all relative to the threshold.
local bars = {
    rubyrooms={front=-4.625,plinth=-4.57,glasses=3,
        walks={{-5.45,-0.99,-5.45,-3.2},{-5.45,-3.2,-5.45,-4.9},{-5.06,-0.97,-5.06,-2.36}},
        things={{-4.12,-3.2,0.295,0.468}}},
    aftercut={front=-5.105,plinth=-5.05,glasses=5,
        walks={{-5.74,-1.2,-5.74,-4.8},{-5.94,-4.8,-5.94,-7},{-5.46,-1.2,-5.46,-3.96}},
        things={{-4.6,-4.8,0.295,0.468}}},
    velvetfinch={front=-15.22,plinth=-15.145,
        walks={{0,-16.1,-4.05,-16.1},{-4.05,-16.1,-5.4,-16.1},{0,-15.71,-3.21,-15.71}},
        things={{-3.36,-14.94,0.07,0.07},{-4.05,-14.62,0.069,0.069}}},
}

-- What the drawn desk must offer under the fingers at both ends of the mixing hand's way. "desk" is the face of the booth.
local decks = {
    rubyrooms={from="knob",to="record",desk=0.25},
    aftercut={from="fader",to="knob",desk=0.29},
    velvetfinch={from="fader",to="knob",desk=0.315},
}
-- Detail of the room and of the props on the desk, near ones first. Only those carry buttons, knobs and faders.
local levels = {{0,0},{0,1},{0,2},{1,1}}

local function near(a,b,limit,message)
    assert(math.abs(a-b)<=limit,("%s: %.4f instead of %.4f"):format(message,a,b))
end

-- Walk in small steps with the full width of a player, there and back alike.
local function walkway(o,walk,name)
    local x,z,u,w = unpack(walk)
    for i=0,40 do
        local t = i/40
        assert(not world:blocked(o.x+x+(u-x)*t,o.z+z+(w-z)*t,Game.radius),name.." has no way past")
    end
end

-- The post is solid by itself. No other body, shelf or counter reaches into it.
local function presence(set,site,bar)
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
    for _,walk in ipairs(bar.walks) do walkway(site.origin,walk,site.name) end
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

-- Check the hands against the actual counter contents and account for every serving glass.
local function clutter(bar,site,set)
    local a,top,glasses = set.actor,set.post.top,0
    for _,item in ipairs(world.objects.all) do
        local x,z,b = item.x-site.origin.x,item.z-site.origin.z,item.shape.bounds
        if b and math.abs(item.y-top)<0.05 and math.abs(x)<7 and z<0 and z> -18 then
            local c,s = math.abs(item.c),math.abs(item.s)
            bar.things[#bar.things+1] = {x+b.x*item.c+b.z*item.s,z+b.z*item.c-b.x*item.s,
                (b.w*c+b.d*s)/2,(b.d*c+b.w*s)/2}
            local id = item.shape.id
            if bar.glasses and (id=="restaurant_glas" or id=="kneipe_wasserglas") and item.y==top
                    and (item.x-a.x)^2+(item.z-a.z)^2<set.post.talk^2 then
                glasses = glasses+1
            end
        end
    end
    assert(not bar.glasses or glasses==bar.glasses,a.name.." is missing serving glasses")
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

local function props(desk,a,level)
    for _,item in ipairs(world.objects.all) do
        if (item.x-a.x)^2+(item.z-a.z)^2<0.9^2 then desk:object(item,level) end
    end
    return desk
end

-- Read the desk in front of a DJ from the triangles the game draws at every level.
local function desks(site,a)
    local list,cell = {},world.grid:at(site.origin.x,site.origin.z-1)
    for i,level in ipairs(levels) do
        list[i] = props(Surface.new(a.x,a.z,1.1,cell),a,level[2])
        Clubs.draw(list[i],cell,level[1])
    end
    return list
end

-- Smallest gap between the skin of a hand and whatever is drawn below, or above it when a hand sinks in.
local function feel(desk,points)
    local gap,at,seed = 9
    for _,p in ipairs(points) do
        local y,triangle = desk:under(p.x,p.z,p.y+0.2)
        if y and p.y-y<gap then gap,at,seed = p.y-y,p,triangle end
    end
    return gap,at,seed
end

-- Tell what a finger has found from the outline of the level face alone.
local function kind(desk,a,face)
    local wide,deep = face.w,face.d
    if math.abs(math.cos(a.yaw))<0.5 then wide,deep = deep,wide end
    if math.min(wide,deep)>0.3 and math.max(wide,deep)<0.33 then return "record" end
    for _,s in ipairs({{-1,-1},{-1,1},{1,-1},{1,1}}) do
        local y = desk:under(face.x+s[1]*(face.w/2+0.008),face.z+s[2]*(face.d/2+0.008),face.y+0.2)
        if not y or y>face.y-0.005 then return "flat" end
    end
    if math.max(wide,deep)<0.045 and math.abs(wide-deep)<0.004 then return "knob" end
    return wide<0.06 and wide>2*deep and "fader" or "case"
end

-- Which target a hand has reached. It is on its way in between.
local function goal(set,hand)
    local deck = set.deck
    if hand==set.work[deck.cue] then return hand.y==deck.record[2] and "record" or nil end
    for _,name in ipairs({"from","to"}) do
        if math.abs(hand.y-deck[name][2])+math.abs(hand.z-deck[name][3])<1e-9 then return name end
    end
end

-- A hand that has arrived touches what is really drawn there. Until then it stays clear of everything.
local function decked(set,deck,desk,detailed,side,points,used)
    local a,hand = set.actor,set.work[side=="l" and "left" or "right"]
    local target = goal(set,hand)
    local wanted = deck[target] or target
    local gap,at,seed = feel(desk,points)
    local text = ("%s %s hand, %.2f mm above %s"):format(a.name,side,gap*1000,wanted or "the desk")
    assert(gap>-0.0005,text)
    if not target then
        used.free = math.max(used.free or 0,gap)
    elseif wanted=="record" or detailed then
        assert(gap<0.0005,text)
        local face = desk:patch(seed)
        local found = kind(desk,a,face)
        assert(found==wanted,text..", but finds a "..found)
        if found~="record" then
            assert(math.max(math.abs(at.x-face.x),math.abs(at.z-face.z))<0.004,text..", but only at its edge")
        end
        local spot = used[target] or {left=at.x,right=at.x,back=at.z,front=at.z}
        spot.left,spot.right = math.min(spot.left,at.x),math.max(spot.right,at.x)
        spot.back,spot.front = math.min(spot.back,at.z),math.max(spot.front,at.z)
        used[target] = spot
    end
end

-- The tone arm with its head and weight is all of a turntable that rises above the record.
local function toneArm(a,record)
    local box = {left=9e9,right=-9e9,back=9e9,front=-9e9,low=9e9,high=-9e9}
    for _,t in ipairs(props(Surface.new(a.x,a.z,1.1),a,0).all) do
        if t.low>record+0.001 and t.low<record+1 then
            box.left,box.right = math.min(box.left,t.left),math.max(box.right,t.right)
            box.back,box.front = math.min(box.back,t.back),math.max(box.front,t.front)
            box.low,box.high = math.min(box.low,t.low),math.max(box.high,t.high)
        end
    end
    assert(box.left<box.right,"No tone arm")
    return box
end

local function clear(box,points,name)
    for _,p in ipairs(points) do
        local x,y,z = math.max(box.left-p.x,0,p.x-box.right),math.max(box.low-p.y,0,p.y-box.high),
            math.max(box.back-p.z,0,p.z-box.front)
        assert(x*x+y*y+z*z>0.03^2,name.." comes close to the tone arm")
    end
end

local function posed(m,skin)
    local hands = {l={},r={}}
    for _,p in ipairs(skin) do
        local x,y,z = place(m,p)
        local hand = hands[p.joint:match("_([lr])$")]
        hand[#hand+1] = {x=x,y=y,z=z}
    end
    return hands
end

-- A set of forty seconds covers every touch, every release and every change between the controls.
local function performance(djs,set,site,deck)
    local a,pass,used = set.actor,renderer(),{l={},r={}}
    local desk,arm = desks(site,a),toneArm(a,site.dj.platter)
    local handSkin,clothes
    for frame=0,40*30 do
        djs:draw(pass,{eye={x=a.x+2,y=1.7,z=a.z}},200+frame/30)
        if not handSkin then handSkin,clothes = skins(set.avatar) end
        if frame%11==0 and frame>30 then
            for side,points in pairs(posed(set.avatar.motion,handSkin)) do
                for i in ipairs(levels) do decked(set,deck,desk[i],i==1,side,points,used[side]) end
                clear(arm,points,a.name)
            end
            reach(set)
            if frame%88==0 then
                for _,p in ipairs(clothes) do
                    local x,y,z = place(set.avatar.motion,p)
                    assert(y>0.9 or -(x-a.x)*math.sin(a.yaw)-(z-a.z)*math.cos(a.yaw)<deck.desk,a.name.." stands in the desk")
                end
            end
        end
    end
    local cue,mix = used.r,used.l
    if set.deck.cue=="left" then cue,mix = mix,cue end
    assert(cue.free>0.025 and mix.free>0.025,a.name.." never lifts a hand")
    assert(mix.from and mix.to and cue.record,a.name.." never touches the record and both controls")
    local push = math.max(cue.record.right-cue.record.left,cue.record.front-cue.record.back)
    assert(push>0.02,a.name.." never moves the record")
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

local function above(joint)
    while joint do
        if joint.name=="neck_01" then return true end
        joint = joint.parent
    end
end

-- Compare a DJ with one who neither watches the show nor nods at a pace of their own. Only neck and head may differ.
-- LuaJIT rounds x^2 differently in interpreted and in compiled code, which moves a joint by up to 4e-15 m. A picometre
-- leaves room for that and for nothing else.
local function sameWork(set,plain)
    local pose,other = set.avatar.pose,plain.avatar.pose
    for _,joint in ipairs(pose) do
        for axis=0,above(joint) and -1 or 3 do
            local at = {axis==1 and 1 or 0,axis==2 and 1 or 0,axis==3 and 1 or 0}
            local x,y,z = pose:point(joint.name,unpack(at))
            local u,v,w = other:point(joint.name,unpack(at))
            local gap = math.abs(x-u)+math.abs(y-v)+math.abs(z-w)
            if not (gap<=1e-12) then
                error(("%s moves %s (axis %d) by %.3g m with the head at %.3f s"):format(set.actor.name,joint.name,axis,gap,set.time))
            end
        end
    end
end

-- Strength of one rhythm in the rise and fall of the nose.
local function rhythm(nose,speed)
    local c,s = 0,0
    for i,y in ipairs(nose) do c,s = c+y*math.cos(speed*i/30),s+y*math.sin(speed*i/30) end
    return 2*math.sqrt(c*c+s*s)/#nose
end

-- Jo looks over to the pole on the stage between two tasks, with nothing in the way. Cam nods with the dancers.
local function company(i,site)
    local set,plain,deck,nose = DJs.new()[i],DJs.new()[i],{},{}
    for key,value in pairs(set.deck) do deck[key] = value end
    deck.show,deck.nod,plain.deck = nil,nil,deck
    local stage = site.id=="rubyrooms" and {x=site.origin.x-0.7,z=site.origin.z-15.6}
    local looks,sum,before = 0,0,0
    for frame=0,40*30 do
        local time = 200+frame/30
        DJs.perform(set,time)
        DJs.perform(plain,time)
        sameWork(set,plain)
        local m = set.avatar.motion
        local _,y = joint(m,"head")
        local _,tip = joint(m,"head",-1)
        nose[frame+1] = tip-y
        if stage and math.max(0,math.sin(0.63*(time+set.phase)))^4>0.95 then
            looks,sum = looks+1,sum+gaze(set,stage.x,1.83,stage.z)
            before = before+gaze(plain,stage.x,1.83,stage.z)
            -- Start outside the own body and stop short of the stand.
            local ax,ay,az = joint(m,"head")
            local dx,dy,dz = stage.x-ax,1.83-ay,stage.z-az
            local length = math.sqrt(dx*dx+dy*dy+dz*dz)
            local from,to = 0.42/length,1-0.28/length
            assert(world:trace({x=ax+dx*from,y=ay+dy*from,z=az+dz*from},{x=ax+dx*to,y=ay+dy*to,z=az+dz*to})==1,
                set.actor.name.." cannot see the stage")
        end
    end
    if stage then assert(looks>30 and sum/looks<15 and sum<0.7*before,set.actor.name.." looks past the stage") end
    local calm,quick = rhythm(nose,2*math.pi),rhythm(nose,8)
    if site.id=="aftercut" then
        assert(calm>0.015 and quick<0.5*calm,("%s nods off the beat, %.3f and %.3f"):format(set.actor.name,calm,quick))
    else
        assert(quick>0.015 and calm<0.5*quick,set.actor.name.." has lost the beat")
    end
end

-- Work alone first. Then a guest steps up to the counter, a little to the right.
local function shift(bartenders,set,site,bar)
    local a,pass = set.actor,renderer()
    local c,s = math.cos(a.yaw),math.sin(a.yaw)
    local guest = {motion={x=a.x+0.35*c-1.5*s,z=a.z-0.35*s-1.5*c,eyeY=1.62,ground=0}}
    local handSkin,clothes
    local alone,met,fixed = {},{},nil
    for frame=0,90*30 do
        local time = 200+frame/30
        bartenders:draw(pass,{eye={x=a.x+2,y=1.7,z=a.z}},time,frame>45*30 and {guest} or nil)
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

-- Everybody on a bar stool gets a look, also at the far end of the counter.
local function greetings(bartenders,set)
    local a,near = set.actor,{}
    for _,item in ipairs(world.objects.all) do
        local x,z = item.x-a.x,item.z-a.z
        if item.shape.id=="kneipe_barhocker" and x*x+z*z<3.6^2 then near[#near+1] = item end
    end
    for i,item in ipairs(near) do
        local guest = {motion={x=item.x,z=item.z,eyeY=1.27,ground=0}}
        local most,angle = 0
        for frame=0,25*30 do
            bartenders:draw(renderer(),{eye={x=a.x+2,y=1.7,z=a.z}},400+100*i+frame/30,{guest})
            if set.watch>most then most,angle = set.watch,gaze(set,item.x,1.27,item.z) end
        end
        assert(most>0.95 and angle<25,("%s ignores a stool, %.0f degrees"):format(a.name,angle or 180))
    end
end

-- Work for three minutes at 30 Hz. Count the frames with an open palm and those spent looking up from the work.
local function evening(post,avatars,guest)
    local set = Bartenders.new()[post]
    local right,offered,offers,up,low,high = nil,0,0,0,9,-9
    for frame=0,5400 do
        local before = right and right.roll or 0
        Bartenders.perform(set,200+frame/30,avatars)
        right = set.work.right
        if right.roll>0.05 then offered = offered+1 end
        if right.roll>1.7 then
            if before<=1.7 then offers = offers+1 end
            assert(not guest or gaze(set,guest.x,guest.eyeY,guest.z)<25,set.actor.name.." offers without a look")
        elseif not guest and set.watch>0.95 then
            up,low,high = up+1,math.min(low,right.z),math.max(high,right.z)
        end
    end
    return offered,offers,up,high-low
end

-- Follow the hand of a bartender whose guest leaves in the middle of an offer.
local function farewell(post,guest)
    local set,x,y,z,speed,left = Bartenders.new()[post],nil,nil,nil,nil,nil
    for frame=0,5400 do
        Bartenders.perform(set,200+frame/30,left and {} or {guest})
        local hand = set.work.right
        left = left or hand.roll>1 and frame or nil
        local now = x and 30*math.sqrt((hand.x-x)^2+(hand.y-y)^2+(hand.z-z)^2) or 0
        if left and frame>left then
            assert(now<0.6 and math.abs(now-speed)<0.25,set.actor.name.." snatches the hand back")
        end
        if left and frame>left+60 then return assert(hand.roll<0.05,set.actor.name.." keeps offering") end
        x,y,z,speed = hand.x,hand.y,hand.z,now
    end
    error(set.actor.name.." never offers")
end

-- Nobody draws the staff while they are out of sight. The next picture shows the bar as it is by then.
local function reopening(post,guest)
    local set,time = Bartenders.new()[post],200
    repeat
        time = time+1/30
        Bartenders.perform(set,time,{guest})
    until set.work.right.roll>2.05 or time>380
    local cycle = 2*math.pi/0.45
    Bartenders.perform(set,time+cycle,{guest})
    assert(set.work.right.roll>2,set.actor.name.." forgets a guest who stayed")
    for frame=0,3 do
        Bartenders.perform(set,time+2*cycle+frame/30,{})
        assert(set.work.right.roll<0.001,set.actor.name.." finishes an offer to an empty bar")
    end
end

-- An open palm is meant for someone at the bar, not for the empty room, another storey or the staff side.
local function hospitality(post)
    local a = Bartenders.new()[post].actor
    local c,s = math.cos(a.yaw),math.sin(a.yaw)
    local function someone(ahead,ground,right)
        return {motion={x=a.x-ahead*s+(right or 0)*c,z=a.z-ahead*c-(right or 0)*s,ground=ground or 0,eyeY=1.27}}
    end
    local crowd = {}
    for i=1,128 do crowd[i] = someone(4+i%11,0,i%7-3) end
    local empty = {nobody={},["an upper floor"]={someone(1.64,4)},["a cellar"]={someone(1.64,-3)},
        ["the staff side"]={someone(-0.6)},["the counter"]={someone(0.72)},["the dance floor"]=crowd}
    for place,avatars in pairs(empty) do
        local offered,_,up,stroke = evening(post,avatars)
        assert(offered==0,("%s offers a drink to %s in %d of 5400 frames"):format(a.name,place,offered))
        assert(up>600 and stroke>0.06,a.name.." rests instead of looking around at work")
    end
    local seats = 0
    for _,item in ipairs(world.objects.all) do
        local x,z = item.x-a.x,item.z-a.z
        if item.shape.id=="kneipe_barhocker" and x*x+z*z<2.6^2 then
            local guest = {motion={x=item.x,z=item.z,ground=0,eyeY=1.27}}
            local _,offers = evening(post,{guest},guest.motion)
            assert(offers>=8,a.name.." forgets a guest")
            farewell(post,guest)
            reopening(post,guest)
            seats = seats+1
        end
    end
    assert(seats>=2)
end

local bartenders,djs,outfits = Bartenders.new(),DJs.new(),{}
assert(#bartenders==4 and #Fixtures.new().bartenders==4)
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
    presence(set,site,bars[site.id])
    clutter(bars[site.id],site,set)
    shift(bartenders,set,site,bars[site.id])
    greetings(bartenders,set)
    if set.post.work=="smooth" then hospitality(i) end
    performance(djs,djs[i],site,decks[site.id])
    company(i,site)
end
print("Klint clubs · 3 bartenders and 3 DJs with hands on their work and clear walkways")
