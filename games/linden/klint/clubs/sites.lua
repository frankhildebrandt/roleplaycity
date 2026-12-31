local sites = {}

-- Map arrivals face the doors from the pavement. The rooms start at the threshold.
local function add(id,address,x,z,door,kind,brand,dj)
    local site = {
        id=id, address=address, name=brand.name, description=kind.." · "..address,
        x=x, z=z+2.2, yaw=0, brand=brand, light=brand.light, hospitality=true, dj=dj,
        origin={x=x, y=0, z=z, yaw=0, c=1, s=0, door=door},
    }
    sites[#sites+1],sites[address] = site,site
end

add("rubyrooms","7 East Cut Avenue",-226,11869,16180001,"Varieté-Bar in Ruby Alley",
    {name="Ruby Rooms",mark="stone",font="serif",color=0x471920,ink=0xff9a86,light=0xe52029},
    {name="Jo Ellis",x=-5.4,z=-16.33,yaw=math.pi,platter=0.996})
add("aftercut","21 Civic Avenue",292,11965,16180002,"Tanzclub in Press Lane",
    {name="Aftercut",mark="record",font="bold",color=0x1c203c,ink=0x57f5d5,light=0x3bded7},
    {name="Cam Brooks",x=5.54,z=-10.51,yaw=math.pi/2,platter=1.156})
-- The shelter and its four seats occupy the centre bays of the tower.
add("velvetfinch","9 Crown Street",428.5,12349,16180003,"Nachtsalon in Crown Point",
    {name="Velvet Finch",mark="finch",font="serif",color=0x143635,ink=0xf5cc81,light=0xffbb66},
    {name="Rae Nolan",x=5.06,z=-8.59,yaw=math.pi/2,platter=1.156})

return sites
