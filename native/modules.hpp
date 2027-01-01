#pragma once

#include <sol/forward.hpp>

#include <string_view>

namespace rpc {
void bindProcess(sol::state& lua);
void bindStorage(sol::state& lua);
void bindTransport(sol::state& lua);
void bindPicturePipe(sol::state& lua);
void bindDatabase(sol::state& lua);
void bindCodec(sol::state& lua);
void bindPhysics(sol::state& lua);
void bindAudio(sol::state& lua);
void bindEffects(sol::state& lua);
void bindWindow(sol::state& lua);
void closeWindow();
void bindLinks(sol::state& lua, std::string_view mode);
void bindOverlay(sol::state& lua);
void bindGeometry(sol::state& lua);
void bindRig(sol::state& lua);
void bindRenderer(sol::state& lua);
} // namespace rpc
