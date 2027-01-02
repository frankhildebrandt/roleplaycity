local Paint = require("games.linden.klint.expressway.retaining.paint")
local Steel = require("games.linden.klint.expressway.steel")
local Deck = require("games.linden.klint.expressway.deck")
local M = require("games.linden.scenery.materials")
local Framing = {}
local stringers = {-6.7,-4.05,-1.35,1.35,4.05,6.7}
local walkway = 5.4
local grating,wire = M.iron+0xa2aaa0,M.iron+0xb0b7ae
local slab,sole = 8.45,7.9

-- Light slabs darken towards the joint that lets water in.
function Framing.soffit(k,p,ends)
    local roll,z = Paint.chance(p.x,p.z,20),Deck.edge
    local tone = Paint.pick(Paint.soffits,roll)
    local damp = roll*8%1<0.45 and Paint.pours[1] or tone
    local a,b = ends(p,z)
    local u,v = ends(p,-z)
    k:tri(a,slab,z, u,slab,-z, v,slab,-z,Paint.tint(k,tone,tone,tone,damp))
    k:tri(a,slab,z, v,slab,-z, b,slab,z,Paint.tint(k,tone,tone,damp,damp))
end

-- Six stringers span from floor beam to floor beam. Their lower flanges rust first at the joints.
function Framing.stringers(k,p,ends,coat)
    for i,z in ipairs(stringers) do
        local a,b = ends(p,z)
        local face = Steel.face
        face(k,a,sole,z+0.05, b,sole,z+0.05, b,slab,z+0.05, a,slab,z+0.05,coat.plate)
        face(k,b,sole,z-0.05, a,sole,z-0.05, a,slab,z-0.05, b,slab,z-0.05,coat.plate)
        face(k,a,sole,z-0.17, b,sole,z-0.17, b,sole,z+0.17, a,sole,z+0.17,coat.lattice)
        if k.detail==0 then
            local roll = Paint.chance(p.x,p.z,30+i)
            if roll<0.6 then
                local u,y = a+2+5*roll,sole-0.004
                local l,r,rust,paint = z-0.168,z+0.168,Steel.rust,coat.lattice
                k:tri(a,y,l, u,y,l, u,y,r,Paint.tint(k,rust,rust,paint,paint))
                k:tri(a,y,l, u,y,r, a,y,r,Paint.tint(k,rust,rust,paint,rust))
            end
        end
    end
end

-- A plate girder crosses below each slab. Stiffeners give it the scale of a storey.
function Framing.beam(k,coat)
    local half = Deck.width/2-0.56
    local face = Steel.face
    k:box(0,8.03,0,0.48,0.91,2*half,coat.plate)
    if k.detail>0 then return end
    for i=-3,3 do
        local z = i*2.68
        for s=-1,1,2 do
            local u,v = s*0.24,s*0.42
            face(k,u,7.62,z+0.03, v,7.9,z+0.03, v,slab,z+0.03, u,slab,z+0.03,coat.lattice)
            face(k,v,7.9,z+0.03, u,7.62,z+0.03, u,slab,z+0.03, v,slab,z+0.03,coat.lattice)
        end
    end
end

-- Inspectors reach the bearings on a hanging grating. It follows one side for a few spans.
function Framing.walkway(k,p,ends)
    if k.detail>1 or Paint.chance(math.floor(p.x/64),math.floor(p.z/64),45)>0.3 then return end
    local posts = p.length<10 and 2 or 4
    for _,z in ipairs({walkway-0.28,walkway+0.28}) do
        local a,b = ends(p,z)
        if k.detail==0 then
            Steel.stand(k,(a+b)/2,7.36,z,b-a,0.1,0.05,grating)
            Steel.stand(k,(a+b)/2,7.84,z,b-a,0.035,0.035,wire)
            for i=1,posts do
                local x = a+(b-a)*(i-0.5)/posts
                k:rod(x,7.34,z,x,slab,z,0.022,wire,3)
            end
        end
    end
    local a,b = ends(p,walkway)
    local face = Steel.face
    face(k,a,7.33,walkway-0.28, b,7.33,walkway-0.28, b,7.33,walkway+0.28, a,7.33,walkway+0.28,grating)
end

return Framing
