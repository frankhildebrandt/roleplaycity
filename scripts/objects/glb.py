"""Strict reader for static Blender GLBs with one embedded binary buffer."""

import json
import math
import struct

GLOW = "KHR_materials_emissive_strength"


def require(condition, message):
    if not condition:
        raise ValueError(message)


def natural(value, name):
    require(type(value) is int and value >= 0, f"{name} must be a non-negative integer")
    return value


def number(value, name):
    require(type(value) in (float, int) and math.isfinite(value), f"{name} must be finite")
    return value


def vector(value, length, name):
    require(isinstance(value, list) and len(value) == length, f"{name} needs {length} numbers")
    return tuple(number(v, name) for v in value)


def _chunk(data, start, kind):
    require(start + 8 <= len(data), f"Missing GLB {kind!r} chunk")
    length, name = struct.unpack_from("<I4s", data, start)
    end = start + 8 + length
    require(kind == name and length % 4 == 0 and end <= len(data), f"Invalid GLB {kind!r} chunk")
    return data[start + 8:end], end


class Source:
    def __init__(self, data):
        require(len(data) >= 12, "Truncated GLB header")
        magic, version, size = struct.unpack_from("<4sII", data)
        require((magic, version, size) == (b"glTF", 2, len(data)), "Expected a complete GLB 2.0 file")
        data = memoryview(data)
        payload, start = _chunk(data, 12, b"JSON")
        binary, end = _chunk(data, start, b"BIN\0")
        require(end == len(data), "Unexpected GLB chunks")
        doc = self.doc = json.loads(payload.tobytes().decode("utf-8"))
        require(isinstance(doc, dict) and isinstance(doc.get("asset"), dict)
                and doc["asset"].get("version") == "2.0", "Expected a glTF 2.0 document")
        extensions = set(doc.get("extensionsRequired") or []) | set(doc.get("extensionsUsed") or [])
        extensions = sorted(extensions - {GLOW})
        require(not extensions, f"Unsupported glTF extensions {extensions}. Export without compression or add-ons")
        require(not doc.get("animations") and not doc.get("skins"), "Only static models are supported")
        buffer = self.element("buffers", 0)
        require(len(doc["buffers"]) == 1 and "uri" not in buffer, "Expected one embedded GLB buffer")
        length = natural(buffer.get("byteLength"), "buffer length")
        require(0 <= len(binary) - length <= 3, "Incorrect GLB buffer length")
        self.binary = binary[:length]

    def element(self, group, index):
        items = self.doc.get(group)
        index = natural(index, group + " index")
        require(isinstance(items, list) and index < len(items) and isinstance(items[index], dict),
                f"Missing or invalid {group}[{index}]")
        item = items[index]
        extensions = set(item.get("extensions") or {})
        require(extensions <= ({GLOW} if group == "materials" else set()), f"Unsupported extension on {group}[{index}]")
        return item

    def view(self, index):
        item = self.element("bufferViews", index)
        require(natural(item.get("buffer"), "buffer index") == 0, "External buffers are not supported")
        start = natural(item.get("byteOffset", 0), "bufferView offset")
        length = natural(item.get("byteLength"), "bufferView length")
        require(length and start + length <= len(self.binary), f"bufferViews[{index}] exceeds the GLB buffer")
        return self.binary[start:start + length]

    def read(self, index, semantic):
        """Read packed or interleaved attributes without trusting exporter-supplied bounds."""
        accessor = self.element("accessors", index)
        require("sparse" not in accessor, f"Sparse {semantic} accessors are not supported")
        component = natural(accessor.get("componentType"), "componentType")
        normalized = accessor.get("normalized", False)
        if semantic == "indices":
            shape, dims, types = "SCALAR", 1, (5121, 5123, 5125)
        elif semantic == "TEXCOORD_0":
            shape, dims, types = "VEC2", 2, (5126, 5121, 5123)
        else:
            shape, dims, types = "VEC3", 3, (5126,)
        require(accessor.get("type") == shape and component in types
                and normalized is (semantic == "TEXCOORD_0" and component != 5126),
                f"Unsupported {semantic} accessor format")
        code = {5121: "B", 5123: "H", 5125: "I", 5126: "f"}[component]
        layout = struct.Struct(f"<{dims}{code}")
        source = accessor.get("bufferView")
        raw = self.view(source)
        view = self.element("bufferViews", source)
        start = natural(accessor.get("byteOffset", 0), "accessor offset")
        count = natural(accessor.get("count"), "accessor count")
        stride = natural(view.get("byteStride", layout.size), "accessor stride")
        unit = layout.size // dims
        if "byteStride" in view:
            require(semantic != "indices" and layout.size <= stride <= 252 and stride % 4 == 0,
                    f"Invalid {semantic} byteStride")
        require(start % unit == 0 and view.get("byteOffset", 0) % unit == 0, f"Unaligned {semantic}")
        require(count and start + (count - 1) * stride + layout.size <= len(raw),
                f"{semantic} exceeds its bufferView")
        values = [layout.unpack_from(raw, start + i * stride) for i in range(count)]
        if semantic == "indices":
            return [value[0] for value in values]
        if normalized:
            limit = (1 << (unit * 8)) - 1
            return [(u / limit, v / limit) for u, v in values]
        require(all(math.isfinite(v) for row in values for v in row), f"Non-finite {semantic}")
        return values
