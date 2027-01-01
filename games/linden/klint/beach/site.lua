local Path = require("games.linden.klint.beach.path")
local Site = {id="klintstrand",name="South Sands",description="Badestrand vor The Breakers"}
local deck = Path.deck

-- Guests arrive on the sun deck and look over the loungers to the sea.
Site.arrival = {x=882,z=12990.5,yaw=math.pi}
Site.area = {x=882,z=13004,rx=42,rz=32}

-- The parasol stands behind the heads of its two loungers. Feet point to the sea.
Site.pairs = {
    {x=864,z=13003.8},{x=871.6,z=13004.2},{x=892.4,z=13004.2},{x=900,z=13003.8},
    {x=867.8,z=12998.3},{x=896.2,z=12998.3},
}
Site.spread,Site.mast = 1.06,-1.32

Site.cabins = {{x=884.55,z=12987.55,y=deck.y,yaw=0},{x=886.4,z=12987.55,y=deck.y,yaw=0}}
Site.shower = {x=889.2,z=12999.6,yaw=0}
Site.bar = {x=874.2,z=12990.2,y=deck.y,yaw=math.pi/2}
Site.tables = {{x=885.4,z=12991.6},{x=879.1,z=12987.9}}

-- Low lights stand beside the boards from South Reach down to the sand.
Site.lamps = {{x=860.5,z=12955},{x=863.9,z=12963.5},{x=864.4,z=12975.6},{x=873.4,z=12975.6},{x=880.2,z=12985.4},
    {x=880.4,z=12994.4},{x=883.6,z=13001.6}}
Site.pines = {{862.5,12984.5,20,0.95},{895.5,12983.2,140,1.1},{901.5,12987.5,260,0.85}}

return Site
