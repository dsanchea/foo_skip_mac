#pragma once
#include "../fb2k_sdk.h"
#include <string>
#include <vector>
#include <optional>

struct SkipInterval {
    double start = 0.0;   // seconds (inclusive)
    double end   = -1.0;  // seconds (exclusive). -1 means "until end of track"
};

class SkipLogic {
public:
    // Evaluate whether the whole track should be skipped according to the current query
    static bool shouldSkipTrack(metadb_handle_ptr track);

    // Parse the SKIP tag from the track and return list of intervals to skip
    static std::vector<SkipInterval> parseSkipTag(metadb_handle_ptr track);

    // Helper: convert "MM:SS" or "H:MM:SS" or seconds to double
    static double parseTime(const std::string& s);

    // Check if current playback position is inside any skip interval
    static bool isInSkipInterval(double position, const std::vector<SkipInterval>& intervals);
};
