-- Saltlight, the beach club in the bend of Net Loft Road: a pool club by day and a dance club by night. Everything else in
-- this folder takes its measures from here. U runs from the forecourt out to sea and V along the shore to the south.
local Site = {id="klintsaltlight",name="Saltlight",description="Beach Club mit Pools und Bühne am Net Loft Road"}

Site.origin = {x=1210,y=0,z=12750,yaw=0,c=1,s=0}
-- Three villas made room for the club. Their plots stay reserved, so no other house moves.
Site.cleared = {["7 Net Loft Road"]=true,["9 Net Loft Road"]=true,["11 Net Loft Road"]=true}

-- Heights of the lawn, the deck, the quiet terrace, the stage and the roof terrace.
Site.levels = {lawn=0,deck=0.72,quiet=1.32,stage=1.32,roof=4.7}

-- Cars climb from the pavement to the portal without a single step.
Site.court = {u1=-18,u2=0,v=17,low=0.15,flat=-7}
Site.drives = {{v1=-15,v2=-9.5},{v1=9.5,v2=15}}
Site.reach = -27.5
Site.portal = {u1=-1.4,u2=0.4,v=5,h=6.9,half=2.4,spring=3.42}

Site.hall = {u1=0,u2=12,v1=-21,v2=21,passage=3.5,wall=0.3,ceiling=4.35}
Site.stairs = {u1=4.04,u2=11,top=2.4,v1=-22.8,v2=-21.3,count=24}
Site.deck = {u1=0,u2=35,v1=-23,v2=36.5}
Site.quiet = {u1=6,u2=26,v1=-37,v2=-23,steps={u1=12,count=3,tread=0.3}}
Site.stage = {u1=17,u2=33,v1=28,v2=36.5,roof=5.95,steps={u1=16.3,u2=17,v1=30.6,v2=33,y=1.02}}
Site.dance = {u=25,v=27.6,r=6.6}
-- The stairs down to the sand leave the view along the axis to the water of the pool.
Site.descents = {{v1=-15,v2=-9},{v1=9,v2=15}}
Site.treads = {u=35,depth=0.5,count=3}
Site.beach = {u=35,v1=-27,v2=40,y=0.06}

-- Every pool starts with a wide shallow shelf and five steps at its western end.
Site.pools = {
    {u1=16.5,u2=33.5,v1=-6,v2=6,deck=Site.levels.deck,water=0.62,floor=-0.73,shelf=2},
    {u1=13.5,u2=22.5,v1=-34.5,v2=-29.5,deck=Site.levels.quiet,water=1.22,floor=-0.13,shelf=1.2},
}

-- The car park on the plot of number 7. Its local +Z points to the road, ten bays stand on each side of one aisle.
local yaw = math.rad(-38.5)
Site.parking = {x=1173.94,y=0.045,z=12692.02,w=24,d=35,road=21,pairs=10,yaw=yaw,c=math.cos(yaw),s=math.sin(yaw)}

-- Where the drives cross the pavement: middle, width and the heading out to the road.
Site.gates = {
    {x=1185.1,z=12737.75,w=4.6,d=4.6,yaw=math.pi/2},{x=1187,z=12762.25,w=4.6,d=4.6,yaw=math.pi/2},
    {x=1160.8,z=12708.56,w=5,d=3.8,yaw=yaw},
}

-- The resident DJ stands behind the booth and looks over the dance floor.
Site.dj = {name="Nell Arden",x=25.51,z=31.64,yaw=0,floor=Site.levels.stage}

-- Guests arrive in front of the portal and look through it along the axis out to sea.
Site.x,Site.z,Site.yaw = Site.origin.x-5,Site.origin.z,-math.pi/2
Site.area = {x=1216,z=12748,rx=36,rz=40}

function Site.point(u,v)
    return Site.origin.x+u,Site.origin.z+v
end

function Site.locate(x,z)
    return x-Site.origin.x,z-Site.origin.z
end

function Site.near(x,z)
    return x>1140 and x<1276 and z>12668 and z<12796
end

return Site
