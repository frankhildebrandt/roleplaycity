#include "modules.hpp"

#include <chrono>
#include <vector>
#include <reactphysics3d/reactphysics3d.h>
#include <sol/sol.hpp>

#include <cmath>
#include <cstdint>
#include <stdexcept>
#include <tuple>
#include <unordered_map>

namespace {
using Id = std::int64_t;
using rp3d::BodyType;
using rp3d::RigidBody;
using rp3d::Vector3;

Vector3 vector(double x, double y, double z) {
    Vector3 v{x, y, z};
    if (!v.isFinite()) throw std::invalid_argument("Expected a finite physics vector");
    return v;
}

rp3d::Transform pose(double x, double y, double z, double qx, double qy, double qz, double qw) {
    rp3d::Quaternion q{qx, qy, qz, qw};
    if (!std::isfinite(q.lengthSquare()) || q.length() <= rp3d::MACHINE_EPSILON)
        throw std::invalid_argument("Expected a nonzero finite quaternion");
    return {vector(x, y, z), q.getUnit()};
}

void stop(RigidBody& body) {
    body.setLinearVelocity(Vector3::zero());
    body.setAngularVelocity(Vector3::zero());
}

// PhysicsCommon owns the world and releases its bodies before the remaining shapes.
class World {
  public:
    explicit World(double gravityY) {
        rp3d::PhysicsWorld::WorldSettings settings;
        settings.gravity = vector(0, gravityY, 0);
        world = common.createPhysicsWorld(settings);
    }
    World(const World&) = delete;
    World& operator=(const World&) = delete;

    void box(Id id, double mass, double width, double height, double depth, double x, double y, double z,
             double qx, double qy, double qz, double qw, double friction, double restitution) {
        const auto half = vector(width, height, depth) * 0.5;
        const auto transform = pose(x, y, z, qx, qy, qz, qw);
        if (half.getMinValue() <= rp3d::MACHINE_EPSILON || !std::isfinite(mass) || mass < 0)
            throw std::invalid_argument("Expected positive box dimensions and nonnegative mass");
        if (!std::isfinite(friction) || friction < 0 || !(restitution >= 0 && restitution <= 1))
            throw std::invalid_argument("Expected nonnegative friction and restitution in [0, 1]");
        if (boxes.contains(id)) throw std::invalid_argument("Duplicate physics body ID");

        auto* shape = common.createBoxShape(half);
        const auto inertia = shape->getLocalInertiaTensor(mass);
        if (mass > 0 && (mass <= rp3d::MACHINE_EPSILON || !inertia.isFinite() ||
                         inertia.getMinValue() <= rp3d::MACHINE_EPSILON)) {
            common.destroyBoxShape(shape);
            throw std::invalid_argument("Box mass or inertia outside solver range");
        }
        auto* body = world->createRigidBody(transform);
        if (mass == 0) {
            body->setType(BodyType::STATIC);
        } else {
            body->setMass(mass);
            body->setLocalInertiaTensor(inertia);
        }
        auto& material = body->addCollider(shape, rp3d::Transform::identity())->getMaterial();
        material.setFrictionCoefficient(friction);
        material.setBounciness(restitution);
        boxes.emplace(id, Box{body, shape});
    }

    bool remove(Id id) {
        const auto it = boxes.find(id);
        if (it == boxes.end()) return false;
        world->destroyRigidBody(it->second.body);
        common.destroyBoxShape(it->second.shape);
        boxes.erase(it);
        return true;
    }

    void step(double dt) {
        if (!std::isfinite(dt) || dt <= 0) throw std::invalid_argument("Expected a positive physics step");
        world->update(dt);
    }

    auto state(Id id) const {
        const auto& body = get(id);
        const auto& p = body.getTransform().getPosition();
        const auto& q = body.getTransform().getOrientation();
        return std::tuple{p.x, p.y, p.z, q.x, q.y, q.z, q.w, body.isSleeping()};
    }

    // Apply J immediately. The box's diagonal inertia tensor is expressed in local axes.
    void impulse(Id id, double ix, double iy, double iz, double wx, double wy, double wz) {
        auto& body = get(id);
        if (body.getType() != BodyType::DYNAMIC) return;
        const auto j = vector(ix, iy, iz);
        const auto arm = vector(wx, wy, wz) - body.getTransform().getPosition();
        const auto& q = body.getTransform().getOrientation();
        const auto local = q.getConjugate() * arm.cross(j);
        const auto spin = q * (local / body.getLocalInertiaTensor());
        body.setLinearVelocity(body.getLinearVelocity() + j / body.getMass());
        body.setAngularVelocity(body.getAngularVelocity() + spin);
    }

    // Detaching wakes sleeping neighbours and drops disabled contact pairs before a teleport.
    void place(Id id, double x, double y, double z, double qx, double qy, double qz, double qw) {
        auto& body = get(id);
        const auto transform = pose(x, y, z, qx, qy, qz, qw);
        auto* collider = body.getCollider(0);
        auto* shape = collider->getCollisionShape();
        const auto material = collider->getMaterial();
        body.removeCollider(collider);
        stop(body);
        body.setTransform(transform);
        body.addCollider(shape, rp3d::Transform::identity())->setMaterial(material);
    }

    void kinematic(Id id, bool enabled) {
        auto& body = get(id);
        if (body.getType() == BodyType::STATIC) return;
        if (enabled && body.getType() == BodyType::DYNAMIC) stop(body);
        body.setType(enabled ? BodyType::KINEMATIC : BodyType::DYNAMIC);
    }

    void sleep(Id id, bool asleep) { get(id).setIsSleeping(asleep); }
    void velocity(Id id, double x, double y, double z) { get(id).setLinearVelocity(vector(x, y, z)); }

  private:
    struct Box {
        RigidBody* body;
        rp3d::BoxShape* shape;
    };

    RigidBody& get(Id id) const {
        const auto it = boxes.find(id);
        if (it == boxes.end()) throw std::invalid_argument("Unknown physics body ID");
        return *it->second.body;
    }

    rp3d::PhysicsCommon common;
    rp3d::PhysicsWorld* world;
    std::unordered_map<Id, Box> boxes;
};
} // namespace

void rpc::bindPhysics(sol::state& lua) {
    lua.new_usertype<World>("Physics", sol::constructors<World(double)>(), "box", &World::box, "remove",
                            &World::remove, "step", &World::step, "state", &World::state, "impulse",
                            &World::impulse, "place", &World::place, "kinematic", &World::kinematic, "sleep",
                            &World::sleep, "velocity", &World::velocity);
}
