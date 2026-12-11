#pragma once
#include "../fb2k_sdk.h"

// Configuration GUIDs and variables for foo_skip_mac
// Note: on macOS prefer fb2k::configStore for persistence when possible,
// but cfg_string still works for simple cases in recent SDKs.

namespace skip_config {

// Master GUID for this component's settings
static const GUID guid_config = { 0x8f3a2b1c, 0x4d5e, 0x6f70, { 0x81, 0x92, 0xa3, 0xb4, 0xc5, 0xd6, 0xe7, 0xf8 } };

extern cfg_bool   cfg_enabled;
extern cfg_bool   cfg_skip_manual;
extern cfg_string cfg_query;

// Defaults
inline constexpr const char* default_query = "%play_count% GREATER 0";

} // namespace skip_config
