local Fabrics = require("games.linden.character.fabrics")
local Masks = require("games.linden.character.accessories.mask_layers")
local Brims = require("games.linden.character.accessories.hat_brims")
local Caps = require("games.linden.character.accessories.hat_caps")
local Winter = require("games.linden.character.accessories.hat_winter")
local Festival = require("games.linden.character.accessories.hat_festival")
local Baseball = require("games.linden.character.accessories.hat_baseball")
local Everyday = require("games.linden.character.accessories.hat_everyday")
local Shops = require("games.linden.character.accessories.hat_shops")
local Helmets = require("games.linden.character.accessories.hat_helmets")
local headphones = require("games.linden.character.accessories.hat_headphones")
local Peaks = require("games.linden.character.accessories.hat_peaks")
local knot = require("games.linden.character.accessories.hat_knot")
local Salon = require("games.linden.character.accessories.kaizeug.salon")
local Street = require("games.linden.character.accessories.kaizeug.street")
local Deck = require("games.linden.character.accessories.kaizeug.deck")
local Motor = require("games.linden.character.accessories.hat_motor")
local Streetwear = require("games.linden.character.accessories.streetwear")
local Headwear = {names = {"Standard"}, tilt = {}}
local cuts = {}

-- Append only. Pitch in radians clears the highest eyewear at the front of each brim.
local function add(name, build, tilt)
    local id = #Headwear.names + 1
    Headwear.names[id], cuts[id], Headwear.tilt[id] = name, build, tilt or 0
    return id
end

add("Südwester", Brims.oilskin)
add("Schiffermütze", Caps.skipper, 0.055)
add("Fischerhut", Brims.bucket, 0.085)
add("Sonnenstrohhut", Brims.sun, 0.075)
add("Baskenmütze", Caps.beret)
add("Schiebermütze", Caps.flat, 0.055)
add("Westernhut", Brims.western, 0.040)
add("Radmütze", Caps.cycling)
add("Bommelmütze", Winter.pom)
add("Blütenkranz", Festival.flowers)
add("Leuchtturmhut", Festival.lighthouse, 0.055)
add("Glockenhut", Brims.cloche, 0.060)
add("Kreissäge", Brims.boater, 0.070)
add("Fliegermütze", Winter.aviator)
add("Dreispitz", Festival.tricorn)
Headwear.paperBoat = add("Papierboot", Festival.boat, 0.025)
add("Baseballcap", Baseball.classic, 0.100)
add("Dad Cap", Baseball.dad, 0.100)
add("Snapback", Baseball.snap, 0.025)
add("Trucker-Cap", Baseball.trucker, 0.060)
add("Sportcap", Baseball.sport, 0.100)
add("Fünf-Panel-Cap", Baseball.camp, 0.025)
add("Cordcap", Baseball.cord, 0.070)
add("Cap rückwärts", Baseball.reverse)
local models = require("games.linden.brands.collections").hats.models
add(models[26].label, Everyday.docker)
add(models[27].label, Everyday.patrol, 0.080)
add(models[28].label, Everyday.slouch)
add(models[29].label, Everyday.porkpie, 0.045)
add(models[30].label, Shops.chef)
add(models[31].label, knot)
add(models[32].label, Shops.bowler, 0.035)
Headwear.rescue = add(models[33].label, Helmets.rescue)
Headwear.headphones = add(models[34].label, headphones)
Headwear.summit = add(models[35].label, Helmets.summit)
add(models[36].label, Peaks.control, 0.042)
Headwear.visor = add(models[37].label, Peaks.surf, 0.045)
add(models[38].label, Salon.top, 0.06)
add(models[39].label, Salon.homburg, 0.06)
add(models[40].label, Salon.newsboy, 0.07)
add(models[41].label, Salon.page, 0.035)
add(models[42].label, Street.spikes, 0.035)
Headwear.skate = add(models[43].label, Street.skate)
add(models[44].label, Street.durag, 0.03)
Headwear.lamp = add(models[45].label, Street.lamp)
add(models[46].label, Deck.hardhat, 0.065)
add(models[47].label, Deck.sailor, 0.035)
Headwear.polo = add(models[48].label, Deck.polo)
add(models[49].label, Deck.bush, 0.073)
function Headwear.fullFace(look)
    return look.headwear == Headwear.road or look.headwear == Headwear.flame
end

require("games.linden.character.accessories.klint.labels")(Headwear.names, "headwear")
for id, build in pairs(require("games.linden.character.accessories.klint.millinery")) do
    cuts[id], Headwear.tilt[id] = build, 0.075
end

Headwear.road = add("Nachtfahrt · Integralhelm", Motor.road)
Headwear.flame = add("Zündfunke · Flammenhelm", Motor.flame)
Headwear.shades = add("Schlagzeile · Brille im Haar", Streetwear.shades)
Headwear.studio = add("Mischpult · Cap mit Kopfhörern", Baseball.studio, 0.035)

function Headwear.worn(look)
    return Headwear.fullFace(look) or ((look.headwear or 1) > 1 or (look.hat or 1) > 1) and not Masks.visibleCrown(look)
end

function Headwear.tucksHair(look)
    if Headwear.fullFace(look) then return true end
    if Masks.visibleCrown(look) then return not Masks.eyesOnly(look) end
    if look.headwear == Headwear.shades then return false end
    return Headwear.worn(look)
end

-- Only the lengths exposed below the fitted shell are visible. Keep the saved haircut.
function Headwear.lengths(look)
    if Headwear.fullFace(look) and look.hair == 61 then return "helmetBraids" end
    if look.top == 226 and look.headwear == 18 and Headwear.worn(look) and (look.hair == 49 or look.hair == 8) then
        return "hoodLocks"
    end
end

-- Darken the lining. Use the same thread on very pale cloth so the stitching stays visible.
function Headwear.build(mesh, look, far)
    local dye = Fabrics.palette[look.hatColor or 1]
    local lining = dye - bit.rshift(bit.band(dye, 0xfcfcfc), 2)
    local piping = dye + bit.rshift(bit.band(0xffffff - dye, 0xf8f8f8), 3)
    local pale = bit.band(dye, 0xc0c0c0) == 0xc0c0c0
    if pale then piping = lining end
    local contrast = pale and Fabrics.palette[8] or 0xffe6c1
    local build = look.top == 226 and look.headwear == 18 and Baseball.hood or cuts[look.headwear]
    build(mesh, far, dye, lining, piping, contrast, look)
end

return Headwear
