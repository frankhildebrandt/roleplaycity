-- Server settings. "realtime" follows the server's local clock, "utc" a fixed UTC offset.
return {
    time = {mode = "cycle", startHour = 17, startMinute = 0, dayMinutes = 120, offsetMinutes = 0},
    weather = {
        fadeSeconds = 45,
        -- The sky above all islands. Each duration includes the transition to the next type.
        sequence = {{"sun", 420}, {"clouds", 180}},
    },
    -- Snow: "never", "always" or "season", which is from December to February of the calendar in the game.
    winter = "never",
    -- Showers, thunderstorms and fog banks that cross the islands, in seconds, metres and metres per second.
    -- A cell turns away from the wind by up to "turn" radians and passes its region at up to "stray" metres.
    fronts = {
        every = 90, life = {420, 720}, speed = {5, 10}, radius = {600, 1200}, power = {0.65, 1},
        turn = 0.35, stray = 500, regions = require("games.linden.environment.regions"),
    },
}
