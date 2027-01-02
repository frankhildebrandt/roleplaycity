local City = require("games.linden.klint.city")
local Houses = require("games.linden.klint.houses")
local Old = require("games.linden.klint.oldtown")

local function ignore() end
local mesh = {box=ignore,tube=ignore,oval=ignore,plant=ignore,still=ignore,grass=ignore,wallUV=ignore,vertexCount=ignore,hem=ignore,sheet=ignore,flag=ignore,joint=ignore}

-- In Gilt Terrace the panes lie deep in the wall close by and flush with it from afar. Both count as the same place.
local function snap(b,at,middle,span)
    local side = at<middle and -1 or 1
    return b.style=="luxury" and span/2-math.abs(at-middle)<0.4 and middle+side*span/2 or at
end

-- Read the first triangle of each assigned pane exactly as room_sets.glsl does. Painted frames have tags of their own.
function mesh:triangle(x,y,z,_,_,_,_,_,_,color)
    local tag = math.floor(color/0x1000000)
    if tag==0x0a or tag==0x0b then tag = tag+0x0f end
    if tag~=0x19 and tag~=0x1a then return end
    assert(not self.b.interior)
    local r,g = math.floor(color/65536)%256,math.floor(color/256)%256
    if r<40 or r>72 or r%8~=0 or g~=r+16 then return end
    local style = color%256-r-24
    assert(style>=0 and style<=12)
    assert(not (self.b.store and y<4))
    if y<4 then assert(style~=9,"Guest bed in the hotel lobby") end
    self.seen[style] = true
    self.seen[tag] = true
    self.colors[table.concat({snap(self.b,x,self.b.x,self.b.w),y,snap(self.b,z,self.b.z,self.b.d)},",")] = color
end

-- A room never changes with the level of detail. The third one may only leave some out, such as those on the ground.
local function check(b, expected)
    local first
    for detail=0,2 do
        mesh.b,mesh.seen,mesh.colors = b,{},{}
        if b.hospitality then
            require("games.linden.klint.hospitality").draw(mesh,{x=0,z=0,hospitality=b.hospitality},detail)
        elseif b.facing then Houses.draw(mesh,b,detail)
        else Old.draw(mesh,{x=0,z=0,oldtown={b}},detail) end
        if b.interior then
            assert(not next(mesh.colors))
        else
            for _,style in ipairs(detail<2 and expected or {}) do assert(mesh.seen[style],b.address or b.style) end
            assert(detail==2 or mesh.seen[0x19] and mesh.seen[0x1a])
            if first then
                for corner,color in pairs(mesh.colors) do
                    local known = first[corner]
                    assert(known==color or detail==2 and not known,"Rooms changed with detail level")
                end
            end
            first = mesh.colors
        end
    end
end

local function block(x,z,kind,expected)
    local cell = {x=x,z=z,solids={},seats={}}
    City.populate(cell)
    for _,b in ipairs(cell.houses) do
        if (b.frontage and b.frontage.kind==kind) or (b.store and b.store.id==kind) then
            return check(b,expected)
        end
    end
    error(kind)
end

block(528,11952,"hotel",{9,0,3})
block(144,12192,"offices",{3,5})
block(144,11952,"painting studio",{2,8})
block(144,11808,"nightclub",{10})
block(-240,11760,"art deco apartments",{0,1,4,8})
block(-288,12096,"machine shop",{6,7})
block(336,11760,"klintrook",{0})
block(912,11952,"stair tower apartments",{11})
local samples = {["118 Anchor Street"]={7},["128 Anchor Street"]={2},["8 Belmont Drive"]={0,4},["6 Crown Walk"]={}}
for _,b in ipairs(Old.houses) do
    if b.interior or samples[b.address] then
        check(b,samples[b.address])
        samples[b.address] = nil
    end
end
assert(not next(samples))
