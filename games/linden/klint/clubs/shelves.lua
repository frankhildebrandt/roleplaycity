-- Stock each dresser from the worktop up. Only spare tumblers fit over the rail under the cornice.
local Shelves = {}
local beer,priel = "kneipe_kaigold","kneipe_roter_priel"
local water,glass = "shop_wasser","kneipe_wasserglas"

-- Each setting gives the model, centimetres right and forward on the board, then degrees from label out.
-- Ruby Rooms keeps the pairs facing the guests, with a second rank behind the house pour.
Shelves.ruby = {
    {
        {{beer,-53,-7,42},{beer,-42,-7,3},{beer,-48,3,9}, {water,2,3,5},{water,15,3,-6},
            {priel,46,3,-7},{priel,57,3,-16}},
        {{priel,-36,3,14},{priel,-24,4,2},{priel,-12,3,-8}, {beer,28,2,2},{beer,40,2,-12}},
        {{beer,-54,1,7},{beer,-43,1,4}, {priel,10,-6,65},{priel,21,-6,-37}},
        {{glass,-36,2,12},{glass,-24,2,-6}, {glass,35,3,3},{glass,47,3,-17}},
    },
    {
        {{priel,-55,2,11},{priel,-44,2,-5}, {water,-9,4,7},{water,4,3,-3},
            {beer,33,1,-9},{beer,44,2,-15}},
        {{beer,-44,3,15},{beer,-32,3,4}, {priel,11,-7,78},{priel,22,-7,-24},
            {priel,5,3,2},{priel,16,3,-7}},
        {{priel,-27,-5,54},{priel,-16,-5,11},{priel,-5,-5,-31}, {beer,44,3,-9},{beer,56,2,-11}},
        {{glass,-48,3,17},{glass,-36,3,4},{glass,-42,-7,-22}},
    },
}

-- Aftercut keeps water low beside the bartender. Gaps in the front rank expose the reserve.
Shelves.aftercut = {
    {
        {{water,-51,3,22},{water,-38,2,-8},{water,-45,-8,103}, {beer,-5,4,32},{beer,7,1,-17},
            {beer,44,-7,-43},{beer,49,3,-5}},
        {{beer,-46,1,19},{beer,-35,3,-4},{beer,-22,4,-33}, {water,33,2,-27}},
        {{beer,-56,-7,83},{beer,-45,-7,21},{beer,-34,-7,-61},{beer,-40,3,7},
            {beer,14,-6,133},{beer,25,-6,-8},{beer,36,-6,36}},
        {{glass,16,2,-23},{glass,28,3,10}},
    },
    {
        {{beer,-57,2,24},{beer,-46,4,5},{beer,-35,2,-21}, {water,3,-8,58},{water,16,-8,-112},
            {water,9,3,11},{water,23,4,-9}, {beer,54,3,-35}},
        {{beer,-33,-7,-56},{beer,-22,-7,91},{beer,-27,3,19}, {beer,14,2,-24},{beer,41,4,8}},
        {{beer,-50,1,18},{beer,-39,2,-7}, {beer,32,-7,41},{beer,43,-7,138},{beer,54,-7,-31}},
        {{glass,-49,3,9},{glass,-38,-2,41}},
    },
}

function Shelves.fill(site,x,z,levels)
    site:place("kneipe_regal",{x=x,z=z,yaw=90,lift=0.01})
    for i,level in ipairs(levels) do
        for _,setting in ipairs(level) do
            local id,right,forward,turn = unpack(setting)
            site:place(id,{x=x+forward/100,z=z-right/100,yaw=90+turn,lift=0.99+(i-1)*0.48})
        end
    end
end

return Shelves
