"""English prints for the homes and hotels in Klint."""

from functools import partial

import guestbook
import porch
import surfaces

ENTRIES = ("Thanks for the coffee!", "June & Ida", "Back to the pier at dawn.", "Hello from Lindenholm",
           "Two seals by the quay!", "Mira", "See you next summer", "What a skyline!", "Ole + Pia")

RECIPES = {
    "motel_fussmatte_en": partial(porch.mat, artwork=partial(surfaces.welcome, "Hello!")),
    "motel_gaestebuch_en": partial(guestbook.book, spread=partial(guestbook.pages, "Guest book", ENTRIES)),
}
