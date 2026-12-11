#include "SkipConfig.h"

namespace skip_config {

cfg_bool   cfg_enabled(guid_config, 0, true);
cfg_bool   cfg_skip_manual(guid_config, 1, false);
cfg_string cfg_query(guid_config, 2, default_query);

} // namespace skip_config
