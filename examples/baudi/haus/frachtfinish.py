"""Export of the Baudi recipes. Cargo with its own atlas also answers light by its surface."""

from examples.finish import dress
from export import assemble as plain
from frachtholz import timber
from frachtpapier import paper
from objects.glb import Source
from objects.output import Output

ATLASES = {"holzpaket": timber, "saecke": paper}
PRINT = 1


def assemble(recipe):
    """Leave every other recipe byte for byte as the shared exporter writes it."""
    data = plain(recipe)
    atlas = ATLASES.get(recipe.__name__)
    if atlas is None:
        return data
    source, out = Source(data), Output()
    out.doc, out.data = source.doc, bytearray(source.binary)
    dress(out, out.doc["materials"][PRINT], *atlas().maps())
    return out.encode()
