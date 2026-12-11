#include "../fb2k_sdk.h"
#include "../Core/SkipConfig.h"
#include "../Core/SkipLogic.h"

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

// Clase auxiliar para ejecutar la acción de saltar en el hilo principal
class skip_to_next_callback : public main_thread_callback {
public:
    void callback_run() override {
        static_api_ptr_t<playback_control> pc;
        pc->start(playback_control::track_command_next);
    }
};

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
            if (SkipLogic::shouldSkipTrack(p_track)) {
                pfc::string_formatter msg;
                msg << "foo_skip_mac: skipping track (query matched)";
                console::print(msg);
                
                // CORREGIDO: Usamos main_thread_callback en lugar de llamar a playback_control directamente
                main_thread_callback::ptr callback = new service_impl_t<skip_to_next_callback>();
                callback->add_to_queue();
                return;
            }

            // 2) Partial skip via SKIP tag
            m_intervals = SkipLogic::parseSkipTag(p_track);
            if (!m_intervals.empty()) {
                double pos = 0.0;
                static_api_ptr_t<playback_control> pc;
                if (pc->get_now_playing(p_track)) {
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
            pfc::string_formatter msg;
            msg << "foo_skip_mac: exception in on_playback_new_track: " << e.what();
            console::print(msg);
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
                for (const auto& iv : m_intervals) {
                    if (p_time >= iv.start && (iv.end < 0.0 || p_time < iv.end)) {
                        static_api_ptr_t<playback_control> pc;
                        if (iv.end < 0.0) {
                            // CORREGIDO: También usamos main_thread_callback aquí
                            main_thread_callback::ptr callback = new service_impl_t<skip_to_next_callback>();
                            callback->add_to_queue();
                        } else {
                            pc->playback_seek(iv.end);
                        }
                        break;
                    }
                }
            }
        } catch (...) {
        }
    }

    void on_playback_seek(double p_time) override {
        m_pending_seek = -1.0;
    }

    void on_playback_stop(play_control::t_stop_reason p_reason) override {
        m_intervals.clear();
        m_pending_seek = -1.0;
    }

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
