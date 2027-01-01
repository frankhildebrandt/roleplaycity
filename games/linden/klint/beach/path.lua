local curve = require("games.linden.island.paths").curve
local Boardwalk = require("games.linden.klint.beach.boardwalk")
local max,abs = math.max,math.abs
local Path = {half=1.2,deck={x=879.5,z=12990,w=16,d=7,y=0.92}}
local deck = Path.deck

-- Height of the boards by metres from the pavement. The first board tucks in below the edge stone.
local profile = {{0,0.16},{4,0.16},{34,deck.y}}

-- The walk leaves South Reach between numbers 16 and 18, square to the pavement and half a metre below it. A ramp leads on from the sun deck to the sand.
Path.walk = curve({862.15,12947.15, 861.7,12948.55, 862,12952.5, 862,12960, 863,12973, 876,12979, 882,12984, 882,12987},false,2)
Path.ramp = {{x=882,z=deck.z+deck.d/2-0.5},{x=882,z=13002.5}}

Path.length = Boardwalk.climb(Path.walk,profile)
Path.ramp[1].y,Path.ramp[2].y = deck.y,0.24

local boardwalk = Boardwalk.new(Path.half,{Path.walk,Path.ramp})
Path.segments = boardwalk.segments

function Path.near(x,z)
    return x>840 and x<910 and z>12940 and z<13012
end

-- Distance from the edge of the boards, negative on them, and the height of the closest board.
function Path.nearest(x,z)
    local gap = max(abs(x-deck.x)-deck.w/2,abs(z-deck.z)-deck.d/2)
    local y = deck.y
    if gap<=0 then return gap,y end
    local d,h = boardwalk:nearest(x,z)
    if d<gap then return d,h end
    return gap,y
end

return Path
