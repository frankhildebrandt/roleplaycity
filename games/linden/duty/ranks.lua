-- The ranks a new server starts with, five for each station. The first ten are also the numbers of the uniforms.
local Ranks = {
    "Anwärter", "Polizeimeister", "Kommissar", "Hauptkommissar", "Wachleitung",
    "Pflegeausbildung", "Pflegefachkraft", "Stationsleitung", "Ärztlicher Dienst", "Klinikleitung",
    "Aushilfe", "Schrauber", "Mechaniker", "Meister", "Werkstattleitung",
    plain = 11,
}

-- Police and clinic put on a uniform. Everybody else works in the own clothes.
function Ranks.dress(base, grade)
    return base > 0 and base < 3 and 5 * (base - 1) + grade or Ranks.plain
end

-- The station that the duty on the wire belongs to, 3 for everybody in own clothes.
function Ranks.department(id)
    return Ranks[id] and math.ceil(id / 5) or nil
end

function Ranks.uniform(id)
    return id and id <= 10 and id or nil
end

return Ranks
