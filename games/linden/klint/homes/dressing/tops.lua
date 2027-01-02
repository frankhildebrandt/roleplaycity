local Buffet = require("games.linden.klint.homes.dressing.things.buffet")
local Shelves = require("games.linden.klint.homes.dressing.things.shelves")
local Table = require("games.linden.klint.homes.dressing.things.table")
local Tops = {}
-- What may stand on a piece, by purpose. Most places stay free for the people who live there.
local groups = {
    centre={"fruit","flowers","candle","plant","letters"},
    seat={"setting","meal","mug","-","-"},
    coffee={"magazines","mug","fruit","books","candle","game"},
    beside={"remote","mug","glass","ashtray","-"},
    counter={"kettle","board","jars","toaster","utensils","coffee"},
    corner={"jars","utensils","bottles","plant","rack"},
    stove={"pot","pan","-","pot"},
    night={"books","clock","glass","open","photo"},
    dresser={"photo","flowers","books","radio","record","plant","keys"},
    small={"photo","plant","keys","candle","books"},
    desk={"laptop","papers","open"},
    tray={"pens","books","mug","letters"},
    basin={"toothbrush","soap"},
    cistern={"roll","plant","roll","-"},
    wardrobe={"luggage","-"},
    sideboard={"flowers","candle","photo","-"},
}
-- The poorest flats and the hotel hold other things.
local taste = {
    slum={
        centre={"bottles","cans","pizza"},coffee={"pizza","cans","ashtray"},counter={"cans","bottles","pizza"},corner={"bottles","cans"},
        dresser={"medicine","bottles","radio","cans"},night={"medicine","ashtray","cans"},seat={"cans","mug","-","-"},
    },
    hotel={
        centre={"fruit","flowers"},seat={"setting"},coffee={"magazines","flowers","fruit"},beside={"remote","glass","candle","-"},
        counter={"kettle","coffee"},corner={"-"},stove={"-"},night={"clock","glass","letters"},dresser={"flowers","magazines"},
        small={"candle","plant"},desk={"papers","letters"},tray={"pens"},basin={"soap"},cistern={"roll","towels"},
        sideboard={"bread","juice","plates","cake"},
    },
}
-- Places in the frame of the model: across, depth, purpose and a turn in degrees.
local tops = {
    motel_nachttisch={0.57,{0.15,0.14,"night",-15}},
    moewenhof_kommode={0.76,{-0.66,0.02,"dresser",12},{0.05,-0.05,"small"},{0.64,0,"dresser",-10}},
    lotsen_lowboard={0.62,{-0.89,0.06,"small",15},{0.89,0.06,"small",-15}},
    motel_kochfeld={0.925,{-0.17,-0.12,"stove",35}},
    motel_kuehlschrank={0.9,{-0.1,-0.05,"counter"}},
    lotsen_kombuese={0.925,{-0.16,-0.12,"counter"},{0.17,-0.17,"corner"},{-1,-0.15,"stove",30}},
    ganghof_kochzeile={0.97,{-0.93,0.17,"stove",25}},
    moewenhof_kueche={0.945,{-0.24,-0.12,"counter"},{0.08,-0.17,"corner"},{-0.9,0.12,"stove",30},{1.1,0,"small"}},
    eigenheim_wandkueche={0.925,{-1.6,-0.1,"counter"},{-1.2,-0.12,"corner"},{0.02,-0.12,"corner"},{0.5,-0.12,"stove",20}},
    lotsen_einbaukueche={0.935,{-0.1,0.17,"counter"}},
    eigenheim_kochinsel={0.92,{-0.5,0.1,"centre"}},
    klint_wohn_couchtisch={0.48,{-0.12,-0.1,"coffee"},{0.2,0.14,"beside"}},
    eigenheim_lattentisch={0.42,{-0.48,0,"coffee"},{0.35,0.15,"beside"},{0.66,-0.12,"small"}},
    motel_beistelltisch={0.56,{-0.07,-0.06,"coffee"},{0.16,0.13,"beside"}},
    eigenheim_schreibtisch={0.76,{-0.42,0.03,"desk"},{0.5,-0.14,"tray"},{0.45,0.16,"papers"}},
    restaurant_tisch={0.77,{0,0,"centre"},{-0.5,0.34,"seat"},{0.5,0.34,"seat"},{-0.5,-0.34,"seat",180},{0.5,-0.34,"seat",180}},
    restaurant_rundtisch={0.77,{0,0,"centre"},{0,0.42,"seat"},{0,-0.42,"seat",180}},
    eigenheim_tafel={0.766,{-0.84,0.36,"seat"},{0,0.38,"seat"},{0.84,0.36,"seat"},
        {-0.84,-0.36,"seat",180},{0,-0.38,"seat",180},{0.84,-0.36,"seat",180}},
    eigenheim_konsole={0.932,mirror=true,{-0.62,0.2,"sideboard"},{-0.25,0.2,"sideboard"},{0.1,0.2,"sideboard"}},
    bistrotisch={0.78,{0,0,"centre"},{0,0.36,"seat"},{0,-0.36,"seat",180}},
    kneipe_fasstisch={0.78,{0,-0.05,"centre"},{0.05,0.32,"seat"}},
    motel_waschtisch={0.8,{-0.28,-0.1,"basin"}},
    eigenheim_waschtisch={0.735,{-0.5,-0.1,"basin"},{0.5,0.05,"basin"}},
    polizei_waschbecken={0.895,{-0.26,-0.19,"basin"}},
    motel_wc={0.845,{0,-0.21,"cistern"}},
    lotsen_schrank={2.17,{0,0,"wardrobe"}},moewenhof_schrank={2.22,{0,0,"wardrobe"}},eigenheim_schrank={2.09,{0,0,"wardrobe"}},
    motel_kleiderschrank={2.2,{0,0,"wardrobe"}},
}

-- Open shelves: half width, front of the boards, room above each and their heights.
local shelves = {
    moewenhof_regal={0.46,-0.11,0.28,{0.06,0.46,0.86,1.27,1.67}},
    polizei_regal={0.6,-0.16,0.34,{0.19,0.61,1.03,1.45}},
}

-- Nothing is set where a lamp or a screen stands already. The mirror above a console belongs to the console.
local function bare(places,k,x,z,y,item)
    return places:open({x=k.x+x*k.c+z*k.s,z=k.z+z*k.c-x*k.s,w=0.2,d=0.2,low=y+0.03,high=y+0.2,item=item})
end

-- Every board holds something else, the one that the dice leave out stays empty.
local function fill(k,shelf,space,dice)
    local half,back,room,boards = unpack(shelf)
    local goods = space.kind=="store" and Shelves.store or Shelves.home
    for _,y in ipairs(boards) do
        if not dice:chance(12) then dice:pick(goods)(k:at(0,y+0.003,back),half,room,dice) end
    end
end

function Tops.draw(places,item,class,dice)
    local id = item.shape.id
    local top,shelf = tops[id],shelves[id]
    if not top and not shelf then return end
    local k,scale = places:model(item),item.scale or 1
    if shelf then return fill(k,shelf,places.space,dice) end
    local height = top[1]*scale
    for i=2,#top do
        local across,deep,group,turn = top[i][1]*scale,top[i][2]*scale,top[i][3],top[i][4]
        local thing = dice:pick(taste[class] and taste[class][group] or groups[group] or {group})
        if thing~="-" and height+0.55<places.level.clear and bare(places,k,across,deep,height,top.mirror and item) then
            (Table[thing] or Buffet[thing])(k:at(across,height,deep,turn),dice)
        end
    end
end

return Tops
