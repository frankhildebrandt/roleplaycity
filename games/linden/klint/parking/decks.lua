local Sites = require("games.linden.klint.parking.sites")
local abs,floor = math.abs,math.floor
local Decks = {pitch=3.1,steps=18}

local function garage(x,z)
    if z<11933 or z>12253 then return end
    local p = Sites.tile(x,z)
    if p and p.floors and abs(x-p.x)<=p.w/2 and abs(z-p.z)<=p.d/2 then return p,x-p.x,z-p.z end
end

-- Two parabolic easements meet the flat turning pads with a horizontal tangent.
function Decks.rise(u)
    local t = math.min(10,math.max(0,10-abs(u)))
    local rise = (t<2 and t*t/4 or t-1)*Decks.pitch/18
    return u<0 and rise or Decks.pitch-rise
end

local function flight(u,v)
    if v>=12 and v<=14 and u>=6 and u<12 then
        return floor((u-6)*Decks.steps/6)*Decks.pitch/Decks.steps
    end
    if v<=-8.8 and u>=-10 and u<10 then return Decks.rise(u) end
end

function Decks.height(level,x,z)
    local p,u,v = garage(x,z)
    if not p or not level or level<0 or level>=p.floors then return end
    local rise = flight(u,v)
    if rise and level==p.floors-1 then return end
    return p.y+level*Decks.pitch+(rise or 0)
end

-- Resolve overlapping ramps by their distance from the last tyre contact.
function Decks.deck(x,z,y)
    local p,u,v = garage(x,z)
    if not p then return end
    local ramp = v<=-8.8 and u>=-10 and u<10
    local base = p.y+(ramp and Decks.rise(u) or 0)
    local n = floor(((y or p.y)-base)/Decks.pitch+0.5)
    if n>=0 and n<p.floors and not (ramp and n==p.floors-1) then
        return base+n*Decks.pitch,n
    end
end

function Decks.layer(x,y,z)
    local _,n = Decks.deck(x,z,y)
    return n
end

-- Both uphill paths run east. Keep a flight on its lower level until the last tread.
function Decks.advance(player,previousZ,previousX)
    local p,u,v = garage(player.x,player.z)
    if not p then return end
    local endX = v<=-8.8 and 10 or v>=12 and v<=14 and 12
    if previousX and endX and not player.state.car then
        local n = player.state.floor or 0
        local before = previousX-p.x
        if before<endX and u>=endX and n<p.floors-1 then player.state.floor=n+1 end
        if before>=endX and u<endX and n>0 then player.state.floor=n-1 end
    end
    return true
end

return Decks
