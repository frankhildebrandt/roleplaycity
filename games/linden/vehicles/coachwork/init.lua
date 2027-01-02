local Body = require("games.linden.vehicles.coachwork.body")
local Bumper = require("games.linden.vehicles.coachwork.bumper")
local Cast = require("games.linden.vehicles.coachwork.cast")
local Cockpit = require("games.linden.vehicles.coachwork.cockpit")
local Deck = require("games.linden.vehicles.coachwork.deck")
local Ends = require("games.linden.vehicles.coachwork.ends")
local Fittings = require("games.linden.vehicles.coachwork.fittings")
local Flank = require("games.linden.vehicles.coachwork.flank")
local Gear = require("games.linden.vehicles.coachwork.gear")
local House = require("games.linden.vehicles.coachwork.house")
local Inside = require("games.linden.vehicles.coachwork.inside")
local Open = require("games.linden.vehicles.coachwork.open")
local Lamps = require("games.linden.vehicles.coachwork.lamps")
local Seats = require("games.linden.vehicles.coachwork.seats")
local Stern = require("games.linden.vehicles.coachwork.stern")
local Top = require("games.linden.vehicles.coachwork.top")
local cladding = require("games.linden.vehicles.coachwork.cladding")
local mask = require("games.linden.vehicles.coachwork.mask")
local rails = require("games.linden.vehicles.coachwork.rails")
local Visor = require("games.linden.vehicles.coachwork.visor")
local seal = require("games.linden.vehicles.coachwork.seal")
local seams = require("games.linden.vehicles.coachwork.seams")
local distant = require("games.linden.vehicles.coachwork.distant")
local grille = require("games.linden.vehicles.coachwork.grille")
local skirt = require("games.linden.vehicles.coachwork.skirt")
local snout = require("games.linden.vehicles.coachwork.snout")
local engine = require("games.linden.vehicles.coachwork.engine")
local airbox = require("games.linden.vehicles.coachwork.airbox")
local canards = require("games.linden.vehicles.coachwork.canards")
local vents = require("games.linden.vehicles.coachwork.vents")
local blades = require("games.linden.vehicles.coachwork.blades")
local casts = setmetatable({}, {__mode = "k"})

local function shape(spec, level)
    local cast = Cast.new()
    local body = Body.new(cast, spec, level, Cast.paint, Cast.roof)
    if level == 2 then
        distant(body)
        return cast
    end
    local flank = Flank.columns(body)
    Flank.build(body, flank)
    Flank.wells(body, flank)
    if not body.near then Flank.lines(body) end
    Deck.build(body, flank)
    if spec.coach.mask then mask(body)
    elseif spec.coach.snout then snout(body, flank)
    else
        local opening, left = Ends.nose(body)
        if opening then grille(body, opening) end
        Lamps.head(body, left)
    end
    if spec.coach.stern then Stern.build(body) else Lamps.tail(body, Ends.tail(body)) end
    if spec.coach.soft then Open.build(body)
    else
        House.build(body)
        Top.build(body)
        Inside.build(body)
    end
    Bumper.build(body)
    Fittings.build(body, flank)
    if spec.coach.cladding then cladding(body) end
    if spec.coach.skirt then skirt(body) end
    if spec.coach.vents then vents(body) end
    if spec.coach.blades then blades(body) end
    if spec.coach.engine and body.near then engine(body) end
    if spec.coach.airbox then airbox(body) end
    if spec.coach.canards and body.near then canards(body) end
    if spec.coach.gear then Gear.build(body) end
    if spec.coach.rails then rails(body) end
    if spec.coach.visor then Visor.build(body) end
    Seats.build(body)
    if spec.coach.trim then Cockpit.build(body) end
    seams(body)
    if spec.coach.sealed and body.near then seal(body) end
    return cast
end

-- Draw the body of a model with "coach" curves in two colours. Level 0 is close, 1 in the middle and 2 far away.
return function(g, spec, level, paint, roof)
    casts[spec] = casts[spec] or {}
    casts[spec][level] = casts[spec][level] or shape(spec, level)
    casts[spec][level]:pour(g, paint, roof)
end
