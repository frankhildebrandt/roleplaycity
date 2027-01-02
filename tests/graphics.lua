if arg[2] == "postures" then return require("tests.postures_graphics") end
if arg[2] == "gait_sheet" then return require("tests.gait_sheet") end
if arg[2] == "clipping" then return require("tests.clipping_graphics") end
if arg[2] == "boarding" then return require("tests.boarding_graphics") end
if arg[2] == "doors" then return require("tests.doors_graphics") end
if arg[2] == "underboob" then return require("tests.underboob_graphics") end
if arg[2] == "waist_layers" then return require("tests.waist_layers_graphics") end
if arg[2] == "harness" then return require("tests.harness_graphics") end
if arg[2] == "taschen" then return require("tests.gear_graphics") end
if arg[2] == "charaktertod" then return require("tests.fate.graphics") end
if arg[2] == "konsum" then return require("tests.consume_graphics") end
if arg[2] == "uebergabe" then return require("tests.handover_graphics") end
if arg[2] == "handel" then return require("tests.handel_graphics") end
if arg[2] == "taschensitz" then return require("tests.gear_fit") end
if arg[2] == "taschenkosten" then return require("tests.gear_cost") end
if arg[2] == "lining" then return require("tests.sheer_lining") end
if arg[2] == "corvane" then return require("tests.corvane_gallery") end
if arg[2] == "sheer" then return require("tests.sheer_graphics") end
if arg[2] == "bare_cover" then return require("tests.bare_cover") end
if arg[2] == "streetwear" then return require("tests.streetwear_graphics") end
if arg[2] == "tailor_zones" then return require("tests.zones_graphics") end
if arg[2] == "appliques" then return require("tests.applique_graphics") end
if arg[2] == "sets" then return require("tests.sets_graphics") end
if arg[2] == "auftauchen" then return require("tests.arrival_cost") end
if arg[2] == "ankunftsbilder" then return require("tests.arrival_pictures") end
if arg[2] == "activity" then return require("tests.activity_graphics") end
if arg[2] == "loading" then return require("tests.loading_graphics") end
if arg[2] == "ohnmacht" then return require("tests.police.fallen_graphics") end
if arg[2] == "ueberfall" then return require("tests.robbery.graphics") end
if arg[2] == "polizeimenue" then return require("tests.police.menu_graphics") end
if arg[2] == "join" then return require("tests.join_graphics") end
if arg[2] == "passengers" then return require("tests.passengers_graphics") end
if arg[2] == "klint_fashion" then return require("tests.klint_fashion_graphics") end
if arg[2] == "highside" then return require("tests.highside_graphics") end
if arg[2] == "klint_cloth" then return require("tests.klint_cloth_graphics") end
if arg[2] == "klint_map" then return require("tests.klint_map_graphics") end
if arg[2] == "klint_roofs_cost" then return require("tests.klint_roofs_cost") end
if arg[2] == "klint_roofs" then return require("tests.klint_roofs_graphics") end
if arg[2] == "klint_facades" then return require("tests.klint_facades_graphics") end
if arg[2] == "klint" then return require("tests.klint_graphics") end
if arg[2] == "estate" then return require("tests.estate_graphics") end
if arg[2] == "klint_beach" then return require("tests.klint_beach_graphics") end
if arg[2] == "klint_tides" then return require("tests.klint_tides_graphics") end
if arg[2] == "klint_saltlight" then return require("tests.klint_saltlight_graphics") end
if arg[2] == "driver" then
    print("SDL3 GPU driver: " .. window.compiledBackend())
    return
