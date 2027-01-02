-- Furniture per room and price level. Each entry offers alternatives, "-" leaves the place empty.
local Pieces = {}

-- The same number always chooses the same piece.
function Pieces.pick(list,seed) return list[seed%#list+1] end

local sofas = {
    reich={"klint_wohn_leinensofa","eigenheim_samtsofa"},gehoben={"eigenheim_leinensofa","eigenheim_samtsofa","lichtflut_sofa"},
    mittel={"moewenhof_sofa","lichtflut_sofa","eigenheim_samtsofa"},arm={"moewenhof_sofa","motel_sessel","ironhook_armchair_chestnut"},
    slum={"motel_sessel","-","ironhook_armchair_blue"},
}
local chairs = {
    reich={"klint_wohn_sessel"},gehoben={"klint_wohn_sessel","eigenheim_flechtstuhl"},
    mittel={"motel_sessel","eigenheim_flechtstuhl","-"},arm={"-","stuhl"},slum={"-"},
}
local shelves = {
    reich={"eigenheim_buecherwand"},gehoben={"eigenheim_buecherwand","lotsen_buecher"},
    mittel={"moewenhof_regal","lotsen_buecher","polizei_regal"},arm={"moewenhof_regal","-","polizei_regal"},slum={"-","baudi_haus_kartons"},
}
local screens = {
    reich={"lotsen_lowboard"},gehoben={"lotsen_lowboard"},mittel={"lotsen_lowboard","moewenhof_kommode"},
    arm={"moewenhof_kommode","-"},slum={"-"},
}
local tables = {
    reich={"klint_wohn_couchtisch"},gehoben={"klint_wohn_couchtisch","eigenheim_lattentisch"},
    mittel={"motel_beistelltisch","eigenheim_lattentisch","klint_wohn_couchtisch"},arm={"motel_beistelltisch","-"},slum={"-"},
}
local rugs = {
    reich={"klint_teppich_crown","klint_teppich_flint"},gehoben={"klint_teppich_hafen","klint_teppich_rund"},
    mittel={"moewenhof_teppich","klint_teppich_hotel","-"},arm={"motel_teppich","-"},slum={"-"},
}
local dining = {
    reich={"eigenheim_tafel","restaurant_rundtisch"},gehoben={"restaurant_tisch","restaurant_rundtisch"},
    mittel={"restaurant_tisch","bistrotisch","kneipe_fasstisch"},arm={"bistrotisch","kneipe_fasstisch"},slum={"-","kneipe_fasstisch"},
}
local seats = {
    reich="restaurant_stuhl",gehoben="restaurant_stuhl",mittel="bugholzstuhl",arm="stuhl",slum="stuhl",
}
local double = {
    reich={"eigenheim_polsterbett"},gehoben={"eigenheim_polsterbett","eigenheim_sprossenbett"},
    mittel={"eigenheim_sprossenbett","motel_doppelbett"},arm={"motel_doppelbett","motel_einzelbett"},slum={"wald_eisenbett","story_schlafsack"},
}
local single = {
    reich={"eigenheim_kojenbett"},gehoben={"eigenheim_kojenbett"},mittel={"eigenheim_kojenbett","motel_einzelbett"},
    arm={"motel_einzelbett","wald_eisenbett"},slum={"wald_eisenbett","story_schlafsack"},
}
local wardrobes = {
    reich={"eigenheim_ankleide"},gehoben={"eigenheim_schrank","lotsen_schrank"},mittel={"lotsen_schrank","moewenhof_schrank"},
    arm={"motel_kleiderschrank","krankenhaus_schrank"},slum={"-","baudi_haus_kartons"},
}
local kitchens = {
    reich={"eigenheim_wandkueche"},gehoben={"eigenheim_wandkueche","lotsen_einbaukueche"},
    mittel={"moewenhof_kueche","ganghof_kochzeile","lotsen_kombuese"},arm={"ganghof_kochzeile","lotsen_kombuese"},
    slum={"lotsen_kombuese","ganghof_kochzeile"},
}
local basins = {
    reich={"eigenheim_waschtisch"},gehoben={"eigenheim_waschtisch"},mittel={"motel_waschtisch","eigenheim_waschtisch"},
    arm={"motel_waschtisch","polizei_waschbecken"},slum={"polizei_waschbecken"},
}
local tubs = {
    reich={"eigenheim_wanne"},gehoben={"eigenheim_wanne","eigenheim_dusche"},mittel={"lotsen_wanne","motel_dusche"},
    arm={"motel_dusche"},slum={"motel_dusche"},
}
local plants = {"krankenhaus_gruenpflanze","zitrusbaum","-","pflanzkuebel","-"}
local pictures = {"klint_bild_beton","klint_bild_kupfer","klint_bild_regen","klint_bild_nacht","klint_bild_pylon","klint_bild_werft","klint_bild_fassade","klint_bild_kaskade","-"}
-- Nobody in the poorest flats owns a framed print or a tree in a pot.
local function framed(class) return class=="slum" and {"-"} or pictures end
local function potted(class) return class=="slum" and {"-"} or plants end

local bicycles = {reich={"-"},gehoben={"-"},mittel={"moewenhof_fahrrad","ganghof_fahrrad","-"},arm={"ganghof_fahrrad","-"},slum={"-"}}

Pieces.lamps = {
    reich={"klint_wohn_korbleuchte","eigenheim_deckenlicht"},gehoben={"eigenheim_deckenlicht","klint_wohn_korbleuchte"},
    mittel={"eigenheim_deckenlicht","motel_pendelleuchte"},arm={"eigenheim_deckenlicht"},slum={"eigenheim_deckenlicht"},
}
Pieces.stool = seats
Pieces.rugs = rugs
Pieces.tables = tables

-- Modules that stand side by side and count as one piece.
Pieces.rows = {
    pantry={"motel_spuele","motel_kochfeld","motel_kuehlschrank"},
    pantry_small={"motel_spuele","motel_kochfeld"},
}

-- Fixed equipment comes first. An empty flat keeps it and leaves out everything else.
-- Each room offers sets from the wanted pieces down to the smallest ones, given with their scale.
Pieces.fixed = {
    kitchen=function(class,seed)
        return {{{id=Pieces.pick(kitchens[class],seed)}},{{id="lotsen_kombuese"}},{{id="pantry"}},{{id="pantry_small"},{id="motel_kuehlschrank"}},{{id="pantry_small"}}}
    end,
    bath=function(class,seed)
        local tub,basin = {id=Pieces.pick(tubs[class],seed)},{id=Pieces.pick(basins[class],seed+2)}
        local shower,toilet,sink = {id="motel_dusche",scale=0.8},{id="motel_wc",scale=0.9},{id="polizei_waschbecken",scale=0.75}
        return {{tub,{id="motel_wc"},basin},{tub,toilet,sink},{shower,toilet,basin},{shower,toilet,sink}}
    end,
}

Pieces.loose = {
    living=function(class,alone,area)
        local list = {{sofas[class],"wall",group="lounge"},{screens[class],"wall",group="screen"}}
        if alone then table.insert(list,1,{single[class],"corner",use="bed"}) end
        list[#list+1] = {dining[class],"free",group="dining"}
        list[#list+1] = {shelves[class],"wall",use="front"}
        list[#list+1] = {chairs[class],"corner"}
        list[#list+1] = {potted(class),"corner"}
        list[#list+1] = {{"moewenhof_stehlampe","-"},"corner"}
        list[#list+1] = {framed(class),"picture"}
        if area>38 then
            for _,entry in ipairs({{sofas[class],"wall",group="lounge"},{chairs[class],"corner"},{{"zitrusbaum","pflanzkuebel"},"corner"},
                {shelves[class],"wall",use="front"},{dining[class],"free",group="dining"}}) do list[#list+1] = entry end
        end
        return list
    end,
    bed=function(class,_,area,alcove)
        return {{(area>10 or alcove) and double[class] or single[class],"corner",group="bed",use="bed",fallback="motel_einzelbett"},{wardrobes[class],"wall",use="front"},
            {{"eigenheim_schreibtisch","-","moewenhof_kommode"},"wall",group="desk"},{potted(class),"corner"},{framed(class),"picture"}}
    end,
    kitchen=function(class)
        return {{dining[class],"free",group="dining"}}
    end,
    hall=function(class)
        return {{class=="slum" and {"-"} or {"moewenhof_kommode","-","-"},"wall"},{framed(class),"picture"}}
    end,
    study=function(class)
        return {{{"eigenheim_schreibtisch"},"wall",group="desk"},{shelves[class],"wall",use="front"},{chairs[class],"corner"},{plants,"corner"},{pictures,"picture"}}
    end,
    -- Only the villa with a floor plan of its own has these rooms. Its arrangement fills them.
    spa=function() return {} end,
    cinema=function() return {} end,
    garage=function()
        return {{{"polizei_regal"},"wall"},{{"moewenhof_fahrrad","ganghof_fahrrad"},"wall"},{{"ganghof_fahrrad"},"wall"},{{"baudi_haus_kartons"},"corner"}}
    end,
    store=function()
        return {{{"polizei_regal","moewenhof_regal"},"wall"},{{"baudi_haus_kartons","motel_kofferablage","-"},"corner"}}
    end,
    laundry=function()
        return {{{"waescherei_waschmaschine_en"},"wall"},{{"waescherei_waschmaschine_en"},"wall"},{{"waescherei_trockner_en"},"wall"},
            {{"waescherei_buegeltisch","waescherei_wagen"},"free"}}
    end,
    bins=function()
        return {{{"story_restmuell"},"wall"},{{"story_altpapier"},"wall"},{{"ganghof_fahrrad","moewenhof_fahrrad"},"wall"},{{"moewenhof_fahrrad"},"wall"}}
    end,
    cellar=function()
        return {{{"polizei_regal"},"wall"},{{"baudi_haus_kartons"},"wall"},{{"polizei_regal"},"wall"},{{"baudi_haus_kartons"},"corner"},{{"ganghof_fahrrad"},"wall"}}
    end,
    lounge=function(class)
        return {{sofas[class],"wall",group="lounge"},{sofas[class],"wall"},{{"eigenheim_buecherwand"},"wall"},{dining[class],"free",group="dining"},
            {plants,"corner"},{pictures,"picture"}}
    end,
    lobby=function()
        return {{plants,"corner"},{plants,"corner"}}
    end,
    entrance=function(class)
        return {{potted(class),"corner"},{bicycles[class],"wall"}}
    end,
    balcony=function()
        return {{{"eigenheim_terrassensessel","lotsen_deckstuhl","-","eigenheim_flechtstuhl"},"corner"},{{"motel_kuebel","pflanzkuebel","-"},"corner"}}
    end,
    terrace=function()
        return {{{"inselgut_bank"},"wall"},{{"pflanzkuebel"},"corner"},{{"pflanzkuebel"},"corner"},{{"lotsen_waesche"},"free"},{{"inselgut_bank"},"wall"},
            {{"lotsen_deckstuhl"},"corner"},{{"lotsen_deckstuhl"},"corner"}}
    end,
    garden=function()
        return {{{"lotsen_waesche","-","inselgut_bank"},"free"},{{"pflanzkuebel","motel_kuebel"},"corner"},{{"eigenheim_terrassensessel","-"},"corner"}}
    end,
}

return Pieces
