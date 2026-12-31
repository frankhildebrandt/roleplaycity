local M = require("games.linden.scenery.materials")
local Routes = require("games.linden.klint.transit.routes")
local sites = {}
local arrival = 1.86
local rows = {1.65,2.35,0.95,3.05}

-- Fill both sides of the entrance along the continuous pavement, short of the dropped kerbs.
-- Leave the whole bus stop free for boarding and getting up from the bench.
local function sidewalk(x,street)
    local offsets = {}
    -- Stagger the first sixteen within two metres of the pin, 0.65 m apart diagonally.
    -- Start opposite the door and fill the pairs with a view of the entrance first.
    for _,row in ipairs({2,4,6,5,7,0,3,1}) do
        local u = row%2==0 and 1.43 or 1.99
        local depth = 0.84+row*0.33
        offsets[#offsets+1] = {-u,depth-arrival}
        offsets[#offsets+1] = {u,depth-arrival}
    end
    for distance=2.95,math.max(street.west,street.east),0.65 do
        for _,depth in ipairs(rows) do
            for side=-1,1,2 do
                local u = side*distance
                if u>=-street.west and u<=street.east and (not street.stop or math.abs(x+u-street.stop.x)>3.75) then
                    offsets[#offsets+1] = {u,depth-arrival}
                end
            end
        end
    end
    return offsets
end

-- Map arrivals face the doors from the pavement. The rooms start at the threshold. The extra metres lengthen the hall.
local function add(id,address,x,z,door,kind,brand,dj,street,extra)
    local site = {
        id=id, address=address, name=brand.name, description=kind.." · "..address,
        x=x, z=z+arrival, yaw=0, fixed=true, distance=arrival, arrivalOffsets=sidewalk(x,street),
        brand=brand, light=brand.light, glass=brand.glass, hospitality=true, dj=dj,
        extra=extra or 6, origin={x=x, y=0, z=z, yaw=0, c=1, s=0, door=door},
    }
    sites[#sites+1],sites[address] = site,site
end

add("rubyrooms","7 East Cut Avenue",-226,11869,16180001,"Stripclub in Ruby Alley",
    {name="Ruby Rooms",mark="stone",font="serif",color=0x471920,ink=0xff9a86,light=0xe52029,
        glass=M.pane+0x050304},
    {name="Jo Ellis",x=6.05,z=-4.75,yaw=0,platter=0.996},
    {west=13,east=13},13)
add("aftercut","21 Civic Avenue",292,11965,16180002,"Tanzclub in Press Lane",
    {name="Aftercut",mark="record",font="bold",color=0x1c203c,ink=0x57f5d5,light=0x3bded7},
    {name="Cam Brooks",x=5.54,z=-10.51,yaw=math.pi/2,platter=1.156},
    {west=21,east=8})
-- The shelter and its four seats occupy the centre bays of the tower.
add("velvetfinch","9 Crown Street",428.5,12349,16180003,"Nachtsalon in Crown Point",
    {name="Velvet Finch",mark="finch",font="serif",color=0x143635,ink=0xf5cc81,light=0xffbb66},
    {name="Rae Nolan",x=5.06,z=-8.59,yaw=math.pi/2,platter=1.156},
    {west=8.5,east=29.5,stop=Routes.stops.crown})

return sites
