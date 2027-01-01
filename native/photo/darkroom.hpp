#pragma once

#include "photo.hpp"

// Filters for the photo in the review. The original file and its pixels never change.
namespace rpc::photo::darkroom {
void load(std::string path, Frame small, Proof proof);
void empty();
bool review(float x, float y, float w, float h, bool original);
std::string attachment();
void bind(sol::table& archive);
} // namespace rpc::photo::darkroom
