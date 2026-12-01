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
static const NSInteger trimmedToContentTag = 6;

@implementation SAVideoExportSettingsController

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

- (BOOL)isTrimmedToContent
{
    return [self.dimensionsRadioButtonMatrix selectedTag]==trimmedToContentTag
        && [self.videoExportSettings.widthInPixels unsignedIntValue]==self.trimmedWidthInPixels
        && [self.videoExportSettings.heightInPixels unsignedIntValue]==self.trimmedHeightInPixels;
}

- (IBAction)doExportDimensionsTrimmedToContent:(id)sender
{
    self.videoExportSettings.widthInPixels = [NSNumber numberWithUnsignedInt:self.trimmedWidthInPixels];
    self.videoExportSettings.heightInPixels = [NSNumber numberWithUnsignedInt:self.trimmedHeightInPixels];
}

- (IBAction)doExportDimensionsMoreOrLessWindowSize:(id)sender
{
    self.videoExportSettings.widthInPixels = [NSNumber numberWithUnsignedInt:self.initialWidthInPixels];
    self.videoExportSettings.heightInPixels = [NSNumber numberWithUnsignedInt:self.initialHeightInPixels];
}

- (IBAction)doExportDimensionsFullHighDef:(id)sender
{
    self.videoExportSettings.widthInPixels = [NSNumber numberWithUnsignedInt:1920U];
    self.videoExportSettings.heightInPixels = [NSNumber numberWithUnsignedInt:1080U];
}

- (IBAction)doExportDimensionsNonFullHighDef:(id)sender
{
    self.videoExportSettings.widthInPixels = [NSNumber numberWithUnsignedInt:1280U];
    self.videoExportSettings.heightInPixels = [NSNumber numberWithUnsignedInt:720U];
}

- (IBAction)doExportDimensionsMediumStandardDef:(id)sender
{
    self.videoExportSettings.widthInPixels = [NSNumber numberWithUnsignedInt:640U];
    self.videoExportSettings.heightInPixels = [NSNumber numberWithUnsignedInt:480U];
}

- (IBAction)doExportDimensionsSomewhatLargeWidescreen:(id)sender
{
    self.videoExportSettings.widthInPixels = [NSNumber numberWithUnsignedInt:853U];
    self.videoExportSettings.heightInPixels = [NSNumber numberWithUnsignedInt:480U];
}

- (void)awakeFromNib
{
    self.widthInPixelsTextField.delegate = self;
    self.heightInPixelsTextField.delegate = self;
}

- (BOOL)control:(NSControl *)control isValidObject:(id)object
{
    return [object isKindOfClass:[NSNumber class]];
}

@end
