//
//  SAVideoExportSettingsController.h
//  spiritedarray
//
//  Created by Dave Horlick on 10/3/13.
//  Copyleft 2013 River Porpoise Software
//

#import <Foundation/Foundation.h>
#import "SAVideoExportSettings.h"

@interface SAVideoExportSettingsController : NSObject < NSTextFieldDelegate >

@property (weak) IBOutlet NSTextField* widthInPixelsTextField;
@property (weak) IBOutlet NSTextField* heightInPixelsTextField;
@property (weak) IBOutlet NSMatrix* dimensionsRadioButtonMatrix;
@property (weak) IBOutlet SAVideoExportSettings* videoExportSettings;

@property uint initialWidthInPixels;
@property uint initialHeightInPixels;

/** The size of the tiled picture, without any surrounding margin. Zero if there's nothing to trim to. */
@property uint trimmedWidthInPixels;
@property uint trimmedHeightInPixels;

/** Selects the default choice for a newly-presented export panel. */
- (void)selectDefaultDimensions;

/**
 * YES if the on-screen picture should be exported as-is, at its current tile size: either trimmed to content, or at a
 * custom size that started from there and is no smaller in either direction, which adds a margin.
 */
- (BOOL)usesTrimmedFraming;

- (IBAction)doExportDimensionsCustom:(id)sender;
- (IBAction)doExportDimensionsTrimmedToContent:(id)sender;
- (IBAction)doExportDimensionsMoreOrLessWindowSize:(id)sender;
- (IBAction)doExportDimensionsFullHighDef:(id)sender;
- (IBAction)doExportDimensionsNonFullHighDef:(id)sender;
- (IBAction)doExportDimensionsMediumStandardDef:(id)sender;
- (IBAction)doExportDimensionsSomewhatLargeWidescreen:(id)sender;

@end
