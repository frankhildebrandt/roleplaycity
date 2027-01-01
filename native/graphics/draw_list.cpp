#include "draw_list.hpp"
#include "camera.hpp"
#include "geometry.hpp"
#ifdef RPC_GPU
#include "gpu/recorder.hpp"
#endif

#include <algorithm>

namespace {
// The farthest point orders the open sea and the sky behind everything they surround.
float reach(const rpc::Sphere& sphere) {
    return Vector3Length(sphere.center) + sphere.radius;
}

#ifndef RPC_GPU
void drawPart(const rpc::StaticModel::Part& part, const rpc::SceneryProgram& program, int count) {
    if (program.textured) {
        const auto tint = ColorNormalize(part.tint);
        glUniform4f(program.tint, tint.x, tint.y, tint.z, tint.w);
        glUniform3f(program.glow, part.glow.x, part.glow.y, part.glow.z);
        glUniform4f(program.body, part.body.x, part.body.y, part.body.z, part.body.w);
        for (int i = rpc::StaticModel::mapCount; i-- > 0;)
            rpc::bindTexture(i, GL_TEXTURE_2D, part.maps[i].id ? part.maps[i].id : rlGetTextureIdDefault());
    }
    if (part.doubleSided) rlDisableBackfaceCulling();
    glBindVertexArray(part.mesh.vaoId);
    glDrawElementsInstanced(GL_TRIANGLES, 3 * part.mesh.triangleCount, GL_UNSIGNED_SHORT, nullptr, count);
    if (part.doubleSided) rlEnableBackfaceCulling();
}
#endif
} // namespace

