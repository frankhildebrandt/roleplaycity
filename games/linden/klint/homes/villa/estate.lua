-- Three storeys around one stair. The rooms for the day and the night look at the sea, service rooms keep the street away.
local Estate = {}
local entrance,guests,spa,hearth = -5.28,8.1,-6.2,4.2

-- Foyer, garage and cloakroom lie at the street. Living room, kitchen and wellness share the glass towards the pool.
Estate[0] = function(b,d,stair)
    local outer,front,z = b.w/2,b.d/2,stair.z
    local rear,landing = -front,b.form[1].z2
    d:space("garage",-outer,entrance,z,front)
    d:space("hall",entrance,stair.u1,z,front,"day")
    d:space("stair",stair.u1,stair.u2,z,landing,"day")
    d:space("store",stair.u1,stair.u2,landing,front)
    d:space("cinema",stair.u2,5.9,z,front)
    d:space("dressing",5.9,guests,z,4.2)
    d:space("bath",5.9,guests,4.2,front)
    d:space("bed",guests,outer,z,front)
    d:space("spa",-outer,spa,rear,z)
    d:space("living",spa,hearth,rear,z,"day")
    d:space("kitchen",hearth,outer,rear,z,"day")
    local entry = d:across((entrance+stair.u1)/2,front,-1,"house",1.1)
    entry.street,entry.height = true,2.5
    d:along(entrance,z+1.2,-1)
    d:along(stair.u1,(landing+front)/2,1)
    d:across(1.9,z,1)
    d:across(7,z,1)
    d:across(7,4.2,1)
    d:along(guests,z+1.5,1)
    d:along(spa,z-1.6,-1)
    for _,u in ipairs({-7.6,-3.2,0.6,8.6}) do d:slide(u,rear).street = true end
end

-- The owners take the whole western wing. A gallery leads to two more bedrooms, every one with the deck before it.
Estate[1] = function(b,d,stair)
    local m,deck = b.form[1],b.form.decks[1]
    local u1,u2,rear,front,z = m.x1,m.x2,m.z1,m.z2,stair.z
    local passage = z-1.4
    d:space("bed",u1,stair.u1,rear,z)
    d:space("bath",u1,-4,z,front)
    d:space("dressing",-4,stair.u1,z,front)
    d:space("stair",stair.u1,stair.u2,z,front,"up")
    d:space("hall",stair.u1,u2,passage,z,"up")
    d:space("living",stair.u1,3,rear,passage,"up")
    d:space("bed",3,7.1,rear,passage)
    d:space("bed",7.1,u2,rear,passage)
    d:space("bath",stair.u2,3.4,z,front)
    d:space("study",3.4,7.9,z,front)
    d:space("bath",7.9,u2,z,front)
    d:space("balcony",deck.x1,deck.x2,deck.z1,rear,"deck")
    d:space("balcony",deck.x1,u1,rear,front-0.1,"deck")
    d:along(stair.u1,z-0.7,-1)
    d:across(-5.3,z,1)
    d:across(-2.75,z,1)
    d:across(6.2,passage,-1)
    d:across(8.3,passage,-1)
    d:across(2.1,z,1)
    d:across(5.6,z,1)
    d:across(9.6,z,1)
    for _,u in ipairs({-4,0.7,5.75,10.2}) do d:slide(u,rear) end
    d:slide(u1,-2.2,true)
end

-- Only the sky bar stands on the roof. The terrace runs around three of its sides.
Estate[2] = function(b,d,stair)
    local m,deck = b.form[2],b.form.decks[2]
    local u1,u2,rear,front,z = m.x1,m.x2,m.z1,m.z2,stair.z
    d:space("stair",stair.u1,stair.u2,z,front,"sky")
    d:space("hall",stair.u1,stair.u2,rear,z,"sky")
    d:space("living",stair.u2,u2,rear,front,"sky")
    d:space("terrace",deck.x1,deck.x2,deck.z1,rear,"deck")
    d:space("terrace",deck.x1,u1,rear,deck.z2,"deck")
    d:space("terrace",u2,deck.x2,rear,deck.z2,"deck")
    d:slide(-0.35,rear)
    d:slide(3.6,rear)
    d:slide(u2,1,true)
    d:slide(u1,-0.4,true)
end

return Estate
