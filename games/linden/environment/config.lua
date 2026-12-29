-- Server settings. "realtime" follows the server's local clock, "utc" a fixed UTC offset.
return {
    time = {mode = "cycle", startHour = 17, startMinute = 0, dayMinutes = 120, offsetMinutes = 0},
    weather = {
        fadeSeconds = 45,
        -- Each duration includes the transition to the next type.
        -- The third number of rain is the share of times that the server lets it grow into a thunderstorm.
        sequence = {{"sun", 210}, {"clouds", 120}, {"rain", 150, 0.3}, {"fog", 120}, {"clouds", 90}},
    },
}
