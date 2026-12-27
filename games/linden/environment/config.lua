-- Server settings. "realtime" follows the server's local clock, "utc" a fixed UTC offset.
return {
    time = {mode = "cycle", startHour = 17, startMinute = 0, dayMinutes = 120, offsetMinutes = 0},
    weather = {
        fadeSeconds = 45,
        -- Each duration includes the transition to the next type.
        sequence = {{"sun", 210}, {"clouds", 120}, {"rain", 150}, {"fog", 120}, {"clouds", 90}},
    },
}