namespace rpc {
void DrawList::begin(const Matrix& clip, Vector3 center, DepthRange depth) {
    frustum = Frustum(clip, depth);
    origin = center;
    weathered = {};
    clear();
    panes.clear();
}

void DrawList::clear() {
    items.clear();
    models.clear();
    placements.clear();
}

// Test animated bounds in the same frame and depth range as the current pass.
bool DrawList::visible(double x, double y, double z, float radius) const {
    return frustum.contains({relativeTo(origin, x, y, z), radius});
}

void DrawList::add(const Geometry& geometry, Matrix model) {
#ifdef RPC_GPU
    if (!geometry.mesh()) return;
#else
    if (!geometry.mesh().vboId) return;
#endif
    model.m12 -= origin.x;
    model.m13 -= origin.y;
    model.m14 -= origin.z;
    const Sphere bounds{Vector3Transform(geometry.bounds().center, model), geometry.bounds().radius};
    if (!frustum.contains(bounds)) return;
    items.push_back({bounds, reach(bounds), false, &geometry.mesh(), {}, models.size(), 1});
    model.m7 = weathered.x;
    model.m11 = weathered.y;
    model.m15 = weathered.z;
    models.push_back(model);
}

// The affine transform uses only xyz. Its spare fourth row carries a signed LOD threshold, then water, dirt and speed.
void DrawList::transition(const Geometry& geometry, float x, float z, float mask) {
    auto model = MatrixTranslate(x, 0, z);
    model.m3 = mask;
    add(geometry, model);
}

void DrawList::add(StaticModel& model, int level, const std::vector<Placement>& objects, bool textured,
                   std::span<const float> masks) {
    const auto& [parts, bounds] = model.level(level);
    const auto [solid, glass] = Glazing::split(parts, textured);
    if (solid.empty() && glass.empty()) return;
    Item item{{{}, INFINITY}, INFINITY, false, nullptr, solid, placements.size(), 0};
    for (std::size_t index = 0; index < objects.size(); ++index) {
        const auto& object = objects[index];
        const auto center = object.apply(bounds.center) - origin;
        const Sphere sphere{center, bounds.radius * object.scale};
        if (!frustum.contains(sphere)) continue;
        const float distance = reach(sphere);
        item.distance = std::min(item.distance, distance);
        placements.push_back(object);
        // Static yaw has no x component. Pack only after culling, outside the range of unit quaternions.
        if (index < masks.size() && masks[index] != 0) {
            placements.back().rotation.x = masks[index] + (masks[index] > 0 ? 1 : -1);
            item.fading = true;
        }
        for (const auto& part : glass) panes.add(distance, part, placements.back());
        ++item.count;
    }
    if (!item.count || solid.empty()) return;
    if (textured) model.prepare(level, false);
    items.push_back(item);
}

std::vector<Sphere> DrawList::larger(float radius) const {
    std::vector<Sphere> found;
    for (const auto& item : items)
        if (item.mesh && item.bounds.radius >= radius) found.push_back(item.bounds);
    return found;
}

// Skinned and transparent surfaces blend over the finished scenery, so call this before drawing them.
void DrawList::submit(const SceneryProgram& program) {
    if (items.empty()) return;
    std::sort(items.begin(), items.end(), [](const Item& a, const Item& b) { return a.distance < b.distance; });
    draw(program, frustum);
#ifdef RPC_GPU
    for (const auto& item : items)
        if (item.mesh && item.mesh->has(gpu::Layer::panes))
            panes.add(item.distance, *item.mesh, models[item.first]);
#endif
    clear();
}

void DrawList::glaze(const SceneryProgram& program) {
    if (panes.empty()) return;
#ifdef RPC_GPU
    panes.draw(placements,
               [&](const SceneryMesh& mesh, Matrix model) {
                   program.recorder.geometry(mesh, model, gpu::Layer::panes);
               },
               [&](const StaticModel::Part& part, auto batch) { program.recorder.glass(part, batch); });
#else
    rlDrawRenderBatchActive();
    float previous[4];
    glGetFloatv(GL_BLEND_COLOR, previous);
    rlDisableDepthMask();
    glBlendFuncSeparate(GL_CONSTANT_COLOR, GL_ONE_MINUS_CONSTANT_COLOR, GL_ZERO, GL_ONE);
    glUseProgram(program.shader().id);
    glUniform1i(program.surface, 12);
    panes.draw(placements, [](const SceneryMesh&, Matrix) {}, [&](const StaticModel::Part& part, auto batch) {
        const float alpha = part.tint.a / 255.0f;
        glBlendColor(alpha, alpha, alpha, alpha);
        glUniform4fv(program.placement, 2 * static_cast<int>(batch.size()), &batch.front().position.x);
        drawPart(part, program, static_cast<int>(batch.size()));
    });
    glBindVertexArray(0);
    glBindTexture(GL_TEXTURE_2D, 0);
    glUseProgram(0);
    glBlendColor(previous[0], previous[1], previous[2], previous[3]);
    glBlendFunc(GL_SRC_ALPHA, GL_ONE_MINUS_SRC_ALPHA);
    rlEnableDepthMask();
#endif
}

void DrawList::draw(const SceneryProgram& program, const Frustum& view) const {
    // add() already rejected invisible items. Only individual faces of a light cube use a new view.
    const bool filtered = &view == &frustum;
#ifdef RPC_GPU
    const auto shown = [&](const Item& item) { return filtered || view.contains(item.bounds); };
    for (const auto& item : items) {
        if (!shown(item)) continue;
        if (item.mesh) {
            if (!program.recorder.shading() || item.mesh->has(gpu::Layer::solid))
                program.recorder.geometry(*item.mesh, models[item.first]);
            continue;
        }
        for (size_t i = 0; i < item.count; i += placementBatch) {
            const size_t count = std::min(placementBatch, item.count - i);
            program.recorder.instances(item.parts, {placements.data() + item.first + i, count}, item.fading);
        }
    }
    if (!program.recorder.shading()) return;
    for (const auto layer : {gpu::Layer::lacquer, gpu::Layer::ground, gpu::Layer::foliage, gpu::Layer::cards,
                             gpu::Layer::windows, gpu::Layer::water, gpu::Layer::sky}) {
        for (const auto& item : items)
            if (item.mesh && item.mesh->has(layer) && shown(item))
                program.recorder.geometry(*item.mesh, models[item.first], layer);
    }
#else
    glUseProgram(program.shader().id);
    // Procedural geometry shares the object shader before any imported map has been drawn.
    for (int i = StaticModel::mapCount; i-- > 0;) bindTexture(i, GL_TEXTURE_2D, rlGetTextureIdDefault());
    int surface = -1;
    for (const auto& item : items) {
        if (!filtered && !view.contains(item.bounds)) continue;
        const int kind = item.mesh ? 0 : 12;
        if (kind != surface) glUniform1i(program.surface, surface = kind);
        if (item.mesh) {
            glUniformMatrix4fv(program.model, 1, GL_FALSE, MatrixToFloat(models[item.first]));
            glBindVertexArray(item.mesh->vaoId);
            glDrawArrays(GL_TRIANGLES, 0, item.mesh->vertexCount);
            continue;
        }
        for (size_t i = 0; i < item.count; i += placementBatch) {
            const auto count = static_cast<int>(std::min(placementBatch, item.count - i));
            glUniform4fv(program.placement, 2 * count, &placements[item.first + i].position.x);
            for (const auto& part : item.parts)
                drawPart(part, program, count);
        }
    }
    glBindVertexArray(0);
    glBindTexture(GL_TEXTURE_2D, 0);
    glUseProgram(0);
#endif
}
} // namespace rpc
