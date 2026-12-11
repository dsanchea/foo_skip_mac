#include "SkipConfig.h"

namespace skip_config {

// Generamos GUIDs únicos para cada configuración
// (Puedes dejar estos valores tal cual, son válidos)
static const GUID guid_cfg_enabled = { 0x1a2b3c4d, 0x1111, 0x2222, { 0x33, 0x44, 0x55, 0x66, 0x77, 0x88, 0x99, 0xaa } };
static const GUID guid_cfg_skip_manual = { 0x2b3c4d5e, 0x3333, 0x4444, { 0x55, 0x66, 0x77, 0x88, 0x99, 0xaa, 0xbb, 0xcc } };
static const GUID guid_cfg_query = { 0x3c4d5e6f, 0x5555, 0x6666, { 0x77, 0x88, 0x99, 0xaa, 0xbb, 0xcc, 0xdd, 0xee } };

// Sintaxis moderna: solo GUID y valor por defecto
cfg_bool   cfg_enabled(guid_cfg_enabled, true);
cfg_bool   cfg_skip_manual(guid_cfg_skip_manual, false);
cfg_string cfg_query(guid_cfg_query, default_query);

} // namespace skip_config
