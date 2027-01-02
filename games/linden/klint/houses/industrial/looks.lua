-- The kinds of factories, warehouses and lofts. Each house gets one for its street front and one for its other walls.
-- A look names the colours of the piers and of the fields below the windows, how far both stand out in front of the
-- glass, and the size of the windows as a share of their bay. Houses with real rooms keep their own windows.
local M = require("games.linden.scenery.materials")
local Looks = {styles={loft=true,mill=true,quay=true}}
local brick,salt,stone = M.exterior(M.brick),M.salt,M.exterior(M.concrete)
local render,iron = M.exterior(M.plaster),M.iron

-- Load-bearing walls with small arched openings behind iron shutters, tied together by star-shaped anchors.
local function store(wall,sill,ring,shutter,pitch)
    return {pier=wall,field=wall,sill=sill,ring=ring,sash=iron+0x31383a,shutter=shutter,depth=0.3,set=1,
        head="arch",pitch=pitch or 3.5,width=0.42,height=0.62,anchors=true,blind=0.05}
end

-- A frame of concrete or brick piers around wide steel windows.
local function frame(pier,field,sill,sash,more)
    local look = {pier=pier,field=field,sill=sill,ring=pier,sash=sash,depth=0.3,set=0.4,head="flat",width=0.8,height=0.64,blind=0.03}
    for key,value in pairs(more or {}) do look[key] = value end
    return look
end

-- Brick piers that end in arches above the top floor.
local function arcade(wall,field,sill,ring,sash)
    return frame(wall,field,sill,sash,{ring=ring,head="top",depth=0.34,set=0.35,width=0.72,height=0.62,anchors=true})
end

-- Cast iron in front, common brick around the corner with plain heads and without anchors.
local function castiron(paint,wall,sash)
    local front = {pier=paint,field=paint,sill=paint,ring=paint,sash=sash,depth=0.2,set=0.55,head="flat",
        width=0.7,height=0.68,columns=true,blind=0}
    local rest = store(wall,stone+0x7d7566,brick+0x5a4741,iron+0x3b4444,4.8)
    rest.anchors,rest.plain = false,true
    return {front=front,rest=rest,base=iron+0x3a3f3d,trim=paint}
end

-- The stores keep their closest rows of windows for the street.
local function walls(look,base,trim)
    local rest = look.shutter and setmetatable({pitch=4.3},{__index=look}) or look
    return {front=look,rest=rest,base=base,trim=trim}
end

local lists = {
    quay = {
        walls(store(brick+0x7d6056,stone+0x5f4a40,brick+0x53413b,iron+0x3c3230),brick+0x5e4941,stone+0x6b5448),
        walls(frame(stone+0x8d8778,brick+0x7a665b,stone+0x7b7567,iron+0x3a4a44,{pitch=3.9}),stone+0x6f6a5e,stone+0x958e7e),
        walls(store(brick+0x998a78,stone+0x6a6050,brick+0x6a5c50,iron+0x2f3b38),brick+0x6c5d53,stone+0x8a7c66),
        walls(arcade(brick+0x69534b,brick+0x796056,stone+0x6f5f52,brick+0x4a3c39,iron+0x343c3e),salt+0x51433e,stone+0x7a6858),
        walls(store(brick+0xa29b8d,stone+0x7f786b,brick+0x8a8377,iron+0x39483f),stone+0x6b665b,stone+0x8b8475),
    },
    mill = {
        walls(arcade(brick+0x5c4a44,brick+0x69564d,stone+0x62564b,brick+0x433936,iron+0x39413f),salt+0x4a3f3a,stone+0x685c50),
        walls(frame(stone+0x77736a,brick+0x6e5d55,stone+0x6b665c,iron+0x3f4a48),stone+0x57544d,stone+0x7f7a6e),
        walls(frame(brick+0x775d53,iron+0x565c58,stone+0x6e6255,iron+0x4a352c,{set=0.2}),brick+0x55443f,stone+0x6f6356),
        walls(arcade(salt+0x81695f,brick+0x6e584d,stone+0x6a5d50,brick+0x554541,iron+0x2f3738),brick+0x5a4943,stone+0x766757),
    },
    loft = {
        castiron(iron+0xb5ac97,brick+0x7a6056,iron+0x33383a),
        walls(frame(brick+0xa08d78,brick+0x8d7c6c,stone+0xa39780,iron+0x3a3431,{belt=3,head="top"}),stone+0x7d7464,stone+0xa39780),
        walls(frame(render+0xa69d8a,render+0x978e7b,stone+0x8d8676,iron+0x36493f),render+0x847c6c,stone+0xaaa08b),
        castiron(iron+0x77807f,brick+0x6d554c,iron+0x2b3032),
        walls(arcade(brick+0x785b51,brick+0x67524a,stone+0x8b7c69,brick+0x53413b,iron+0x343a3b),stone+0x524c45,stone+0x8b7c69),
        castiron(iron+0x8d8266,brick+0x867064,iron+0x3b3a33),
        walls(frame(brick+0x67544d,brick+0x745e56,stone+0x94897a,iron+0x3c4543,{belt=2}),iron+0x343b3a,stone+0x94897a),
    },
}

-- Flats open their walls where their plans say so. Their windows stay straight, without shutters in front of the rooms.
local homes = {
    quay = {lists.quay[2],lists.quay[4]},
    mill = {lists.mill[2],lists.mill[4]},
    loft = {lists.loft[3],lists.loft[2],lists.loft[5],lists.loft[7]},
}

-- Two houses on one parcel stand 67 apart in their seeds and never share a look.
function Looks.of(b)
    local list = (b.residents and homes or lists)[b.style]
    return list[math.floor(b.seed/23)%#list+1]
end

function Looks.color(b)
    return Looks.of(b).rest.pier
end

-- The shared parts of a house read the base and the trim. Downpipes vanish behind the piers.
function Looks.scheme(b)
    local look = Looks.of(b)
    if not look.scheme then look.scheme = {base=look.base,trim=look.trim,frame=look.rest.ring,piers=1,works=true} end
    return look.scheme
end

-- The windows of one wall. A narrower pitch gives more of them, except where real rooms lie behind.
function Looks.bays(b,look,bays,distant)
    if b.residents then return bays end
    local width = bays.count*bays.gap
    local count = math.max(2,math.floor(width/(distant and 5.8 or look.pitch or 4)))
    if look.columns and not distant then count = 2*math.max(2,math.floor(width/4)) end
    local gap = width/count
    return {floors=bays.floors,step=bays.step,count=count,gap=gap,width=gap*look.width,height=bays.step*look.height}
end

return Looks
