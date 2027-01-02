-- First aid. The server checks every step, counts the time and only tells the clinic what caused an unconsciousness.
local Bags = require("games.linden.economy.bags")
local Carried = require("games.linden.economy.carried")
local Cart = require("games.linden.economy.cart")
local Measures = require("games.linden.aid.measures")
local Medics = require("games.linden.aid.medics")
local Needs = require("games.linden.economy.needs")
local Reach = require("games.linden.aid.reach")
local Record = require("games.linden.economy.record")
local Recovery = require("games.linden.economy.recovery")
local Stations = require("games.linden.jobs.stations")
local Wounds = require("games.linden.combat.wounds")
local Aid = {}

-- The economy asks this module about bandages, so it can only be loaded later.
local function service()
    return require("games.linden.economy.service")
end

local function unconscious(player) return player.economy.rest > 0 end

-- What would help this person, regardless of who is asking.
local useful = {}

function useful.look() return true end
function useful.stanch(patient) return patient.injury ~= nil and patient.injury.bleeding ~= nil end

function useful.bandage(patient)
    local injury = patient.injury
    return injury ~= nil and not injury.dressed and (unconscious(patient) or patient.wounds ~= nil)
end

function useful.defi(patient) return unconscious(patient) end

function useful.detox(patient)
    if unconscious(patient) then return patient.faint ~= nil and patient.faint.cause == "overdose" end
    return patient.economy.risk > 0
end

function useful.treat(patient) return patient.wounds ~= nil or patient.injury ~= nil and unconscious(patient) end

-- Nobody gets a second prescription of a kind as long as the first one is on the person.
for _, id in ipairs({"relief", "seeruh", "windstille", "tiefblau"}) do
    useful[id] = function(patient)
        return not unconscious(patient) and (patient.wounds or 0) >= Wounds.hurt and not Carried.find(patient.economy, Measures[id].grants)
    end
end

function useful.germs(patient)
    return not unconscious(patient) and patient.wounds ~= nil and patient.injury ~= nil and patient.injury.lasting ~= nil
        and not Carried.find(patient.economy, "germscript")
end

-- Only somebody on the ground has to be lifted.
function useful.litter(patient, world)
    return patient.state.ragdoll == true and not patient.state.bed and world.litters:beside(patient) ~= nil
end

-- What is left to do for the dead.
local last = {look = true, litter = true}

-- "ok", or what is missing: the article or the clinic around the patient. Nothing for somebody without the training.
local function state(world, helper, patient, measure)
    if patient.dead and not last[measure.id] then return end
    if measure.medic and not Medics.is(helper) or not useful[measure.id](patient, world) then return end
    if measure.ward and Stations.at(patient.x, patient.z) ~= 2 then return "ward" end
    return measure.item and not Carried.find(helper.economy, measure.item) and "item" or "ok"
end

local function bit(value) return value and 1 or 0 end

local function level(patient)
    local faint, wounds = patient.faint, patient.wounds or 0
    if unconscious(patient) and faint and faint.cause == "wound" or wounds >= Wounds.severe then return 3 end
    return wounds >= Wounds.hurt and 2 or wounds > 0 and 1 or 0
end

