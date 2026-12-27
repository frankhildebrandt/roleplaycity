local Ranks = {
    "Anwärter", "Polizeimeister", "Kommissar", "Hauptkommissar", "Wachleitung",
    "Pflegeausbildung", "Pflegefachkraft", "Stationsleitung", "Ärztlicher Dienst", "Klinikleitung",
}

function Ranks.department(id)
    if Ranks[id] then return id <= 5 and 1 or 2 end
end

return Ranks
