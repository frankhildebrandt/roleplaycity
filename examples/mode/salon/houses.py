"""Display finishes, capsule collections and starting prices in euros."""

from dataclasses import dataclass

CREAM, PORCELAIN, COAL = "#fff4db", "#f0e2c9", "#222834"
LEATHER, RUBBER, GOLD = "#753e2e", "#292932", "#e7b666"


@dataclass(frozen=True)
class House:
    key: str
    name: str
    ink: str
    accent: str
    metal: str
    counter: str
    panel: str
    cloth: tuple[str, ...]
    rails: tuple[tuple[str, str, int], ...]
    shelves: tuple[str, int]
    table: tuple[str, int]
    window: tuple[str, int]


VINTAGE = House(
    "fundstueck", "Fundstück", "#263751", "#e54c48", "#659391", "#f6bb98", "#92d4c6",
    ("#e45c56", "#eca842", "#f5ccc6", "#50789d", "#367e79", "#bf6478", "#8d7daf"),
    (("shirts", "Vintage-Shirts", 4), ("denim", "Jeansjacken", 12)),
    ("Sneaker", 9), ("Sweatshirts", 6), ("Secondhand", 4),
)
COAST = House(
    "wind", "Wind und Wetter", "#114b50", "#f5ad2c", "#274149", "#d79959", "#167077",
    ("#ed9e25", "#164858", "#dd6440", "#238384", "#e6ce9d", "#41645a", "#368297"),
    (("parka", "Regenparkas", 89), ("fleece", "Fleecejacken", 49)),
    ("Rucksäcke", 59), ("Wanderschuhe", 99), ("Outdoor", 49),
)
SILK = House(
    "seide", "Saum & Seide", "#364f43", "#925766", "#c89b56", "#f5e6d5", "#9eb49c",
    ("#c16f79", "#698f80", "#ebba9e", "#693f5f", "#dba453", "#b3c2a3", "#f1d7ce"),
    (("kleider", "Seidenkleider", 269), ("blazer", "Blazer", 229)),
    ("Ledertaschen", 198), ("Seidentücher", 119), ("Seidenmode", 119),
)
ATELIER = House(
    "havn", "Atelier Havn", "#25232c", "#dbbb84", "#d2ae76", "#6a4132", "#402a29",
    ("#29314a", "#875042", "#b78b63", "#44374d", "#474f48", "#695963", "#393036"),
    (("anzug", "Maßanzüge", 1490), ("mantel", "Wollmäntel", 1190)),
    ("Maßhemden", 320), ("Maßwesten", 490), ("Maßarbeit", 320),
)
HOUSES = (VINTAGE, COAST, SILK, ATELIER)
