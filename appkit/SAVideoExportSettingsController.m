//
//  SAVideoExportSettingsController.m
//  spiritedarray
//
//  Created by Dave Horlick on 10/3/13.
//  Copyleft 2013 River Porpoise Software
//

#import "SAVideoExportSettingsController.h"

// These match the tags of the radio button cells in MainMenu.xib.
static const NSInteger moreOrLessWindowSizeTag = 0;
static const NSInteger customTag = 5;
static const NSInteger trimmedToContentTag = 6;

@implementation SAVideoExportSettingsController
{
    // Whether the most recently selected choice, other than custom, was trimmed to content.
    BOOL basedOnTrimmedToContent;
}

- (void)selectDefaultDimensions
{
    BOOL canTrim = self.trimmedWidthInPixels>0 && self.trimmedHeightInPixels>0;
    [[self.dimensionsRadioButtonMatrix cellWithTag:trimmedToContentTag] setEnabled:canTrim];
    
    if (canTrim)
    {
        [self.dimensionsRadioButtonMatrix selectCellWithTag:trimmedToContentTag];
        [self doExportDimensionsTrimmedToContent:nil];
    }
    else
    {
        [self.dimensionsRadioButtonMatrix selectCellWithTag:moreOrLessWindowSizeTag];
        [self doExportDimensionsMoreOrLessWindowSize:nil];
    }
}

- (BOOL)usesTrimmedFraming
{
    return basedOnTrimmedToContent
        && self.trimmedWidthInPixels>0 && self.trimmedHeightInPixels>0
        && [self.videoExportSettings.widthInPixels unsignedIntValue]>=self.trimmedWidthInPixels
        && [self.videoExportSettings.heightInPixels unsignedIntValue]>=self.trimmedHeightInPixels;
}

- (IBAction)doExportDimensionsCustom:(id)sender
{
    // Deliberately leaves the width and height alone, so the previous choice can be adjusted. This action has to exist:
    // without one of its own, the custom cell would send the matrix's action, which restores the window size.
}

- (IBAction)doExportDimensionsTrimmedToContent:(id)sender
{
    basedOnTrimmedToContent = YES;
    self.videoExportSettings.widthInPixels = [NSNumber numberWithUnsignedInt:self.trimmedWidthInPixels];
    self.videoExportSettings.heightInPixels = [NSNumber numberWithUnsignedInt:self.trimmedHeightInPixels];
}

- (IBAction)doExportDimensionsMoreOrLessWindowSize:(id)sender
{
    basedOnTrimmedToContent = NO;
    self.videoExportSettings.widthInPixels = [NSNumber numberWithUnsignedInt:self.initialWidthInPixels];
    self.videoExportSettings.heightInPixels = [NSNumber numberWithUnsignedInt:self.initialHeightInPixels];
}

- (IBAction)doExportDimensionsFullHighDef:(id)sender
{
    basedOnTrimmedToContent = NO;
    self.videoExportSettings.widthInPixels = [NSNumber numberWithUnsignedInt:1920U];
    self.videoExportSettings.heightInPixels = [NSNumber numberWithUnsignedInt:1080U];
}

- (IBAction)doExportDimensionsNonFullHighDef:(id)sender
{
    basedOnTrimmedToContent = NO;
    self.videoExportSettings.widthInPixels = [NSNumber numberWithUnsignedInt:1280U];
    self.videoExportSettings.heightInPixels = [NSNumber numberWithUnsignedInt:720U];
}

- (IBAction)doExportDimensionsMediumStandardDef:(id)sender
{
    basedOnTrimmedToContent = NO;
    self.videoExportSettings.widthInPixels = [NSNumber numberWithUnsignedInt:640U];
    self.videoExportSettings.heightInPixels = [NSNumber numberWithUnsignedInt:480U];
}

- (IBAction)doExportDimensionsSomewhatLargeWidescreen:(id)sender
{
    basedOnTrimmedToContent = NO;
    self.videoExportSettings.widthInPixels = [NSNumber numberWithUnsignedInt:853U];
    self.videoExportSettings.heightInPixels = [NSNumber numberWithUnsignedInt:480U];
}

- (void)awakeFromNib
{
    self.widthInPixelsTextField.delegate = self;
    self.heightInPixelsTextField.delegate = self;
}

// Typing a width or height makes the size a custom one.
- (void)controlTextDidChange:(NSNotification *)notification
{
    [self.dimensionsRadioButtonMatrix selectCellWithTag:customTag];
}

- (BOOL)control:(NSControl *)control isValidObject:(id)object
{
    return [object isKindOfClass:[NSNumber class]];
}

@end
