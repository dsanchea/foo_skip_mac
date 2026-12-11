#pragma once
#include "../fb2k_sdk.h"

// Configuration variables for foo_skip_mac
// The GUIDs are defined in SkipConfig.cpp

namespace skip_config {

extern cfg_bool   cfg_enabled;
extern cfg_bool   cfg_skip_manual;
extern cfg_string cfg_query;

// Defaults
inline constexpr const char* default_query = "%play_count% GREATER 0";

} // namespace skip_config
