#import <Cocoa/Cocoa.h>

@interface SkipPreferencesController : NSViewController

@property (nonatomic, strong) NSButton* enableCheckbox;
@property (nonatomic, strong) NSButton* skipManualCheckbox;
@property (nonatomic, strong) NSTextField* queryField;
@property (nonatomic, strong) NSTextField* helpLabel;

- (void)loadSettings;
- (void)saveSettings;

@end
