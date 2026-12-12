#import "SkipPreferences.h"
#include "../Core/SkipConfig.h"
#include "../fb2k_sdk.h"

@interface FlippedView : NSView
@end
@implementation FlippedView
- (BOOL)isFlipped { return YES; }
@end

@interface SkipPreferencesController () <NSTextFieldDelegate>
@end

@implementation SkipPreferencesController

- (void)loadView {
    FlippedView* view = [[FlippedView alloc] initWithFrame:NSMakeRect(0, 0, 480, 220)];
    self.view = view;
    [self buildUI];
    [self loadSettings];
}

- (void)buildUI {
    CGFloat y = 20;
    CGFloat labelX = 20;
    CGFloat controlX = 20;

    // Enable checkbox
    self.enableCheckbox = [[NSButton alloc] initWithFrame:NSMakeRect(controlX, y, 300, 20)];
    self.enableCheckbox.buttonType = NSButtonTypeSwitch;
    self.enableCheckbox.title = @"Enable track skipping";
    self.enableCheckbox.font = [NSFont systemFontOfSize:12];
    [self.enableCheckbox setTarget:self];
    [self.enableCheckbox setAction:@selector(settingChanged:)];
    [self.view addSubview:self.enableCheckbox];
    y += 28;

    // Skip manual checkbox
    self.skipManualCheckbox = [[NSButton alloc] initWithFrame:NSMakeRect(controlX, y, 400, 20)];
    self.skipManualCheckbox.buttonType = NSButtonTypeSwitch;
    self.skipManualCheckbox.title = @"Skip even manually selected tracks";
    self.skipManualCheckbox.font = [NSFont systemFontOfSize:12];
    [self.skipManualCheckbox setTarget:self];
    [self.skipManualCheckbox setAction:@selector(settingChanged:)];
    [self.view addSubview:self.skipManualCheckbox];
    y += 36;

    // Query label
    NSTextField* qLabel = [[NSTextField alloc] initWithFrame:NSMakeRect(labelX, y, 200, 17)];
    qLabel.stringValue = @"Skip query:";
    qLabel.editable = NO;
    qLabel.bordered = NO;
    qLabel.backgroundColor = [NSColor clearColor];
    qLabel.font = [NSFont systemFontOfSize:12];
    [self.view addSubview:qLabel];
    y += 22;

    // Query text field
    self.queryField = [[NSTextField alloc] initWithFrame:NSMakeRect(controlX, y, 440, 24)];
    self.queryField.font = [NSFont systemFontOfSize:12];
    self.queryField.placeholderString = @"%play_count% GREATER 0";
    [self.queryField setTarget:self];
    [self.queryField setAction:@selector(settingChanged:)];
    self.queryField.delegate = self;
    [self.view addSubview:self.queryField];
    y += 34;

    // Help text
    self.helpLabel = [[NSTextField alloc] initWithFrame:NSMakeRect(labelX, y, 440, 60)];
    self.helpLabel.stringValue = @"Examples:\n%play_count% GREATER 0\n%rating% IS 1 OR %last_played% DURING LAST 8 HOURS\n\nSKIP tag examples: -0:01:25   3:00-   0:30-2:00";
    self.helpLabel.editable = NO;
    self.helpLabel.bordered = NO;
    self.helpLabel.backgroundColor = [NSColor clearColor];
    self.helpLabel.font = [NSFont systemFontOfSize:11];
    self.helpLabel.textColor = [NSColor secondaryLabelColor];
    [self.view addSubview:self.helpLabel];
}

- (void)loadSettings {
    self.enableCheckbox.state = skip_config::cfg_enabled.get() ? NSControlStateValueOn : NSControlStateValueOff;
    self.skipManualCheckbox.state = skip_config::cfg_skip_manual.get() ? NSControlStateValueOn : NSControlStateValueOff;

    // Hacemos una copia LOCAL del string para evitar el puntero colgante
    std::string queryCopy = skip_config::cfg_query.get();
    
    if (queryCopy.empty()) {
        // Si está vacía, persistimos el valor por defecto
        skip_config::cfg_query = "%play_count% GREATER 0";
        self.queryField.stringValue = @"%play_count% GREATER 0";
    } else {
        self.queryField.stringValue = [NSString stringWithUTF8String:queryCopy.c_str()];
    }
}

- (void)saveSettings {
    skip_config::cfg_enabled = (self.enableCheckbox.state == NSControlStateValueOn);
    skip_config::cfg_skip_manual = (self.skipManualCheckbox.state == NSControlStateValueOn);
    
    // Guardamos la query en la configuración
    const char* newQuery = [self.queryField.stringValue UTF8String];
    skip_config::cfg_query = newQuery;
}

- (void)settingChanged:(id)sender {
    [self saveSettings];
}

// Se llama cuando el usuario termina de editar (Enter o pierde el foco)
- (void)controlTextDidEndEditing:(NSNotification *)notification {
    [self saveSettings];
}

@end
