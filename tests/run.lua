local found = false
local suites = {"world", "seating", "streaming", "island", "klint", "klint_beach", "klint_tides", "klint_saltlight", "klint_saltlight_rest", "klint_saltlight_login", "klint_ferry", "klint_airport", "streets", "vehicle_route", "districts", "plazas", "island_map", "objects", "cafe", "workshop", "packages", "photos", "photo_optics", "photo_controls", "photo_filters",
                "klint_apron", "klint_truss", "klint_detail_budget", "klint_cladding", "klint_skyline", "klint_eaves", "klint_roofs", "klint_downpipes", "klint_fire_escapes", "klint_loading", "klint_homes.fronts", "klint_homes.plates", "klint_homes.gutters", "klint_homes.corners", "klint_homes.frames", "klint_collision", "klint_homes.spacious", "klint_homes.skin", "klint_homes.yielding", "klint_homes.flanks", "klint_homes.landings", "glide", "camera_room", "climbing", "slopes", "street_lights", "klint_entrances", "klint_hospital_staff", "klint_townhall", "klint_gateway",
                "venues", "environment", "winter", "fronts", "moods", "night", "station", "autohaus", "kneipe", "kneipe_tresen", "kneipe_pils",
                "krankenhaus", "motel",
                "polizei", "restaurant", "shop",
                "protocol", "outgoing", "numbers", "rigid", "controls", "identity", "face", "editor", "motion", "stairs_walk", "steering", "animation_turns", "gait_shoes", "idle", "playback", "audio", "sound", "footsteps", "network", "link", "database", "contacts", "launch", "airshare", "messages", "mail", "boards", "records", "loudspeaker", "phone", "payphone", "capacity",
                "look", "lookout", "activation", "corners", "nature", "lawn", "forest_floor", "drift", "marks", "wake", "trample", "wading", "heat", "fountains", "runoff", "materials", "facades", "visibility", "glazing", "accessories", "jewellery",
                "cosmetics",
                "cape",
                "doors", "profiles", "faults", "fuzz_client", "fuzz_server", "fuzz_spots", "economy", "baudi_haus", "baudi_hof", "baudi_markt", "baudi_fracht", "baudi_loescher",
                "mode_haus", "mode_salon", "friseur",
                "characters", "settings", "crash_report", "hair", "hair_rest", "hair_picker", "beards", "body_hair",
                "hair_motion", "wetness", "prop_catalog", "gestures", "gesture_switches", "gesture_hitch", "dances", "dancing", "dancing_network", "pole_dance", "dance_weight",
                "utility", "transit", "transit_hull", "convertibles", "cycles", "rider", "rider_transition", "custom_wheels", "garage", "tuning_setting", "tuning_shop", "jobs", "memberships", "payroll", "business", "treasury.ledger", "treasury.rates", "treasury.sources", "treasury.ui",
                "vehicle_power", "suspension", "coachwork", "makers", "vehicle_damage", "instruments", "stations",
                "maintenance",
                "drivetrain",
                "grime", "brittle", "parked_cycles", "cycle_stands",
                "wipers",
                "blinkers", "car_keys", "errands", "creations", "ownership", "car_sale", "tenancy", "tenancy_flats", "storage", "berth", "transfer", "impound",
                "roles",
                "kaje",
                "revier_details",
                "reklame",
                "spatial", "muffling", "radio", "intercom",
                "herrenkontor", "nordsteg", "sielkante", "docklauf", "backbord", "kaizeug", "salzgold", "herren",
                "labor",
                "rest", "vehicles", "vehicle_dynamics", "vehicle_chase", "vehicle_rollover", "passengers", "car_doors", "gamepad", "pause", "tuning_parts", "forecast", "interactions", "occupants", "ragdoll", "dynamics", "replication",
                "movable", "duty_rooms", "duty_looks", "permissions",
                "duty",
                "tattoos",
                "tattoo_studios",
                "plant_cache", "planter", "flower_boxes", "rooted_beds", "window_boxes", "street_beds", "textile",
                "lichtflut", "speicher", "waescherei", "pizzeria", "zweitfaden", "lindwurm",
                "stories", "fishery", "marsh", "asphalt", "woodland", "docks",
                "windows", "blocks", "coastline", "traces", "vertex_paint", "inselgut", "moewenhof", "eigenheim", "lotsenreihe", "gaengeviertel",
                "mascots", "skirts", "crossing", "postures", "postures_motion", "postures_lying", "postures_dance", "belts", "harness", "gear", "gear_poses", "armwear", "headwear", "masks", "eyewear", "nightlife", "tops_night", "bottoms_night",
                "dresses", "stockings", "stockings_wardrobe", "fabrics", "underwear", "tops", "costumes", "bottoms", "coats",
                "coat_closure",
                "stege", "swimwear", "diving",
                "outfit_layers", "separates", "wardrobe_fit", "arrivals", "skin_photos", "workwear",
                "neighbours", "closet", "closet_shops", "zones", "collection", "footwear", "klint_outer", "klint_fashion", "cloth_choice",
                "avenue_crowns", "sea", "swell", "gardens", "alleys", "influence", "combat", "aid", "fate", "consume", "handover", "trade", "slip", "robbery", "litter", "night_hatch", "police", "summer",
                "klint_homes.stock", "klint_homes.living", "klint_homes.together", "klint_homes.fitted", "klint_homes.walk_slate", "klint_homes.walk_ashbank",
                "klint_homes.walk_mills", "klint_homes.walk_uptown", "klint_homes.estate", "klint_homes.pictures", "klint_homes.hangings",
                "klint_homes.understair", "klint_homes.dressing", "klint_homes.studios"}
if dedicated then suites = {"protocol", "outgoing", "links", "database", "network", "capacity", "profiles", "faults", "fuzz_server", "fuzz_spots", "economy", "records", "rigid", "tattoos", "influence", "combat", "aid", "fate", "consume", "handover", "trade", "slip", "robbery", "litter", "night_hatch", "police", "tenancy", "errands", "payphone", "creations", "diving", "packages", "photos", "closet", "closet_shops"} end
local screens = {["economy.ui"] = true, ["admin.ui"] = true, ["trade.client"] = true, ["slip.client"] = true, ["robbery.client"] = true}
if not dedicated and screens[arg[2]] then suites = {arg[2]} end
if arg[2] == "admin" or arg[2] == "admissions" or arg[2] == "synchrony"
    or arg[2] == "sync.fanout" or arg[2] == "sync.resume" then
    suites = {arg[2]}
end
for _, suite in ipairs(suites) do
    if not arg[2] or arg[2] == suite then
        found = true
        require("tests." .. suite)
        print("PASS " .. suite)
    end
end
assert(found, "Unknown test suite")
