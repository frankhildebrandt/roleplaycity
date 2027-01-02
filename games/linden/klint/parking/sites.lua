-- Local +Z points towards the public road. The two garages both face south.
local Sites = {
    {address="17 Civic Avenue",x=245,z=11949,w=34,d=32,road=27,floors=3,tint=0x187577},
    {address="11 Pilot Avenue",x=437,z=12237,w=34,d=32,road=27,floors=4,tint=0x35578b,seed=61647},
    {address="4 Beacon Drive",x=341,z=11619,w=34,d=32,road=27,yaw=math.pi,pairs=8},
    {address="2 East Cut Avenue",x=-235,z=11907.5,w=35,d=33,road=27.5,yaw=math.pi,pairs=8},
    {address="30 East Cut Avenue",x=1051,z=11907.5,w=36,d=33,road=27.5,yaw=math.pi,pairs=7},
    {address="28 Blackwater Boulevard",x=917,z=12100,w=32,d=34,road=28,yaw=math.pi,pairs=7},
    {address="22 Terminal Avenue",x=-10,z=13040,w=28,d=20,road=19,yaw=math.pi,pairs=6,lane=true},
    {x=856,z=12762.1,w=24,d=19,road=16,yaw=math.atan2(-0.369,-0.93),pairs=4,lane=true},
    {address="24 Blackwater Boulevard",x=629,z=12099.5,w=32,d=33,road=27.5,yaw=math.pi,pairs=9,wide=3.7,gate={side=-1,back=12.2,front=14.7}},
}
local addresses,tiles = {},{}
local function key(x,z)
    return math.floor(x/48+0.5)+math.floor(z/48+0.5)*4096
end
for _,p in ipairs(Sites) do
    p.y,p.yaw = 0.045,p.yaw or 0
    p.c,p.s = math.cos(p.yaw),math.sin(p.yaw)
    if p.address then addresses[p.address]=true else Sites.belmont=p end
    tiles[key(p.x,p.z)] = p
end

function Sites.replace(b)
    return not (b.shop or b.store or b.levels or b.home or b.frontage and b.frontage.brand) and addresses[b.address]
end

function Sites.tile(x,z)
    return tiles[key(x,z)]
end

function Sites.point(p,u,v)
    return p.x+u*p.c+v*p.s,p.z+v*p.c-u*p.s
end

function Sites.localPoint(p,x,z)
    local dx,dz = x-p.x,z-p.z
    return dx*p.c-dz*p.s, dz*p.c+dx*p.s
end

return Sites
