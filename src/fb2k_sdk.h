#pragma once

// Include order is important for the foobar2000 SDK on macOS
#include <SDK/foobar2000.h>
#include <helpers/foobar2000+atl.h>

#ifdef __OBJC__
#import <Cocoa/Cocoa.h>
#import <helpers-mac/foobar2000-mac-helpers.h>
#endif
