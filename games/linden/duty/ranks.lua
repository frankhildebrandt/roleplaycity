local Ranks = {
    "Anwärter", "Polizeimeister", "Kommissar", "Hauptkommissar", "Wachleitung",
    "Pflegeausbildung", "Pflegefachkraft", "Stationsleitung", "Ärztlicher Dienst", "Klinikleitung",
    "Aushilfe", "Schrauber", "Mechaniker", "Meister", "Werkstattleitung",
}

-- Police, clinic and workshop have five grades each.
function Ranks.department(id)
    return Ranks[id] and math.ceil(id / 5) or nil
end

function Ranks.grade(id)
    return id and (id - 1) % 5 + 1 or 0
end

-- The workshop works in its own clothes. Only the other two departments put on a uniform.
function Ranks.uniform(id)
    return id and id <= 10 and id or nil
end

return Ranks
