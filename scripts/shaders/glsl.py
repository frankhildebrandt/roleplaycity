"""Assign SDL bindings to the preprocessed declarations shared with OpenGL."""

import itertools
import re


ATTRIBUTES = {
    "vertexPosition": 0, "vertexTexCoord": 1, "vertexNormal": 2, "vertexColor": 3,
    "vertexTangent": 4, "vertexTexCoord2": 5, "vertexBoneIndices": 7, "vertexBoneWeights": 8,
}
INTERFACE = re.compile(
    r"\b(?:layout\s*\(\s*location\s*=\s*(\d+)\s*\)\s*)?"
    r"((?:(?:flat|smooth|noperspective|centroid|sample)\s+)*(in|out)\s+\w+\s+(\w+)\s*;)"
)
SAMPLER = re.compile(r"\buniform\s+([iu]?sampler\w+)\s+[^;{}]+;")
LOOSE = re.compile(r"\buniform\s+(?![iu]?sampler)(\w+\s+[^;{}]+);")
UNIFORM_BLOCK = re.compile(r"\blayout\s*\(\s*std140\s*\)\s*uniform\b")
STORAGE_BLOCK = re.compile(r"\blayout\s*\(\s*std(?:140|430)\s*\)\s*readonly\s+buffer\b")


def varying_locations(sources):
    """Keep shared names at the same location. Unrelated passes can reuse slots."""
    groups = []
    locations = {}
    for name, source in sources.items():
        direction = "out" if name.endswith(".vs") else "in"
        group = []
        for explicit, _, kind, variable in INTERFACE.findall(source):
            if kind != direction:
                continue
            group.append(variable)
            if explicit and locations.setdefault(variable, int(explicit)) != int(explicit):
                raise ValueError(f"{name}: conflicting varying locations for {variable}")
        groups.append(group)

    for group in sorted(groups, key=len, reverse=True):
        for variable in group:
            if variable in locations:
                continue
            taken = {locations.get(other) for peers in groups if variable in peers for other in peers}
            locations[variable] = next(i for i in itertools.count() if i not in taken)
    return locations


def interfaces(source, vertex, varyings):
    occupied = {int(slot) for slot, _, kind, _ in INTERFACE.findall(source) if slot and kind == "out"}
    colors = (i for i in itertools.count() if i not in occupied)

    def assign(match):
        explicit, declaration, kind, name = match.groups()
        if explicit:
            return match[0]
        if vertex and kind == "in":
            if name not in ATTRIBUTES:
                raise ValueError(f"specify layout(location = N) for vertex attribute {name}")
            slot = ATTRIBUTES[name]
        elif not vertex and kind == "out":
            slot = next(colors)
        else:
            slot = varyings[name]
        return f"layout(location = {slot}) {declaration}"

    return INTERFACE.sub(assign, source)


def resources(source, texture_set):
    """Pack loose uniforms after the existing std140 blocks, in declaration order."""
    uniforms = itertools.count()
    textures = itertools.count()
    blocks = texture_set + 1

    def uniform():
        return f"layout(std140, set = {blocks}, binding = {next(uniforms)}) uniform"

    def sampler(match):
        if "2DMS" in match[1]:
            raise ValueError(f"SDL GPU cannot bind multisample textures as samplers ({match[1]})")
        return f"layout(set = {texture_set}, binding = {next(textures)}) {match[0]}"

    def storage(_):
        return f"layout(std140, set = {texture_set}, binding = {next(textures)}) readonly buffer"

    source = UNIFORM_BLOCK.sub(lambda _: uniform(), source)
    source = SAMPLER.sub(sampler, source)
    source = STORAGE_BLOCK.sub(storage, source)
    first = LOOSE.search(source)
    if first:
        fields = "; ".join(LOOSE.findall(source))
        draw = f"{uniform()} Draw {{ {fields}; }};"
        source = source[:first.start()] + draw + LOOSE.sub("", source[first.end():])
    return source


def translate(name, source, varyings):
    vertex = name.endswith(".vs")
    source = "#version 450\n" + re.sub(r"(?m)^#version .*\n", "", source, count=1)
    source = re.sub(r"\bgl_(Vertex|Instance)ID\b", r"gl_\1Index", source)
    source = interfaces(source, vertex, varyings)
    return resources(source, 0 if vertex else 2)
