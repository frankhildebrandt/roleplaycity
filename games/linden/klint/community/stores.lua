-- Places inside the community buildings. Measurements run from the centre of the glazed entrance.
local function site(id, name, description, x, z)
    return {id=id, name=name, description=description, origin={x=x, z=z, yaw=0}, x=x, z=z+2.2, yaw=0}
end

-- Clothes are sold on the floor and in the cabins. The passage to the office behind them does not count.
local function serving(service, store, half, depth)
    store.service = service
    function store.sales(x, z)
        return math.abs(x) < half and z < -0.35 and z > -depth
    end
    return store
end

-- The tailor sews in the customer's name, so the workshop signs each piece as its maker.
local tailor = serving("tailor", site("thimble","Thimble & Tweed","Maßschneiderei · 29 Civic Avenue",667,11965), 7.9,12.5)
tailor.maker = "thimble"

local pawn = site("threetides","Three Tides Pawn","Pfandleihe · 45 East Cut Avenue",952,11869)
pawn.pawn, pawn.till = true, -3
pawn.stock = {"bat","crowbar","pack","briefcase"}

-- The till stands at the prescription counter in the right rear corner.
local drugs = site("tansy","Tansy Drugs","Drugstore mit Getränketresen · 23 Civic Avenue",533,11965)
drugs.till, drugs.counter, drugs.label = 4, -8.3, "Rezepttheke hinten rechts"
drugs.stock = {"bandage","salve","tablets","antibiotic","seeruh","windstille","tiefblau","cola","water"}

return {
    serving("shop", site("corvane","Corvane","Wäsche, Nachtmode und Lingerie · 25 Chain Street",629,11773), 10.9,20.4),
    serving("shop", site("thornbuckle","Thornbuckle","Korsagen, Harnesse und Ledermode · 15 Chain Street",245,11773), 6.9,12.5),
    tailor,
    serving("shop", site("seradine","Seradine","Abendmode und Schmuck · 27 Chain Street",667,11773), 8.9,12.5),
    serving("shop", site("pechdraht","Pechdraht","Leder, Nieten und Stiefel · 3 Civic Avenue",-200,11965), 7.4,12.5),
    serving("shop", site("klangbeton","Klangbeton","Sneaker und Clubmode · 35 Civic Avenue",1016,11965), 7.4,12.5),
    pawn,
    site("rustjaws","Rustjaws MC","Klubhaus · 5 Blackwater Boulevard",-136,12061),
    site("nightherons","Night Herons MC","Klubhaus · 19 Blackwater Boulevard",952,12061),
    drugs,
}