end
if arg[2] == "display" then return require("tests.gpu_display") end
if arg[2] == "depth" then return require("tests.depth") end
if arg[2] == "vertex_paint" then return require("tests.vertex_paint_graphics") end
if arg[2] == "photo_pixels" then return require("tests.photo_pixels") end
if arg[2] == "readback" then return require("tests.readback") end
if arg[2] == "windows" then return require("tests.window_graphics") end
if arg[2] == "wohnblock" then return require("tests.blocks_graphics") end
if arg[2] == "lod" then return require("tests.lod_graphics") end
if arg[2] == "alleys" then return require("tests.alleys_graphics") end
if arg[2] == "gardens" then return require("tests.gardens_graphics") end
if arg[2] == "marsh" then return require("tests.marsh_graphics") end
if arg[2] == "districts" then return require("tests.city_graphics") end
if arg[2] == "summer" then return require("tests.summer_graphics") end
if arg[2] == "traces" then return require("tests.traces_graphics") end
if arg[2] == "rundgang" then return require("tests.arrivals_tour") end
if arg[2] == "wagenschau" then return require("tests.car_show") end
if arg[2] == "wagenkosten" then return require("tests.car_cost") end
if arg[2] == "microdetails" then return require("tests.microdetails_graphics") end
if arg[2] == "traces_cost" then return require("tests.traces_cost") end
if arg[2] == "coastline" then return require("tests.coastline_graphics") end
if arg[2] == "fishery" then return require("tests.fishery_graphics") end
if arg[2] == "cape" then return require("tests.cape_graphics") end
if arg[2] == "moewenhof" then return require("tests.moewenhof_graphics") end
if arg[2] == "gaengeviertel" then return require("tests.gaengeviertel_graphics") end
if arg[2] == "asphalt" then return require("tests.asphalt_graphics") end
if arg[2] == "woodland" then return require("tests.woodland_graphics") end
if arg[2] == "lotsenreihe" then return require("tests.lotsenreihe_graphics") end
if arg[2] == "eigenheim" then return require("tests.eigenheim_graphics") end
if arg[2] == "figure" then return require("tests.figure_graphics") end
if arg[2] == "torso" then return require("tests.torso_graphics") end
if arg[2] == "combinations" then return require("tests.combinations_graphics") end
if arg[2] == "armwear" then return require("tests.armwear_graphics") end
if arg[2] == "rettungswagen" then return require("tests.ambulance_graphics")() end
if arg[2] == "trage" then return require("tests.litter_graphics")() end
if arg[2] == "verband" then return require("tests.bandage_graphics")() end
if arg[2] == "jewellery" then return require("tests.jewellery_graphics") end
if arg[2] == "belts" then return require("tests.belts_graphics") end
if arg[2] == "headwear" then return require("tests.headwear_graphics") end
if arg[2] == "masks" then return require("tests.masks_graphics") end
if arg[2] == "skirts" then return require("tests.skirts_graphics") end
if arg[2] == "bottoms_night" then return require("tests.bottoms_night_graphics") end
if arg[2] == "workwear" then return require("tests.workwear_graphics") end
if arg[2] == "fabrics" then return require("tests.fabric_graphics") end
if arg[2] == "breeze_shoes" then return require("tests.breeze_shoes_graphics") end
if arg[2] == "salon_shoes" then return require("tests.salon_shoes_graphics") end
if arg[2] == "footwear" then return require("tests.footwear_graphics") end
if arg[2] == "tops" then return require("tests.tops_graphics") end
if arg[2] == "bottoms" then return require("tests.bottoms_graphics") end
if arg[2] == "stockings" then return require("tests.stockings_graphics") end
if arg[2] == "closure" then return require("tests.coat_closure_graphics") end
if arg[2] == "coats" then return require("tests.coats_graphics") end
if arg[2] == "swimwear" then return require("tests.swimwear_graphics") end
if arg[2] == "costumes" then return require("tests.costumes_graphics") end
if arg[2] == "body_hair" then return require("tests.body_hair_graphics") end
if arg[2] == "body_hair_cost" then return require("tests.body_hair_cost") end
if arg[2] == "underwear" then return require("tests.underwear_graphics") end
if arg[2] == "briefs" then return require("tests.briefs_graphics") end
if arg[2] == "shadows" then return require("tests.shadow_origin") end
if arg[2] == "neighbours" or arg[2] == "streets" then return require("tests.street_graphics") end
if arg[2] == "workshop" then return require("tests.workshop_graphics") end
if arg[2] == "antialias" then return require("tests.antialias") end
if arg[2] == "postprocess" then return require("tests.postprocess") end
if arg[2] == "focus" then return require("tests.focus") end
if arg[2] == "surroundings" then return require("tests.surroundings") end
if arg[2] == "polish" then return require("tests.polish") end
if arg[2] == "bounce" then return require("tests.bounce") end
if arg[2] == "sashes" then return require("tests.sashes") end
if arg[2] == "mirrors" then return require("tests.mirrors") end
if arg[2] == "joints" then return require("tests.joints") end
if arg[2] == "panes" then return require("tests.panes") end
if arg[2] == "looking_glass" then return require("tests.looking_glass") end
if arg[2] == "spots" then return require("tests.spots") end
if arg[2] == "casts" then return require("tests.casts") end
if arg[2] == "lit_signs" then return require("tests.lit_signs") end
if arg[2] == "lamp_glass" then return require("tests.lamp_glass") end
if arg[2] == "thin_glass" then return require("tests.thin_glass_graphics") end
if arg[2] == "gorge" then return require("tests.gorge") end
if arg[2] == "skyline" then return require("tests.skyline") end
if arg[2] == "steam" then return require("tests.steam") end
if arg[2] == "iris" then return require("tests.iris") end
if arg[2] == "twilight" then return require("tests.twilight") end
if arg[2] == "storm" then return require("tests.storm") end
if arg[2] == "fronts" then return require("tests.fronts_graphics") end
if arg[2] == "swell" then return require("tests.swell_graphics") end
if arg[2] == "portraits" then return require("tests.portraits") end
if arg[2] == "crowns" then return require("tests.crowns") end
if arg[2] == "sunrays" then return require("tests.sunrays") end
if arg[2] == "undergrowth" then return require("tests.undergrowth") end
if arg[2] == "grass" then return require("tests.grass") end
if arg[2] == "trodden" then return require("tests.trodden") end
if arg[2] == "ripples" then return require("tests.ripples") end
if arg[2] == "relief" then return require("tests.relief") end
if arg[2] == "moods" then return require("tests.moods_graphics") end
if arg[2] == "chipped" then return require("tests.chipped") end
if arg[2] == "penumbra" then return require("tests.penumbra") end
if arg[2] == "window_light" then return require("tests.window_light") end
if arg[2] == "neon" then return require("tests.neon") end
if arg[2] == "daylight" then return require("tests.daylight") end
if arg[2] == "bodywork" then return require("tests.bodywork") end
if arg[2] == "snow" then return require("tests.snow") end
if arg[2] == "rainbow" then return require("tests.rainbow") end
if arg[2] == "night" then return require("tests.night_graphics") end
if arg[2] == "raindrops" then return require("tests.raindrops") end
if arg[2] == "wet_ground" then return require("tests.wet_ground") end
if arg[2] == "facade_wetness" then return require("tests.facade_wetness") end
if arg[2] == "runoff" then return require("tests.runoff_graphics") end
if arg[2] == "cloth" then return require(arg[3] and "tests.cloth_graphics" or "tests.cloth") end
if arg[2] == "drift" then return require("tests.drift_graphics") end
if arg[2] == "bokeh" then return require("tests.bokeh") end
if arg[2] == "shimmer" then return require("tests.shimmer") end
if arg[2] == "tracks" then return require("tests.tracks") end
if arg[2] == "puffs" then return require("tests.puffs") end
if arg[2] == "highlights" then return require("tests.highlights") end
if arg[2] == "fountain" then return require("tests.fountain") end
if arg[2] == "billows" then return require("tests.billows") end
if arg[2] == "folds" then return require("tests.folds") end
if arg[2] == "skin" then return require("tests.skin_light") end
if arg[2] == "bewegung" then return require("tests.world_motion") end
if arg[2] == "climbing" then return require("tests.climbing_graphics") end
if arg[2] == "stege" then return require("tests.stege_graphics") end
if arg[2] == "docks" then return require("tests.docks_graphics") end
if arg[2] == "lichtflut" then return require("tests.lichtflut_graphics") end
if arg[2] == "speicher" then return require("tests.speicher_graphics") end
if arg[2] == "waescherei" then return require("tests.waescherei_graphics") end
if arg[2] == "pizzeria" then return require("tests.pizzeria_graphics") end
if arg[2] == "zweitfaden" then return require("tests.zweitfaden_graphics") end
if arg[2] == "lindwurm" then return require("tests.lindwurm_graphics") end
if arg[2] == "reklame" then return require("tests.reklame_graphics") end
if arg[2] == "signs" then return require("tests.signs") end
if arg[2] == "lamps" then return require("tests.render_lamps") end
if arg[2] == "gait" then return require("tests.gait_graphics") end
if arg[2] == "idle" then return require("tests.idle_graphics") end
if arg[2] == "gestures" then return require("tests.gestures_graphics") end
if arg[2] == "dances" then return require("tests.dance_graphics") end
if arg[2] == "dancing" then return require("tests.dancing_graphics") end
if arg[2] == "sound" then return require("tests.sound_graphics") end
if arg[2] == "devices" then return require("tests.devices_graphics") end
if arg[2] == "apps" then return require("tests.apps_graphics") end
if arg[2] == "errands" then return require("tests.errands_graphics") end
if arg[2] == "telefonzellen" then return require("tests.payphone_graphics") end
if arg[2] == "mail" then return require("tests.mail_graphics") end
if arg[2] == "ownership" then return require("tests.ownership_graphics") end
if arg[2] == "tenancy" then return require("tests.tenancy_graphics") end
if arg[2] == "storage" then return require("tests.storage_graphics") end
if arg[2] == "berth" then return require("tests.berth_graphics") end
if arg[2] == "car_sale" then return require("tests.car_sale_graphics") end
if arg[2] == "impound" then return require("tests.impound_graphics") end
if arg[2] == "files" then return require("tests.files_graphics") end
if arg[2] == "tiefgang" then return require("tests.tiefgang_graphics") end
if arg[2] == "jobs" then return require("tests.jobs_graphics") end
if arg[2] == "business" then return require("tests.business_graphics") end
if arg[2] == "convertibles" then return require("tests.convertibles_graphics") end
if arg[2] == "cycles" then return require("tests.cycles_graphics") end
if arg[2] == "rider" then return require("tests.rider_graphics") end
if arg[2] == "custom_wheels" then return require("tests.custom_wheels_graphics") end
if arg[2] == "marken" then return require("tests.makers_graphics") end
if arg[2] == "fleet" then return require("tests.fleet_graphics") end
if arg[2] == "tuning" then return require("tests.tuning_graphics") end
if arg[2] == "garage" then return require("tests.garage_graphics") end
if arg[2] == "suspension" then return require("tests.suspension_graphics") end
if arg[2] == "damage" then return require("tests.vehicle_damage_graphics") end
if arg[2] == "instruments" then return require("tests.instruments_graphics") end
if arg[2] == "stations" then return require("tests.stations_graphics") end
if arg[2] == "roles" then return require("tests.roles_graphics") end
if arg[2] == "kaje" then return require("tests.kaje_graphics") end
if arg[2] == "revier_details" then return require("tests.revier_details_graphics") end
if arg[2] == "herrenkontor" then return require("tests.herrenkontor_graphics") end
if arg[2] == "sielkante" then return require("tests.sielkante_graphics") end
if arg[2] == "docklauf" then return require("tests.docklauf_graphics") end
if arg[2] == "backbord" then return require("tests.backbord_graphics") end
if arg[2] == "kaizeug" then return require("tests.kaizeug_graphics") end
if arg[2] == "labor" then return require("tests.labor_graphics") end
if arg[2] == "vehicles" then return require("tests.vehicle_graphics") end
if arg[2] == "rest" then return require("tests.rest_graphics") end
if arg[2] == "ragdoll" then return require("tests.ragdoll_graphics") end
if arg[2] == "kcpd_duty" then return require("tests.kcpd_duty_graphics") end
if arg[2] == "duty" then return require("tests.duty_graphics") end
if arg[2] == "lockers" then return require("tests.duty_room_graphics") end
if arg[2] == "tattoo_studios" then return require("tests.tattoo_studio_graphics") end
if arg[2] == "station" then return require("tests.polizei_pair") end
local Game = require("games.linden")
local Client = require("engine.client")
local Templates = require("games.linden.editor.templates")

