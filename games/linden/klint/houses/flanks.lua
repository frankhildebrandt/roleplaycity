-- Side walls towards the next house. Tenements stand in pairs 34 centimetres apart, so nobody sees what the neighbour covers.
-- Where it is lower or shorter, the blind wall shows closed windows and the outline of a house that is gone.
local M = require("games.linden.scenery.materials")
local Masonry = require("games.linden.klint.houses.masonry")
local Flanks = {}
local plasters = M.palette(M.exterior(M.plaster),{0x9c8f7c,0x8a7a69,0xa59a88})
local papers = M.palette(M.exterior(M.plaster),{0x8fa08f,0xa98d84,0xb3a482,0x8c98a0,0xb9ad98})
local tar = M.exterior(M.plaster)+0x3a3836
local clay = M.exterior(M.brick)+0x5c443b

local function measure(b)
    local home = b.homes
    return home and {x=home.x,z=home.z,w=home.w+0.24,d=home.d+0.24,h=home.y+home.h} or b
end

-- Notes for every house of a cell which side stands at the alley and which one a neighbour covers. A house
-- under construction hides nothing. The stretch runs along the side wall, whose first axis points to the rear of the house.
function Flanks.assign(cell)
    for _,b in ipairs(cell.houses) do
        local own = measure(b)
        b.flanks = {[-cell.sx*b.facing]={}}
        for _,o in ipairs(cell.houses) do
            local other = measure(o)
            if o~=b and not o.levels and (not o.rebuilt or o.homes) and math.abs(math.abs(own.x-other.x)-(own.w+other.w)/2)<0.6 then
                local middle = b.facing*(own.z-other.z)
                b.flanks[(other.x>own.x and 1 or -1)*b.facing] = {from=middle-other.d/2,to=middle+other.d/2,high=other.h}
            end
        end
    end
end

-- The house for a venue that opens to the rear of its plot: there left and right, front and rear change places.
function Flanks.reversed(b)
    local flanks = {}
    for s,p in pairs(b.flanks or {}) do flanks[-s] = {from=p.to and -p.to,to=p.from and -p.from,high=p.high} end
    return setmetatable({facing=-b.facing,flanks=flanks},{__index=b})
end

-- The former neighbour, somewhere along the part that can be seen.
local function trace(b,key,party,half)
    if key%4==0 or half<7 then return end
    local width,low = 6.8+key%4*0.7,party.high and party.high+0.2 or 4.3
    local top = low+(party.high and 2.9 or 5.6)+key%3*2.7
    if top+2.3>b.h-1.2 then return end
    local at = party.from and (party.from+party.to)/2 or (key%5-2)*0.16*half
    at = math.max(-half+width/2+0.6,math.min(half-width/2-0.6,at))
    return {x=at,w=width,low=low,top=top,rise=key%3==0 and 0 or 1.1+key%3*0.4}
end

local Flank = {}
Flank.__index = Flank

-- Gives nothing for a wall with ordinary windows. Behind the ones of a walkable home lie real rooms, so it keeps them all.
function Flanks.of(face,b,side,scheme)
    if not side or b.residents then return end
    local party = b.flanks and b.flanks[face.offset>0 and 1 or -1]
    local own = b.style=="tenement"
    if not party and (not own or scheme.field) then return end
    local key = b.seed+(face.offset>0 and 17 or 0)
    local blind = own and party
    return setmetatable({party=party or {},key=key,own=own,blind=blind,ghost=blind and trace(b,key,party,face.half)},Flank)
end

function Flank:covers(from,to,high)
    local p = self.party
    return p.high and high<p.high and from>p.from-0.3 and to<p.to+0.3
end

-- Along a side street the windows stand in groups of three. On a blind wall a few columns stay for the kitchens at the
-- shaft, others are bricked up or never existed.
function Flank:closes(x,y,w,h,column,floor)
    if self:covers(x-w/2,x+w/2,y+h/2) then return "covered" end
    if not self.own then return end
    if not self.blind then return (column+self.key)%4==0 and "wall" or nil end
    local g = self.ghost
    if g and math.abs(x-g.x)<(g.w+w)/2+0.2 and y-h/2<g.top+g.rise+0.2 then return "wall" end
    local pick = Masonry.roll(self.key+column*53)
    local single = Masonry.roll(self.key+column*53+floor*11)
    if pick<300 then return single<220 and "bricks" or nil end
    return single<(pick<480 and 620 or 90) and "bricks" or "wall"
end

-- Closed windows differ a little from the wall, a few of them a lot.
function Flank:bricks(wall,column)
    local pick = Masonry.roll(self.key+column*29)
    return pick<250 and Masonry.infill or Masonry.shade(wall,pick<700 and 0.8 or 1.16)
end

-- Plaster of the old rooms still clings to the bricks, one square for each of them.
local function rooms(k,g,z,key)
    local rows = math.floor((g.top-g.low)/2.7)
    for row=0,rows-1 do
        for i=-1,1 do
            local pick = Masonry.roll(key+row*19+i*7)
            if pick<560 then
                k:panel(g.x+i*g.w*0.31,g.low+1.45+row*2.7,z,g.w*0.28,2.1-pick%3*0.3,papers[pick%#papers+1])
            end
        end
    end
end

-- The flue of the old chimneys climbs on to the roof.
local function flue(k,b,g,z,s)
    local x = g.x+(g.x>0 and -1 or 1)*(g.w/2-0.7)
    k:panel(x,(g.low+b.h)/2,z+s*0.03,0.95,b.h-g.low,Masonry.shade(clay,0.86))
end

-- Tar seals the joint above the roof of the neighbour.
function Flank:draw(face,b)
    local g,k,s,p = self.ghost,face.kit,face.offset>0 and 1 or -1,self.party
    if not self.blind or k.detail>2 then return end
    if p.high and p.high+1.2<b.h then
        local from,to = math.max(-face.half,p.from),math.min(face.half,p.to)
        k:panel((from+to)/2,p.high+0.75,face.offset+s*0.016,to-from,0.9,tar)
    end
    if not g then return end
    local z,tone = face.offset+s*0.02,plasters[self.key%#plasters+1]
    k:panel(g.x,(g.low+g.top)/2,z,g.w,g.top-g.low,tone)
    if g.rise>0 then k:tri(g.x-s*g.w/2,g.top,z,g.x+s*g.w/2,g.top,z,g.x,g.top+g.rise,z,tone) end
    flue(k,b,g,z,s)
    if k.detail<2 then rooms(k,g,z+s*0.012,self.key) end
end

return Flanks
