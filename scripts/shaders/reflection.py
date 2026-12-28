"""Verify the compiled SDL GPU interface and describe its host-side layout."""

import re


def align16(size):
    return (size + 15) & ~15


def members(types, key, indent="    "):
    for member in types[key]["members"]:
        kind = member["type"]
        label = types[kind]["name"] if kind in types else kind
        array = "".join(f"[{n or ''}]" for n in member.get("array", []))
        line = f"{indent}+{member['offset']:4}  {label} {member['name']}{array}"
        for field in ("array_stride", "matrix_stride"):
            if field in member:
                line += f"  {field}={member[field]}"
        yield line
        if kind in types:
            yield from members(types, kind, indent + "    ")


class Layout:
    """Validate SDL 3.4's limits, including Vulkan's 4 KiB descriptor range per uniform slot."""

    def __init__(self, stage, data):
        if data.get("entryPoints") != [{"name": "main", "mode": stage}]:
            raise ValueError(f"expected a single {stage} entry point named main")
        for kind in ("push_constants", "separate_images", "separate_samplers", "images", "subpass_inputs"):
            if data.get(kind):
                raise ValueError(f"unsupported shader resource: {kind}")
        self.data = data
        self.stage = stage
        direction, limit = ("inputs", 16) if stage == "vert" else ("outputs", 8)
        for item in data.get(direction, []):
            if item["location"] >= limit:
                label = "vertex inputs" if stage == "vert" else "fragment outputs"
                raise ValueError(f"{item['name']} exceeds SDL's {limit} {label}")
        base = 0 if stage == "vert" else 2
        self.textures = self.bindings("textures", base, 0, 16)
        self.storage = self.bindings("ssbos", base, len(self.textures), 8)
        self.uniforms = self.bindings("ubos", base + 1, 0, 4)
        for block in self.storage:
            if not block.get("readonly"):
                raise ValueError(f"{block['name']} must be a readonly storage buffer")
        for block in self.uniforms:
            size = align16(block["block_size"])
            if not 0 < size <= 4096:
                raise ValueError(f"{block['name']} needs {size} bytes, SDL 3.4 Vulkan exposes 4096 per "
                                 "uniform slot. Use a layout(std140) readonly buffer instead")

    def bindings(self, kind, descriptor_set, start, limit):
        items = sorted(self.data.get(kind, []), key=lambda item: item["binding"])
        if len(items) > limit:
            raise ValueError(f"SDL allows at most {limit} {kind} per stage, got {len(items)}")
        for binding, item in enumerate(items, start):
            if item.get("array") or (item["set"], item["binding"]) != (descriptor_set, binding):
                raise ValueError(f"expected a single {kind} resource at set {descriptor_set}, "
                                 f"binding {binding}, got {item}")
        return items

    def metal_options(self):
        """Combined samplers and UBOs keep their slots. Metal appends SSBOs to the UBOs."""
        options = ["--msl", "--msl-version", "20100", "--msl-decoration-binding",
                   "--rename-entry-point", "main", "rpc_main", self.stage]
        if self.stage == "frag":
            options.append("--msl-pad-fragment-output")
        for index, item in enumerate(self.storage, len(self.uniforms)):
            options += ["--msl-resource-binding", str(item["set"]), str(item["binding"]),
                        str(index), "0", "0"]
        return options

    def check_metal(self, source):
        """SPIRV-Cross omits unused declarations. Never compact the remaining slots."""
        stage = "vertex" if self.stage == "vert" else "fragment"
        if not re.search(rf"(?m)^{stage}\s+\w+\s+rpc_main\(", source):
            raise ValueError(f"missing Metal {stage} entry point rpc_main")
        self.active = set()
        for kind, number in re.findall(r"\[\[(texture|sampler|buffer)\((\d+)\)\]\]", source):
            slot = int(number)
            count = len(self.uniforms) + len(self.storage) if kind == "buffer" else len(self.textures)
            if slot >= count or (kind, slot) in self.active:
                raise ValueError(f"unexpected Metal resource {kind}({slot})")
            self.active.add((kind, slot))

    def report(self, name, sampler_types):
        """SPIRV-Cross drops the Shadow suffix. Report the declared type in SDL slot order."""
        if len(sampler_types) != len(self.textures):
            raise ValueError("declare each sampler separately")
        yield f"{name}  ({self.stage})"
        for direction in ("inputs", "outputs"):
            for item in sorted(self.data.get(direction, []), key=lambda item: item["location"]):
                yield f"  {direction[:-1]} {item['location']:2}  {item['type']} {item['name']}"
        groups = ("sampler", self.textures), ("uniform", self.uniforms), ("storage", self.storage)
        for kind, resources in groups:
            for slot, item in enumerate(resources):
                metal = "texture" if kind == "sampler" else "buffer"
                index = slot + len(self.uniforms) if kind == "storage" else slot
                label = f"{metal}({index})" if (metal, index) in self.active else "unused"
                line = (f"  {kind} {slot}  {item['name']}  set={item['set']} binding={item['binding']} "
                        f" metal={label}")
                if kind == "sampler":
                    yield f"{line}  type={sampler_types[slot]}"
                    continue
                size = item["block_size"]
                push = f"  push={align16(size)}" if kind == "uniform" else ""
                tail = self.data["types"][item["type"]]["members"][-1]
                if tail.get("array") == [0]:
                    size = f"{size}+{tail['array_stride']}*N"
                yield f"{line}  bytes={size}{push}"
                yield from members(self.data["types"], item["type"])