local client = Client.new(Game, {name = "Frank", slot = 0, hidden = true})
if arg[2] == "photos" then return require("tests.photo_graphics")(client, Game) end
if arg[2] == "objektiv" then return require("tests.photo_lens_graphics")(client, Game) end
if arg[2] == "pause" then return require("tests.pause_graphics")(client, Game) end
if arg[2] == "photo_filters" then return require("tests.photo_filters_graphics")(client, Game) end
if arg[2] == "packages" then return require("tests.packages.graphics")(client, Game) end
if arg[2] == "admin" then return require("tests.admin.graphics")(client, Game) end
if arg[2] == "creations" then return require("tests.creations.graphics")(client, Game) end
if arg[2] == "wirtschaft" then return require("tests.treasury.graphics")(client, Game) end
if arg[2] == "klint_security" then return require("tests.klint_security_graphics")(client, Game) end
if arg[2] == "economy" then return require("tests.economy.graphics")(client, Game) end
if arg[2] == "counter" then return require("tests.counter_graphics")(client, Game) end
if arg[2] == "auftragsbrett" then return require("tests.errands_places")(client, Game) end
if arg[2] == "ground" then return require("tests.ground_graphics")(client, Game) end
if arg[2] == "tattoos" then return require("tests.tattoo_graphics")(client, Game) end
if arg[2] == "sleeves" then return require("tests.sleeves_graphics")(client.scene.renderer) end
if arg[2] == "hems" then return require("tests.hems_graphics")(client.scene.renderer) end
if arg[2] == "mascots" then return require("tests.mascots_graphics")(client.scene.renderer) end
if arg[2] == "bridal" then return require("tests.bridal_graphics")(client.scene.renderer) end
if arg[2] == "nightlife" then return require("tests.nightlife_graphics")(client.scene.renderer) end
if arg[2] == "eyewear" then return require("tests.eyewear_graphics")(client.scene.renderer) end
if arg[2] == "revier" then return require("tests.revier_graphics")(client.scene.renderer) end
if arg[2] == "nordsteg" then return require("tests.nordsteg_graphics")(client.scene.renderer) end
if arg[2] == "tops_night" then return require("tests.tops_night_graphics")(client.scene.renderer) end
if arg[2] == "tops_mode" then return require("tests.tops_mode_graphics")(client.scene.renderer) end
if arg[2] == "dresses" then return require("tests.dresses_graphics")(client.scene.renderer) end
if arg[2] == "drape" then return require("tests.drape_pixels")(client.scene.renderer) end
if arg[2] == "clothing" then return require("tests.layers")(client.scene.renderer) end
if arg[2] == "characters" then return require("tests.character_graphics")(client, Game) end
if arg[2] == "hair_picker" then return require("tests.hair_picker_graphics")(client, Game) end
if arg[2] == "styles" then return require("tests.hairstyles")(client.scene.renderer) end
if arg[2] == "weather" then return require("tests.weather_graphics")(client, Game) end
if arg[2] == "optics" then return require("tests.optics")(client, Game) end
if arg[2] == "sea" then return require("tests.sea_graphics")(client, Game) end
if arg[2] == "diving" then return require("tests.diving.graphics")(client, Game) end
if arg[2] == "tail_lights" then return require("tests.tail_lights_graphics")(client, Game) end
if arg[2] == "scenes" then return require("tests.render_scenes").capture(client, Game) end
if arg[2] == "flicker" then return require("tests.render_flicker").run(client, Game) end
if arg[2] == "materials" then return require("tests.render_materials")(client, Game) end
if arg[2] == "crowd" then return require("tests.crowd_drive")(client, Game) end
if arg[2] == "stream" then return require("tests.stream_drive")(client, Game) end
if arg[2] == "driving_cost" then return require("tests.driving_cost")(client, Game) end
if arg[2] == "chase" then return require("tests.chase_graphics")(client, Game) end
if arg[2] == "profiles" then return require("tests.graphics_profiles")(client, Game) end
if arg[2] == "panorama" then return require("tests.panorama")(client, Game) end
if arg[2] == "timing" then return require("tests.render_timing")(client, Game) end
if arg[2] == "switch" then return require("tests.render_switch")(client, Game) end
if arg[2] == "rausch" then return require("tests.influence_graphics")(client, Game) end
if arg[2] == "taschenorte" then return require("tests.gear_places")(client, Game) end
if arg[2] == "taschenwelt" then return require("tests.gear_world")(client, Game) end
if arg[2] == "waffen" then return require("tests.combat_graphics")(client, Game) end
if arg[2] == "konsum-welt" then return require("tests.consume_scene")(client, Game) end
if arg[2] == "konsum-kosten" then return require("tests.consume_cost")(client, Game) end
if arg[2] == "tanz-kosten" then return require("tests.dance_cost")(client, Game) end
if arg[2] == "erste-hilfe" then return require("tests.aid_graphics")(client, Game) end
if arg[2] == "polizeiarbeit" then return require("tests.police.graphics")(client, Game) end
if arg[2] == "effekte" then return require("tests.film_timing")(client, Game) end
if arg[2] == "meadows" then return require("tests.meadows_graphics")(client, Game) end
if arg[2] == "benchmark" then return require("tests.benchmark")(client, Game) end
if arg[2] == "portraits" then return require("tests.portraits")(client.scene.renderer) end
local me, other = Game.spawn(1, "Frank"), Game.spawn(2, "Mira")
me.state.look, other.state.look = Templates.codes[5], Templates.codes[2]
other.state.wave = 1.25
client.session = {players = {me, other}, id = 1, count = 2, inbox = Game.inbox.new(), action = function() end}
local function capture(name)
    local started = clock.now()
    client.actors:update(client.session.players, 1)
    client:render(1, "build/" .. name .. ".png")
    print(name, math.floor((clock.now() - started) * 1000) .. " ms")
