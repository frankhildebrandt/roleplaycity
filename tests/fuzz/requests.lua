local targets = require("games.linden.island.atlas").targets
-- Requests a client can send, whole and broken. Each line stands for one request, the words in braces for a random value.
local Requests = {}
local random = math.random

function Requests.pick(list) return list[random(#list)] end
local pick = Requests.pick

local actions = {"use", "use", "use", "use", "ride", "ride", "ignition", "latch", "take", "take", "rotate", "fall", "jump", "cancel", "lock",
    "listen", "talk", "duty", "vest", "voice", "wave", "pose:{small}", "emote:{small}", "dance:{small}", "dance:stop", "lift:{small}",
    "bus:{word}", "travel:{place}", "ch:{word}"}

local services = {
    [[device {small}|speaker {small}|hang|pick|offer {id}|agree {number}|decline {number}|cancel|text {number} Hallo {word}
    pin {number}|card {number} {number}|call {number}|ring {small}|save {number} {word}|block {number} {small}|forget {number}
    board news|board ads|write news {word}|write ads {word}|like {small} {small}|delete {small}|cases|desk {small}|take {small}
    talk {number}|wipe {number}|read {number}|profile {word}|profile
    solve {small}|alarm {small} {word}|roof|signal {small}|ink 1 {small} {small} {word}|ink studio {small} {word}]],
    [[mail claim {mail}|mail send {mail}	{word}{line}{word}|mail send {mail}	{word}{line}Hallo{line}{word}|mail list in|mail list out
    mail open {small}|mail delete {small}|mail block {small} {mail}|mail block 1 {mail}|mail blocks]],
    [[econ view|econ view {bag}|econ lift {bag}|econ conway|econ {rev} use {bag} {small}|econ {rev} drop {bag} {small} {bag} {small}
    econ {rev} drop {bag} {small} {bag} {small} {small}|econ {rev} bind {small} {good}|econ {rev} quick {small}|econ {rev} draw
    econ {rev} buy {good} {pay}|econ {rev} cart shop {pay} 3905 43210|econ {rev} deposit {cents}|econ {rev} withdraw {cents}
    econ {rev} wire {number} {cents}|econ {rev} give {number} {cents}|econ {rev} lay {bag} {small}|econ {rev} lift {bag} {bag} {small}
    econ {rev}.{small} move {bag} {bag} {good}|econ {rev} pawn {bag} {small}|econ {rev} buy {pay} {cents} {word}
    econ {rev} sew {pay} {cents} {word}|econ {rev} service {id} fuel {cents} {pay}|econ {rev} service {id} repair {cents} {pay}
    econ {rev} rent {small} {cents}|econ {rev} rent resume|econ {rev} rent return {cents}|econ {rev} car osttor {small} 33 {cents}
    econ {rev} haul civic {cents} {word}|econ {rev} redeem {cents} {word}|econ {rev} deal {small}|econ {rev} fine {small}]],
    [[arm aim {turn} {turn}|arm strike {turn} {turn} {small} 150|arm lower|arm shoot {turn} {turn}|aid look {id}|aid rise|aid stop
    aid do bandage {id}|aid do stanch {id}|aid do defi {id}|aid do detox {id}|aid do treat {id}|aid do litter {id}]],
    [[police cuff {id} {small}|police search {id}|police seize {id} {bag} {good}|police tag {id} 250|police papers {id}|police load {id}
    police unload {id}|police lead {id}|police stop|police mend|police seal|police unseal|police barrier {small}|police collect
    police tow parken {small}|police free|file open|file status {small}|file chat {word}|file log|file people {word}|file person {number}
    file exhibits {word}|file arms {word}|file cars {word}|file keepers {word}|file yard|file label {small} {word}|file giveback {small}|file destroy {small}
    file licence {number} arms {small}|file licence {number} drive {small}|file radius {number} 250|file tow parken {small} {word}
    file free {word}|file ticket {number} {small} raub1|file read {small}|file save 0	0	einsatz	0					{word}	Text]],
    [[garage car {id}|garage all {small}|garage all {small} {word}|garage fit {id} {word}|garage fuel {id} 100|garage repair {id}
    jobs list|jobs job {small}|jobs create {rev} {word}|jobs rename {small} {rev} {small} {word}|jobs drop {small} {rev}
    jobs people {word}|jobs find {small} {word}|jobs person {word}|jobs quit {small}
    jobs log {small} {number}|jobs set {word} {small} {small}|jobs rank {small} {word}
    jobs doors {small}|jobs cars {small}|jobs pool {small}|jobs take {small} {small}|jobs back|jobs bay {small}|cars fetch  {word}|cars park  {word}
    cars lend {number} {word}|cars recall {number} {word}|deal offer {number} {cents} {word}|deal cancel|deal decline
    homes lend {word} {number}|homes recall {word} {number}|homes quit {word}|homes admit {small}
    homes decline {small}|econ view cupboard-1|econ {rev} home {cents} rent {word}|econ {rev} home {cents} extend {word}
    errand look|errand take kcpd|errand take {word}|errand deliver|errand back]],
    [[direct view|direct run weather storm {small} {small}|direct run clock {small} {small} {small}|direct run notice near 50 {small} {word}	{word}
    direct run notice all 0 {small} {word}	{word}|direct run role 30 {look} {word}|direct stop role|direct stop weather|direct stop clock
    direct stop notice {small}|direct scene {word}|direct keep {small} clock {small} {small} {small}|direct cut {small} {small} clock {small} {small} {small}
    direct keep {small} role 30 {look} {word}|direct play {small} {small} clock {small} {small} {small}|direct remove {small}|direct run hide
    direct stop hide]],
    [[figure new|figure back|figure play {small}|figure main {small}|figure play {word}|figure {word}]],
    [[jobs firm {small} {flag}|jobs firm {small} 1|jobs shop {small} {shop} {flag}|jobs shop {small} {shop} 1|jobs shops {small}|jobs company {small}
    jobs book {small} {number}|jobs stock {small}|jobs bills {small} {number}|jobs waive {small} {word} {cents}|jobs wage {small}|jobs order {small} {good} {small}
    jobs order {small} {good} -{small}|jobs bill {small} {cents}	{number}	{word}|jobs revoke {small} {small}|jobs deposit {small} {cents}
    jobs withdraw {small} {cents}|jobs transfer {small} {cents}	{number}	{word}|jobs transfer {small} {cents}	{firm}	{word}
    jobs reward {small} {cents}	{number}	{word}|econ {rev} invoice {small} {small} {pay}|econ {rev} cart {shop} {pay} {cents} {small}]],
}

-- One list for each area, so that a long one does not crowd out the others.
for i, lines in ipairs(services) do
    local list = {}
    for request in lines:gmatch("[^|\n]+") do list[#list + 1] = request:match("^%s*(.-)$") end
    services[i] = list
end

local places = {}
for id in pairs(targets) do places[#places + 1] = id end
table.sort(places)

-- Where a random destination on the map lies.
function Requests.destination()
    local target = targets[pick(places)]
    local spot = target.arrival or target
    return spot.x, spot.z
end

local values = {
    small = function() return tostring(random(0, 12)) end,
    turn = function() return tostring(random(-314, 314)) end,
    cents = function() return pick({"0", "1", "125", "700", "3905", "25000", "99999999", "100000000"}) end,
    pay = function() return pick({"cash", "bank", "card"}) end,
    good = function() return pick({"water", "bread", "apple", "bandage", "pistol", "knife", "pack", "haze", "beer", "defi", "crowbar", "locker", "neuaaa", "neuaab"}) end,
    word = function() return pick({"ben", "Anker", "ä", "%", "x y", "XX 1", "0", "-", ("z"):rep(70)}) end,
    place = function() return pick(places) end,
    look = function(crowd) return pick(crowd).state.look end,
    flag = function() return pick({"0", "1"}) end,
    shop = function() return pick({"shop", "cafe", "pizzeria", "lindwurm", "motel"}) end,
    firm = function() return pick({"Polizei", "Klinik", "Werkstatt", "Nirgendwo"}) end,
    mail = function() return pick({"kutter", "moewe", "gewitter", "anker@packetrow.klint"}) end,
    line = function() return "\n" end,
    id = function(crowd) return tostring(random(4) > 1 and random(#crowd) or random(200)) end,
    number = function(crowd) return pick(crowd).number or "100000" end,
    rev = function(_, player) return tostring(player.economy.revision) end,
    bag = function(crowd, player)
        local keys = {"pocket", "worn", "locker"}
        for _, other in ipairs({player, pick(crowd)}) do
            for _, thing in pairs(other.economy.worn.slots) do keys[#keys + 1] = thing.key end
        end
        return pick(keys)
    end,
}

local broken = {"", " ", "-1", "1e9", "0x10", "nan", "1.5", "99999999999999999999", "\t", "\n", "%d", "ä", ("9"):rep(60)}

-- Cut a request off, or put nonsense in the place of some words.
local function spoil(text)
    if random(3) == 1 then return text:sub(1, random(0, #text)) end
    if random(3) == 1 then return text .. pick({" ", "\t", "\n"}) .. pick(broken) end
    return (text:gsub("%S+", function(word) return random(4) == 1 and pick(broken) or word end))
end

local function fill(text, crowd, player)
    return (text:gsub("{(%l+)}", function(name) return values[name](crowd, player) end))
end

function Requests.action(crowd, player)
    return fill(pick(actions), crowd, player)
end

function Requests.service(crowd, player)
    local text = fill(pick(pick(services)), crowd, player)
    return "app " .. (random(3) == 1 and spoil(text) or text)
end

return Requests
