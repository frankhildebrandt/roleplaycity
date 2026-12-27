"""Reduce opaque materials to the inputs used by the game shader."""

import struct
import zlib

from .glb import number, require, vector


def _validate_image(mime, data):
    if mime == "image/jpeg":
        require(len(data) > 24 and data.startswith(b"\xff\xd8\xff") and data.endswith(b"\xff\xd9")
                and b"\xff\xda" in data, "Invalid or incomplete JPEG")
        return
    require(mime == "image/png", "Use an embedded PNG or JPEG base colour image")
    require(data.startswith(b"\x89PNG\r\n\x1a\n") and data[8:16] == b"\0\0\0\rIHDR", "Invalid PNG header")
    i, pixels = 8, False
    while i + 12 <= len(data):
        length, kind = struct.unpack_from(">I4s", data, i)
        end = i + 8 + length
        require(end + 4 <= len(data), "Truncated PNG chunk")
        checksum, = struct.unpack_from(">I", data, end)
        require(zlib.crc32(data[i + 4:end]) == checksum, "Corrupt PNG chunk")
        pixels |= kind == b"IDAT" and length > 0
        i = end + 4
        if kind == b"IEND":
            require(pixels and i == len(data), "Invalid PNG payload")
            return
    raise ValueError("Incomplete PNG")


class Materials:
    def __init__(self, source, output):
        self.source = source
        self.output = output
        self.by_source = {}
        self.materials = {}
        self.textures = {}
        self.approximated = 0

    def texture(self, info):
        require(isinstance(info, dict) and info.get("texCoord", 0) == 0 and not info.get("extensions"),
                "Only untransformed UV0 base colour textures are supported")
        texture = self.source.element("textures", info.get("index"))
        if "sampler" in texture:
            sampler = self.source.element("samplers", texture["sampler"])
            require(sampler.get("wrapS", 10497) == sampler.get("wrapT", 10497) == 10497,
                    "Set texture extension to Repeat in Blender")
            require(sampler.get("magFilter", 9729) == 9729 and sampler.get("minFilter", 9987) in (9729, 9987),
                    "Use linear texture filtering")
        image = self.source.element("images", texture.get("source"))
        require("uri" not in image and "bufferView" in image, "Embed the base colour image in the GLB")
        data = bytes(self.source.view(image["bufferView"]))
        mime = image.get("mimeType")
        _validate_image(mime, data)
        if data not in self.textures:
            view = self.output.view(data)
            index = self.output.add("images", {"bufferView": view, "mimeType": mime})
            self.textures[data] = self.output.add("textures", {"source": index})
        return self.textures[data]

    def resolve(self, primitive):
        key = primitive.get("material")
        if "material" in primitive:
            material = self.source.element("materials", key)
        else:
            material = {"pbrMetallicRoughness": {"metallicFactor": 0}}
        if key not in self.by_source:
            self.by_source[key] = self._convert(material)
        return self.by_source[key]

    def _convert(self, material):
        pbr = material.get("pbrMetallicRoughness", {})
        require(isinstance(pbr, dict), "Invalid PBR material")
        require(material.get("alphaMode", "OPAQUE") == "OPAQUE", "Use opaque materials, no alpha mask or blend")
        require(not {"normalTexture", "emissiveTexture", "occlusionTexture"}.intersection(material)
                and "metallicRoughnessTexture" not in pbr and not pbr.get("extensions"),
                "Only a base colour texture is supported. Remove normal, emission, AO and metallic maps")
        emissive = vector(material.get("emissiveFactor", [0, 0, 0]), 3, "emissiveFactor")
        require(not any(emissive), "Emissive materials are not supported")
        metallic = number(pbr.get("metallicFactor", 1), "metallicFactor")
        roughness = number(pbr.get("roughnessFactor", 1), "roughnessFactor")
        require(0 <= metallic <= 1 and 0 <= roughness <= 1, "Metallic and roughness must be in [0, 1]")
        if metallic != 0 or roughness != 1:
            self.approximated += 1
        colour = vector(pbr.get("baseColorFactor", [1, 1, 1, 1]), 4, "baseColorFactor")
        require(all(0 <= c <= 1 for c in colour) and colour[3] == 1, "Expected opaque RGBA values in [0, 1]")
        both = material.get("doubleSided", False)
        require(type(both) is bool, "Invalid doubleSided setting")
        image = self.texture(pbr["baseColorTexture"]) if "baseColorTexture" in pbr else None
        key = colour, image, both
        if key not in self.materials:
            result = {"baseColorFactor": colour, "metallicFactor": 0}
            if image is not None:
                result["baseColorTexture"] = {"index": image}
            self.materials[key] = self.output.add("materials", {"pbrMetallicRoughness": result, "doubleSided": both})
        return self.materials[key], image is not None