-- The findings. After a measure they only matter if there is more to do. Everybody sees blood and bandages, the kinds of
-- wounds and the cause take training.
local function report(exchange, helper, patient, asked)
    local medic, injury, offers = Medics.is(helper), patient.injury or {}, {}
    for _, measure in ipairs(Measures) do
        local now = measure.id ~= "look" and state(exchange.sim.world, helper, patient, measure)
        if now then offers[#offers+1] = measure.id .. ":" .. now end
    end
    if #offers == 0 and not asked then return end
    local cause = patient.dead and "dead" or medic and (unconscious(patient) and (patient.faint and patient.faint.cause or "unknown")
        or patient.economy.risk > 0 and "danger" or patient.economy.effect and "effect") or "-"
    exchange.send(helper.id, ("aid patient %d %d %d %d %d %d %s %d %d %d %s"):format(patient.id, bit(not unconscious(patient)),
        level(patient), bit(injury.bleeding), bit(injury.dressed), bit(medic and injury.lasting), cause,
        medic and injury.shot or 0, medic and injury.stab or 0, medic and injury.blow or 0,
        #offers > 0 and table.concat(offers, ",") or "-"))
end

local function finish(player)
    player.care, player.state.tend = nil, nil
end

-- End a measure early without using anything up.
function Aid.stop(exchange, player, reason)
    local care = player.care
    if not care then return false end
    finish(player)
    exchange.send(player.id, "aid stop " .. (reason or "moved"))
    if care.patient ~= player and exchange.sim.players[care.patient.id] == care.patient then
        exchange.send(care.patient.id, "aid stop left")
    end
    return true
end

-- Nobody does two things at once, first aid or the work of the police.
local function occupied(exchange, player)
    return player.care ~= nil or exchange.police:working(player)
end

local function treated(sim, helper, patient)
    for _, other in pairs(sim.players) do
        if other ~= helper and other.care and other.care.patient == patient then return true end
    end
end

local function posture(player, patient)
    local s = patient.state
    return (player == patient or s.ragdoll or s.sitting) and 1 or 2
end

local function begin(exchange, player, patient, measure)
    player.care = {measure = measure, patient = patient, left = measure.seconds}
    local s = player.state
    s.weapon, s.aim, player.facing, player.aimed, player.attack = nil, nil, nil, nil, nil
    s.activity, s.remaining, s.wave, s.emote, player.dance = nil, nil, 0, nil, nil
    s.tend = posture(player, patient)
    if patient ~= player then
        player.yaw = math.atan2(player.x - patient.x, player.z - patient.z)
        if measure.id ~= "look" then exchange.send(patient.id, "aid from " .. measure.id) end
    end
    exchange.send(player.id, "aid begin " .. measure.id .. " " .. measure.seconds)
end

-- Return the reason if the measure cannot start.
local function start(exchange, player, patient, measure)
    local able = Reach.free(player) or patient and Reach.attends(exchange.sim.world, player, patient)
    if occupied(exchange, player) or not able or player.state.activity then return "busy" end
    if not patient or not Reach.to(exchange.sim.world, player, patient) then return "far" end
    if measure.id == "look" and not Reach.needs(player, patient) then return "fine" end
    if treated(exchange.sim, player, patient) then return "taken" end
    local now = state(exchange.sim.world, player, patient, measure)
    if now ~= "ok" then return now or "fine" end
    begin(exchange, player, patient, measure)
end

-- A bandage for the own wounds. Nobody can use a defibrillator on themselves.
function Aid.use(exchange, player, id)
    if id == "defi" then return Carried.find(player.economy, id) and "others" or "missing" end
    if id ~= "bandage" then return end
    if not Carried.find(player.economy, id) then return "missing" end
    if occupied(exchange, player) or not Reach.free(player) then return "busy" end
    if not useful.bandage(player) then return "satisfied" end
    begin(exchange, player, player, Measures.bandage)
    return "bandaging"
end

local function wake(exchange, patient)
    patient.economy.rest = 0
    Needs.refresh(patient.economy)
    Wounds.wake(patient)
    Recovery.awake(exchange, patient)
    service().keys(exchange, patient)
end

local effects = {}
Aid.effects = effects

function effects.stanch(_, patient) patient.injury.bleeding = nil end

function effects.bandage(_, patient)
    patient.injury.bleeding, patient.injury.dressed = nil, true
end

effects.defi = wake

function effects.detox(exchange, patient)
    local e = patient.economy
    e.effect, e.remaining, e.risk = nil, 0, 0
    if unconscious(patient) then return wake(exchange, patient) end
    e.revision = Record.next(e)
    service().keys(exchange, patient)
end

function effects.treat(exchange, patient)
    if unconscious(patient) then wake(exchange, patient) end
    Wounds.cure(patient)
end

-- The time has been enough for somebody else to take the stretcher.
function effects.litter(exchange, patient)
    local litters = exchange.sim.world.litters
    local litter = litters:beside(patient)
    if litter then litters:lay(litter, patient) end
end

-- Take the article from wherever it is by now. If the profile cannot be written, nothing has happened.
local function spend(exchange, player, measure)
    if not measure.spent then return true end
    local draft = Record.copy(player.economy)
    local place = Carried.find(draft, measure.item)
    if not place then return false end
    Bags.take(place.bag, place.slot, true)
    return service().commit(exchange.sim, player, draft)
end

-- Put the granted article into the bags of the patient. Returns the reason if that fails.
local function hand(exchange, patient, measure)
    local draft = Record.copy(patient.economy)
    if Cart.grant(draft, measure.grants) ~= "added" then return "full" end
    if not service().commit(exchange.sim, patient, draft) then return "changed" end
    exchange.send(patient.id, "econ keys " .. patient.economy.revision)
    exchange.send(patient.id, "econ note script")
end

-- The article is gone as soon as it is spent, so its effect comes before anything else that could fail. No measure both
-- spends and grants something.
local function complete(exchange, player, care)
    local measure, patient = care.measure, care.patient
    if state(exchange.sim.world, player, patient, measure) ~= "ok" or not spend(exchange, player, measure) then
        return Aid.stop(exchange, player, "changed")
    end
    local refusal = measure.grants and hand(exchange, patient, measure)
    if refusal then return Aid.stop(exchange, player, refusal) end
    local effect = effects[measure.id]
    if effect then effect(exchange, patient) end
    finish(player)
    if measure.spent then exchange.send(player.id, "econ keys " .. player.economy.revision) end
    if effect then
        local Influence = require("games.linden.influence")
        patient.state.influence = Wounds.visible(patient) or Influence.visible(patient.economy)
        if exchange.sim.profiles then exchange.sim.profiles:save(patient) end
    end
    exchange.send(player.id, "aid done " .. measure.id)
    if patient == player then return end
    if measure.id ~= "look" then exchange.send(patient.id, "aid stop over") end
    report(exchange, player, patient, measure.id == "look")
end

-- Everybody sees the bandage, also on somebody unconscious.
function Aid.show(player)
    player.state.dressed = player.injury and player.injury.dressed or nil
end

-- Any step, blow or phone ends the work, and so does a patient who leaves.
function Aid.step(exchange, player, move, dt)
    local care = player.care
    if not care then return end
    local patient = care.patient
    if move and (move.x ~= 0 or move.z ~= 0) or player.state.activity
        or not (patient == player and Reach.free(player) or Reach.ready(exchange.sim.world, player, patient)) then
        return Aid.stop(exchange, player, "moved")
    end
    if patient ~= player and (exchange.sim.players[patient.id] ~= patient
        or not Reach.to(exchange.sim.world, player, patient, Reach.distance + Reach.slack)) then
        return Aid.stop(exchange, player, "gone")
    end
    player.state.tend = posture(player, patient)
    care.left = care.left - dt
    if care.left <= 0 then complete(exchange, player, care) end
end

-- After two minutes nobody has to wait for the clinic any longer, except under the permadeath flag.
local function rise(exchange, player)
    local faint = player.faint
    if not unconscious(player) or not faint or not faint.served or faint.doomed or faint.lying < Needs.recovery
        or player.dead then return end
    wake(exchange, player)
    player.state.influence = Wounds.visible(player)
end

local function afford(sim, player)
    local credits = math.min(4, (player.aidCredits or 4) + (sim.tick - (player.aidTick or sim.tick)) / 20)
    player.aidTick, player.aidCredits = sim.tick, credits >= 1 and credits - 1 or credits
    return credits >= 1
end

function Aid.receive(exchange, player, data)
    local sim = exchange.sim
    if sim.players[player.id] ~= player or not player.created or not afford(sim, player) then return end
    if data == "rise" then return rise(exchange, player) end
    if unconscious(player) then return end
    local id, target = data:match("^do (%a+) (%d%d?%d?)$")
    if not id then id, target = data:match("^(look) (%d%d?%d?)$") end
    local measure = Measures[id]
    if type(measure) ~= "table" then return end
    local reason = start(exchange, player, sim.players[tonumber(target)], measure)
    if reason then exchange.send(player.id, "aid stop " .. reason) end
end

return Aid
