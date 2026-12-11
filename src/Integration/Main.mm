#include "../fb2k_sdk.h"
#include "../Core/SkipConfig.h"
#include "../Core/SkipLogic.h"
#import "../UI/SkipPreferences.h"

DECLARE_COMPONENT_VERSION(
    "Skip Track (Mac)",
    "1.0.0",
    "Native skip component for foobar2000 on macOS.\n"
    "Supports query-based full-track skipping and SKIP tag for partial skipping.\n"
    "Author: community port\n"
    "Inspired by foo_skip by Case"
);

VALIDATE_COMPONENT_FILENAME("foo_skip_mac.component");

namespace {

static const GUID guid_preferences = { 0x9c4e7a2b, 0x1d3f, 0x4e8a, { 0x9b, 0x5c, 0x6d, 0x7e, 0x8f, 0x90, 0xa1, 0xb2 } };

// CORREGIDO: En Mac se hereda directamente de preferences_page
class skip_preferences_page : public preferences_page {
public:
    const char* get_name() override { return "Skip Track (Mac)"; }
    GUID get_guid() override { return guid_preferences; }
    GUID get_parent_guid() override { return preferences_page::guid_tools; }

    // Implementación manual de instantiate para Cocoa
    preferences_page_instance::ptr instantiate(HWND parent, preferences_page_callback::ptr callback) override {
        SkipPreferencesController* vc = [[SkipPreferencesController alloc] init];
        return fb2k::wrapNSObject(vc);
    }
};

FB2K_SERVICE_FACTORY(skip_preferences_page);

} // namespace

// ... (El resto del archivo, la clase skip_play_callback, se queda exactamente igual que antes)
