#include "SkipLogic.h"
#include "SkipConfig.h"
#include <sstream>
#include <algorithm>
#include <cctype>

namespace {

std::string trim(const std::string& s) {
    auto start = s.find_first_not_of(" \t\r\n");
    if (start == std::string::npos) return "";
    auto end = s.find_last_not_of(" \t\r\n");
    return s.substr(start, end - start + 1);
}

} // namespace

double SkipLogic::parseTime(const std::string& s) {
    std::string t = trim(s);
    if (t.empty()) return 0.0;

    // pure seconds
    bool only_digits_or_dot = true;
    for (char c : t) {
        if (!std::isdigit(static_cast<unsigned char>(c)) && c != '.') {
            only_digits_or_dot = false;
            break;
        }
    }
    if (only_digits_or_dot) {
        try { return std::stod(t); } catch (...) { return 0.0; }
    }

    // H:MM:SS or MM:SS
    int h = 0, m = 0, sec = 0;
    char colon1 = 0, colon2 = 0;
    if (sscanf(t.c_str(), "%d:%d:%d", &h, &m, &sec) == 3) {
        return h * 3600.0 + m * 60.0 + sec;
    }
    if (sscanf(t.c_str(), "%d:%d", &m, &sec) == 2) {
        return m * 60.0 + sec;
    }
    return 0.0;
}

bool SkipLogic::shouldSkipTrack(metadb_handle_ptr track) {
    // CAMBIO 1: Usar .get() en lugar de la conversión implícita o el antiguo .get_ptr()
    if (!skip_config::cfg_enabled.get()) return false;
    if (track.is_empty()) return false;

    // CAMBIO 2: Usar .get() para obtener el string
    const char* query = skip_config::cfg_query.get();
    if (!query || !*query) return false;

    try {
        // Use the advanced search filter engine
        search_filter::ptr filter;
        // CAMBIO 3: La API moderna usa create() en lugar de create_filter()
        // y el método para comprobar si es válido es is_valid() en lugar de is_empty()
        search_filter_manager::get()->create(query, filter);
        if (!filter.is_valid()) return false;

        metadb_handle_list list;
        list.add_item(track);
        pfc::array_t<bool> mask;
        mask.set_size(1);
        mask[0] = false;

        filter->test_multi(list, mask.get_ptr());
        return mask[0];
    } catch (const std::exception& e) {
        // CAMBIO 4: Usar formatted_log_t para evitar el error de concatenación
        console::formatted_log_t("foo_skip_mac: query evaluation failed: %s", e.what());
        return false;
    } catch (...) {
        console::error("foo_skip_mac: unknown error evaluating skip query");
        return false;
    }
}

std::vector<SkipInterval> SkipLogic::parseSkipTag(metadb_handle_ptr track) {
    std::vector<SkipInterval> result;
    if (track.is_empty()) return result;

    try {
        file_info_impl info;
        if (!track->get_info(info)) return result;

        const char* skip_val = info.meta_get("SKIP", 0);
        if (!skip_val || !*skip_val) return result;

        std::string raw = skip_val;
        // Support multiple intervals separated by semicolon or comma
        std::replace(raw.begin(), raw.end(), ';', ',');
        std::stringstream ss(raw);
        std::string part;

        while (std::getline(ss, part, ',')) {
            part = trim(part);
            if (part.empty()) continue;

            SkipInterval iv;
            size_t dash = part.find('-');
            if (dash == std::string::npos) {
                // single time → treat as "from this time to end"
                iv.start = parseTime(part);
                iv.end = -1.0;
            } else if (dash == 0) {
                // -TIME → from beginning to TIME
                iv.start = 0.0;
                iv.end = parseTime(part.substr(1));
            } else if (dash == part.size() - 1) {
                // TIME- → from TIME to end
                iv.start = parseTime(part.substr(0, dash));
                iv.end = -1.0;
            } else {
                // A-B
                iv.start = parseTime(part.substr(0, dash));
                iv.end = parseTime(part.substr(dash + 1));
            }

            if (iv.end >= 0.0 && iv.end <= iv.start) continue; // invalid
            result.push_back(iv);
        }
    } catch (...) {
        // ignore malformed tags
    }
    return result;
}

bool SkipLogic::isInSkipInterval(double position, const std::vector<SkipInterval>& intervals) {
    for (const auto& iv : intervals) {
        if (position >= iv.start && (iv.end < 0.0 || position < iv.end)) {
            return true;
        }
    }
    return false;
}
