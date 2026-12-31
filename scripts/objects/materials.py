"""Reduce static materials to the inputs used by the game shader."""

import struct
import zlib

from .glb import GLOW, number, require, vector

BRIGHTEST = 16
DEEPEST = 4
THIN_GLASS = "RPC_thin_glass"


def _thin_glass(material, alpha, metallic, both, glow, textured):
    """Reserve partial coverage for one-sided glass with a constant opacity per surface."""
    mode = material.get("alphaMode", "OPAQUE")
    if material.get("name") != THIN_GLASS:
        require(mode == "OPAQUE" and alpha == 1, f"Use opaque materials or explicitly mark {THIN_GLASS}")
        return False
    require(mode == "BLEND" and 0 < alpha < 1 and "alphaCutoff" not in material,
            f"{THIN_GLASS} requires BLEND and a base colour alpha strictly between 0 and 1")
    require(not both and not textured and not any(glow) and metallic == 0,
            f"{THIN_GLASS} must be single-sided, untextured, non-emissive and non-metallic")
    return True


def _validate_image(mime, data):
    if mime == "image/jpeg":
        require(len(data) > 24 and data.startswith(b"\xff\xd8\xff") and data.endswith(b"\xff\xd9")
                and b"\xff\xda" in data, "Invalid or incomplete JPEG")
        return
    require(mime == "image/png", "Use embedded PNG or JPEG images")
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

    def texture(self, info):
        require(isinstance(info, dict) and info.get("texCoord", 0) == 0 and not info.get("extensions"),
                "Only untransformed UV0 textures are supported")
        texture = self.source.element("textures", info.get("index"))
        if "sampler" in texture:
            sampler = self.source.element("samplers", texture["sampler"])
            require(sampler.get("wrapS", 10497) == sampler.get("wrapT", 10497) == 10497,
                    "Set texture extension to Repeat in Blender")
            require(sampler.get("magFilter", 9729) == 9729 and sampler.get("minFilter", 9987) in (9729, 9987),
                    "Use linear texture filtering")
        image = self.source.element("images", texture.get("source"))
        require("uri" not in image and "bufferView" in image, "Embed all images in the GLB")
        data = bytes(self.source.view(image["bufferView"]))
        mime = image.get("mimeType")
        _validate_image(mime, data)
        if data not in self.textures:
            view = self.output.view(data)
            index = self.output.add("images", {"bufferView": view, "mimeType": mime})
            self.textures[data] = self.output.add("textures", {"source": index})
        return self.textures[data]

    def _glow(self, material, image):
        """Return the emitted light. It shines through the base colour image, never through a second one."""
        factor = vector(material.get("emissiveFactor", [0, 0, 0]), 3, "emissiveFactor")
        strength = number(material.get("extensions", {}).get(GLOW, {}).get("emissiveStrength", 1), "emissiveStrength")
        require(all(0 <= c <= 1 for c in factor) and 0 <= strength <= BRIGHTEST,
                f"Emission needs a colour in [0, 1] and a strength up to {BRIGHTEST}")
        glow = tuple(c * strength for c in factor)
        if any(glow):
            info = material.get("emissiveTexture")
            require((self.texture(info) if info else None) == image, "Use the base colour image for the emission too")
        return glow

    def _emit(self, material, glow, image):
        strength = max(1, *glow)
        material["emissiveFactor"] = [c / strength for c in glow]
        if image is not None:
            material["emissiveTexture"] = {"index": image}
        if strength > 1:
            material["extensions"] = {GLOW: {"emissiveStrength": strength}}
            self.output.doc["extensionsUsed"] = [GLOW]

    def _relief(self, material):
        """Return the normal map and its depth."""
        if "normalTexture" not in material:
            return None, 0
        info = material["normalTexture"]
        image = self.texture(info)
        depth = number(info.get("scale", 1), "normal scale")
        require(0 < depth <= DEEPEST, f"Normal scale must be above 0 and up to {DEEPEST}")
        return image, depth

    def _packed(self, material, pbr):
        """Return the image with occlusion, roughness and metal and the strength of its occlusion."""
        info, shade = pbr.get("metallicRoughnessTexture"), material.get("occlusionTexture")
        image = None if info is None else self.texture(info)
        if shade is None:
            return image, 0
        require(self.texture(shade) == image, "Pack occlusion, roughness and metal into the same image")
        strength = number(shade.get("strength", 1), "occlusion strength")
        require(0 <= strength <= 1, "Occlusion strength must be in [0, 1]")
        return image, strength

    def _dress(self, material, relief, packed):
        """Add the optional maps. Without them a material stays as short as before."""
        image, depth = relief
        if image is not None:
            material["normalTexture"] = {"index": image, "scale": depth}
        image, shade = packed
        if image is not None:
            material["pbrMetallicRoughness"]["metallicRoughnessTexture"] = {"index": image}
        if shade:
            material["occlusionTexture"] = {"index": image, "strength": shade}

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
        require(not pbr.get("extensions"), "Extended PBR materials are not supported")
        metallic = number(pbr.get("metallicFactor", 1), "metallicFactor")
        roughness = number(pbr.get("roughnessFactor", 1), "roughnessFactor")
        require(0 <= metallic <= 1 and 0 <= roughness <= 1, "Metallic and roughness must be in [0, 1]")
        colour = vector(pbr.get("baseColorFactor", [1, 1, 1, 1]), 4, "baseColorFactor")
        require(all(0 <= c <= 1 for c in colour), "Expected RGBA values in [0, 1]")
        both = material.get("doubleSided", False)
        require(type(both) is bool, "Invalid doubleSided setting")
        image = self.texture(pbr["baseColorTexture"]) if "baseColorTexture" in pbr else None
        glow = self._glow(material, image)
        relief, packed = self._relief(material), self._packed(material, pbr)
        textured = any(i is not None for i in (image, relief[0], packed[0]))
        glass = _thin_glass(material, colour[3], metallic, both, glow, textured)
        key = colour, image, both, glow, metallic, roughness, relief, packed
        if key not in self.materials:
            result = {"baseColorFactor": colour, "metallicFactor": metallic}
            if roughness != 1:
                result["roughnessFactor"] = roughness
            if image is not None:
                result["baseColorTexture"] = {"index": image}
            converted = {"pbrMetallicRoughness": result, "doubleSided": both}
            if glass:
                converted.update(name=THIN_GLASS, alphaMode="BLEND")
            if any(glow):
                self._emit(converted, glow, image)
            self._dress(converted, relief, packed)
            self.materials[key] = self.output.add("materials", converted)
        return self.materials[key], textured
