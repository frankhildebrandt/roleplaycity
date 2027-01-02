-- Everything the screen says about a robbery: why a step is refused, what somebody else does, and the steps that take time.
local Words = {}

-- Reasons without a line of their own read the same as in the work of the police, see police/inbox.lua.
Words.reasons = {
    yield = "Die Person hat sich nicht ergeben.", protected = "Die Person ist neu auf Lindenholm und noch geschützt.",
    green = "Du bist noch neu hier. Überfälle gehen erst nach fünf Stunden Spielzeit.",
    duty = "Im Dienst gehen keine Überfälle.", calm = "Hier wurde Stopp gesagt. Lass die Person in Ruhe.",
    goods = "Du hast nichts zum Fesseln dabei.", bound = "Die Person trägt Handschellen.",
    free = "Die Fesseln sind schon ab.", search = "Durchsuche die Person zuerst.",
    cap = "Mehr als 500 EUR Bargeld gehen bei einem Überfall nicht.", dead = "Die Person ist tot. Ihre Sachen bleiben bei ihr.",
    full = "Das passt nicht mehr in deine Taschen.",
}

-- All of them go to the person it happens to, except for "stopped".
Words.told = {
    tie = "Jemand fesselt dich.", tied = "Du bist gefesselt.", cut = "Jemand löst deine Fesseln.",
    free = "Deine Hände sind wieder frei.", slipped = "Deine Fesseln haben sich gelöst.",
    search = "Du wirst durchsucht.", take = "Jemand nimmt dir etwas weg.",
    stop = "Szene beendet. Für 30 Minuten überfällt dich niemand.",
    stopped = "Die Person hat Stopp gesagt. Die Szene ist beendet.",
}

-- After a lost connection.
Words.scene = "Der Überfall läuft noch."

Words.titles = {tie = "Person fesseln", cut = "Fesseln lösen", frisk = "Person durchsuchen", rob = "Sachen nehmen",
                loose = "Fesseln lösen"}

return Words
