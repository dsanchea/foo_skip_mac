#include "../fb2k_sdk.h"
#include "../Core/SkipConfig.h"
#include "../Core/SkipLogic.h"
#import "../UI/SkipPreferences.h"

// ---------------------------------------------------------------------------
// Component version
// ---------------------------------------------------------------------------
DECLARE_COMPONENT_VERSION(
    "Skip Track (Mac)",
    "1.0.0",
    "Native skip component for foobar2000 on macOS.\n"
    "Supports query-based full-track skipping and SKIP tag for partial skipping.\n"
    "Author: community port\n"
    "Inspired by foo_skip by Case"
);

VALIDATE_COMPONENT_FILENAME("foo_skip_mac.component");

// ---------------------------------------------------------------------------
// Preferences page
// ---------------------------------------------------------------------------
namespace {

static const GUID guid_preferences = { 0x9c4e7a2b, 0x1d3f, 0x4e8a, { 0x9b, 0x5c, 0x6d, 0x7e, 0x8f, 0x90, 0xa1, 0xb2 } };

class skip_preferences_page : public preferences_page {
public:
    const char* get_name() override {
        return "Skip Track (Mac)";
    }

    GUID get_guid() override {
        return guid_preferences;
    }

    GUID get_parent_guid() override {
        return preferences_page::guid_tools;   // under Tools
    }

    preferences_page_instance::ptr instantiate(HWND parent, preferences_page_callback::ptr callback) override {
        // On macOS we use the NSObject wrapper path
        SkipPreferencesController* vc = [[SkipPreferencesController alloc] init];
        return fb2k::wrapNSObject(vc);
    }
};

FB2K_SERVICE_FACTORY(skip_preferences_page);

} // namespace

// ---------------------------------------------------------------------------
// Play callback – the core skipping logic
// ---------------------------------------------------------------------------
namespace {

class skip_play_callback : public play_callback_static {
public:
    unsigned get_flags() override {
        return flag_on_playback_new_track |
               flag_on_playback_time |
               flag_on_playback_seek |
               flag_on_playback_stop;
    }

    void on_playback_new_track(metadb_handle_ptr p_track) override {
        try {
            m_intervals.clear();
            m_pending_seek = -1.0;

            if (p_track.is_empty()) return;

            // 1) Full track skip?
            bool manual = false;
            // We treat the track as "manual" if the user just selected it.
            // For simplicity we rely on the cfg_skip_manual flag for now.
            if (SkipLogic::shouldSkipTrack(p_track)) {
                if (!skip_config::cfg_skip_manual) {
                    // Check if this was a manual selection – simplified:
                    // for the first version we always honour the query when enabled.
                }
                console::formatter() << "foo_skip_mac: skipping track (query matched)";
                // Ask the player to go to the next track
                static_api_ptr_t<playback_control> pc;
                pc->start(playback_control::track_command_next);
                return;
            }

            // 2) Partial skip via SKIP tag
            m_intervals = SkipLogic::parseSkipTag(p_track);
            if (!m_intervals.empty()) {
                // If the beginning should be skipped, seek immediately
                double pos = 0.0;
                static_api_ptr_t<playback_control> pc;
                if (pc->get_now_playing(p_track)) { // still the same
                    // seek past the first interval if it starts at 0
                    for (const auto& iv : m_intervals) {
                        if (iv.start <= 0.05) {
                            double target = (iv.end < 0.0) ? 999999.0 : iv.end;
                            m_pending_seek = target;
                            break;
                        }
                    }
                }
            }
        } catch (const std::exception& e) {
            console::formatter() << "foo_skip_mac: exception in on_playback_new_track: " << e.what();
        } catch (...) {
            console::error("foo_skip_mac: unknown exception in on_playback_new_track");
        }
    }

    void on_playback_time(double p_time) override {
        try {
            if (m_pending_seek >= 0.0) {
                static_api_ptr_t<playback_control> pc;
                pc->playback_seek(m_pending_seek);
                m_pending_seek = -1.0;
                return;
            }

            if (m_intervals.empty()) return;

            if (SkipLogic::isInSkipInterval(p_time, m_intervals)) {
                // Find the end of the current interval and jump there
                for (const auto& iv : m_intervals) {
                    if (p_time >= iv.start && (iv.end < 0.0 || p_time < iv.end)) {
                        static_api_ptr_t<playback_control> pc;
                        if (iv.end < 0.0) {
                            // skip to next track
                            pc->start(playback_control::track_command_next);
                        } else {
                            pc->playback_seek(iv.end);
                        }
                        break;
                    }
                }
            }
        } catch (...) {
            // never let exceptions escape
        }
    }

    void on_playback_seek(double p_time) override {
        // reset pending seek if user seeks manually
        m_pending_seek = -1.0;
    }

    void on_playback_stop(play_control::t_stop_reason p_reason) override {
        m_intervals.clear();
        m_pending_seek = -1.0;
    }

    // unused
    void on_playback_starting(play_control::t_track_command, bool) override {}
    void on_playback_pause(bool) override {}
    void on_playback_edited(metadb_handle_ptr) override {}
    void on_playback_dynamic_info(const file_info&) override {}
    void on_playback_dynamic_info_track(const file_info&) override {}
    void on_volume_change(float) override {}

private:
    std::vector<SkipInterval> m_intervals;
    double m_pending_seek = -1.0;
};

FB2K_SERVICE_FACTORY(skip_play_callback);

} // namespace
