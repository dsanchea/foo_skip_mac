#include "SkipLogic.h"
#include "SkipConfig.h"
#include <sstream>
#include <algorithm>
#include <cctype>
#include <string>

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

    int h = 0, m = 0, sec = 0;
    if (sscanf(t.c_str(), "%d:%d:%d", &h, &m, &sec) == 3) {
        return h * 3600.0 + m * 60.0 + sec;
    }
    if (sscanf(t.c_str(), "%d:%d", &m, &sec) == 2) {
        return m * 60.0 + sec;
    }
    return 0.0;
}

bool SkipLogic::shouldSkipTrack(metadb_handle_ptr track) {
    if (!skip_config::cfg_enabled.get()) {
        console::print("foo_skip_mac: skipping disabled in config");
        return false;
    }
    if (track.is_empty()) return false;

    // COPIA LOCAL para evitar el puntero colgante si cfg_query cambia desde la UI
    std::string queryCopy = skip_config::cfg_query.get();
    const char* query = queryCopy.c_str();
    
    // Log de depuración: mostramos la query que vamos a usar
    pfc::string_formatter msg;
    msg << "foo_skip_mac: evaluating query: " << query;
    console::print(msg);

    if (queryCopy.empty()) {
        console::print("foo_skip_mac: query is empty, not skipping");
        return false;
    }

    try {
        search_filter::ptr filter = search_filter_manager::get()->create(query);
        if (!filter.is_valid()) {
            console::print("foo_skip_mac: filter is not valid");
            return false;
        }

        metadb_handle_list list;
        list.add_item(track);
        pfc::array_t<bool> mask;
        mask.set_size(1);
        mask[0] = false;

        filter->test_multi(list, mask.get_ptr());
        
        // Log de depuración: mostramos el resultado de la evaluación
        pfc::string_formatter result_msg;
        result_msg << "foo_skip_mac: query result for track: " << (mask[0] ? "MATCH (skip)" : "NO MATCH (play)");
        console::print(result_msg);

        return mask[0];
    } catch (const std::exception& e) {
        pfc::string_formatter err_msg;
        err_msg << "foo_skip_mac: query evaluation failed: " << e.what();
        console::print(err_msg);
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
        std::replace(raw.begin(), raw.end(), ';', ',');
        std::stringstream ss(raw);
        std::string part;

        while (std::getline(ss, part, ',')) {
            part = trim(part);
            if (part.empty()) continue;

            SkipInterval iv;
            size_t dash = part.find('-');
            if (dash == std::string::npos) {
                iv.start = parseTime(part);
                iv.end = -1.0;
            } else if (dash == 0) {
                iv.start = 0.0;
                iv.end = parseTime(part.substr(1));
            } else if (dash == part.size() - 1) {
                iv.start = parseTime(part.substr(0, dash));
                iv.end = -1.0;
            } else {
                iv.start = parseTime(part.substr(0, dash));
                iv.end = parseTime(part.substr(dash + 1));
            }

            if (iv.end >= 0.0 && iv.end <= iv.start) continue;
            result.push_back(iv);
        }
    } catch (...) {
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
