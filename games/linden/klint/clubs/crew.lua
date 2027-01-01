-- One bartender works behind each counter. Positions start at the club threshold, "top" is the working surface.
-- "talk" reaches the last bar stool wherever it stands farther away than 2.6 m.
local Crew = {
    -- A white shirt with a tie under a burgundy waistcoat suits the revue.
    rubyrooms={name="Milo Renner",x=-4.865,z=-3.93,yaw=-math.pi/2,top=1.066,work="wipe",walk=4,lean=0.18,talk=2.8,
        cloth=0xd9c8b4,stripe=0x7a2030,
        look={body=1,skin=3,age=2,height=5,hair=21,color=2,beard=3,brows=4,eyes=2,shape=6,jaw=5,
            top=84,topColor=2,coat=113,coatColor=9,coatClosure=2,bottom=67,bottomColor=3,shoeCut=10,shoeColor=3,
            belt=1,wristL=13}},
    -- Rolled sleeves, sturdy trousers and boots belong to the concrete and steel of the dance club.
    aftercut={name="Tess Calder",x=-5.34,z=-5.85,yaw=-math.pi/2,top=1.066,work="lean",walk=5,lean=0.12,talk=3.4,
        look={body=2,skin=4,age=1,height=6,hair=32,color=1,brows=2,eyes=1,shape=4,cheeks=6,
            top=80,topColor=29,bottom=14,bottomColor=22,shoeCut=15,shoeColor=3,
            belt=2,earL=2,earR=3,wristR=3}},
    -- An ivory dinner jacket and black tie answer the brass and green velvet of the salon.
    velvetfinch={name="Ivo Sand",x=-3.86,z=-15.49,yaw=math.pi,top=1.02,work="smooth",walk=1,lean=0.2,
        cloth=0xf1eadb,stripe=0xb08d4c,
        look={body=1,skin=6,age=3,height=6,hair=13,color=7,beard=4,beardColor=8,brows=3,eyes=1,shape=5,jaw=4,
            top=81,topColor=2,coat=30,coatColor=2,coatClosure=2,bottom=71,bottomColor=3,shoeCut=11,shoeColor=3,
            glasses=1}},
    -- Linen in the house colours for the long bar at the sea, whose floor lies 0.72 m above the lawn.
    klintsaltlight={name="Marlo Quint",x=3.45,z=-13.35,yaw=-math.pi/2,top=1.786,floor=0.72,work="wipe",walk=3,lean=0.15,talk=3,
        cloth=0xefe7d8,stripe=0x16283a,
        look={body=1,skin=4,age=1,height=6,hair=17,color=2,brows=3,eyes=1,shape=4,jaw=4,
            top=80,topColor=2,bottom=67,bottomColor=3,shoeCut=10,shoeColor=3,belt=1,wristR=3}},
}
local girth,height = 0.38,1.73

-- Give the post the same solid presence as the DJs. A guest behind the counter can still pass.
function Crew.stand(objects,site)
    local post,origin,half = Crew[site.id],site.origin,girth/2
    local x,z = origin.x+post.x,origin.z+post.z
    local u,v = x+objects.size/2,z+objects.size/2
    objects.solids:add({x=x,y=0.01,z=z,w=girth,d=girth,h=height,rx=half,rz=half,volume=true},
        u-half,v-half,u+half,v+half)
end

return Crew