end
capture("lindenkai")
client.session.players, client.session.count = {me}, Game.capacity
for id = 2, Game.capacity do
    local guest = Game.spawn(id, "Gast" .. id)
    guest.x = ((id - 2) % 5 - 2) * 1.2
    guest.z = 4 - math.floor((id - 2) / 5) * 1.33
    guest.yaw = math.pi + guest.x * 0.15
    client.session.players[id] = guest
end
capture("gruppe")
client.session.players, client.session.count = {me, other}, 2
client:action("editor")
client.editor:set("template", 5)
capture("charakter")
client.editor:select(2)
capture("koerper")
client.editor:set("template", 2)
client.editor:select(3)
local Catalog = require("games.linden.editor.catalog")
for section = 1, Catalog.sectionCount(3) do
    client.editor:focus(section)
    capture(("gesicht-%02d"):format(section))
end
client.editor.preview:angle(3)
capture("freie-sicht")
client.editor:select(4)
capture("haare")
client.editor:select(5)
capture("stil")
client.editor.name = other.name
client.editor:open(other)
client.editor:set("template", 8)
capture("portraet")
client.editor.preview.zoom = 0.76
capture("jacke")
client.editor.preview.zoom = 1
client.editor:set("template", 6)
capture("scheitel")
client.editor:cancel()
client.editor.name = me.name
me.x, me.z = 0, 2
capture("eingang")
me.x, me.z = 0, -2.25
other.x, other.z = 1.8, -5.3
capture("cafe")
me.x, me.z = -2.1, -2.6
other.x, other.z = -5.4, -2.6
assert(Game.action(client.world, me, client.session.players, "use"))
assert(Game.action(client.world, other, client.session.players, "use"))
capture("tisch")
client.camera.first = true
capture("gespraech")
client.session.id, client.camera.seated = other.id, nil
capture("gegenueber")
client.session.id = me.id
assert(Game.action(client.world, me, client.session.players, "use"))
assert(Game.action(client.world, other, client.session.players, "use"))
client.camera.first, client.camera.pitch = false, 0.115
me.x, me.z = 2, 10.6
client.camera.yaw = 2.26
capture("kanal")
me.x, me.z = 48, 3.7
other.x, other.z = 49.8, 1.4
client.camera.yaw = 0
capture("brunnen")
require("tests.wardrobe")(client.scene.renderer)
window.resize(640, 480)
client:action("help")
capture("hilfe")
client:action("editor")
capture("editor-klein")
client.editor:cancel()
local width, height = window.size()
assert(math.abs(width - 640) <= 1 and math.abs(height - 480) <= 1,
       ("Resizing changed the logical HUD size to %dx%d"):format(width, height))
window.resize(560, 420)
client:action("editor")
client.editor.name = string.rep("W", 16)
client.editor:select(3)
client.editor:focus(3)
capture("gesicht-klein")
client.editor:select(5)
capture("stil-klein")
client.editor:cancel()
require("tests.island_graphics")(client, Game, capture)
