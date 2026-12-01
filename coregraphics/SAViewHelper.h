//
//  SAViewHelper.h
//  spiritedarray
//
//  Created by Dave Horlick on 3/10/13.
//  Copyleft 2013 River Porpoise Software
//

#import <Foundation/Foundation.h>
#import <Cocoa/Cocoa.h>
#import "SpiritedArray.h"
#import "MemorizedSpiritedArray.h"
#import "SAMetapixelPalette.h"
#import "SATileDrawingStrategy.h"
#import "ImageMetapixelPalette.h"

@interface SAViewHelper : NSObject<CALayerDelegate, NSAnimationDelegate>
{
    NSString* spiritedArraySourceFilePath;
    SpiritedArray* content;
    SpiritedArray* tileContent;
    SAMetapixelPalette* scaledMetapixelPalette;
    SATileDrawingStrategy* tileDrawingStrategy;
    ImageMetapixelPalette* imageMetapixelPalette;
    uint desiredTileWidth;
    uint desiredTileHeight;
}

@property id bounded;
@property uint desiredTileWidth;
@property uint desiredTileHeight;
@property BOOL resizeTileWidthAndHeightTogether;
@property NSString* statusText;

-(id)initWith:(NSObject*)designatedBounded Path:(NSString*) designatedSpiritedArraySourceFilePath;

/**
 * Draws an already-sampled grid, as-is. The other initializer samples the source file to suit the bounds, so the grid
 * it ends up with can differ from the one on screen, even at a size that ought to fit that grid exactly.
 */
-(id)initWith:(NSObject*)designatedBounded Content:(SpiritedArray*)designatedContent TileWidth:(uint)designatedTileWidth TileHeight:(uint)designatedTileHeight;

-(NSString*) spiritedArraySourceFilePath;
-(void) setSpiritedArraySourceFilePath: (NSString*)setSpiritedArraySourceFilePath;

-(void) clearCachedSpiritedArray;
-(void)drawRect:(NSRect)dirtyRect Context:(CGContextRef)context Frame: (uint)frame;
-(MemorizedSpiritedArray*) freeze;

/** Renders a frame at the size of the bounds, blurred if blurRadius is nonzero. The caller must release the result. */
-(CGImageRef) createImageOfFrame:(uint)frame BlurRadius:(float)blurRadius CF_RETURNS_RETAINED;

-(SpiritedArray*) obtainSpiritedArray;
-(SpiritedArray*) content;
-(SpiritedArray*) tileContent;
-(void) setTileDrawingStrategy: (SATileDrawingStrategy*) designatedTileDrawingStrategy;
-(SATileDrawingStrategy*) tileDrawingStrategy;

-(uint) frames;
-(NSRect) bounds;
-(uint) desiredTileWidth;
-(uint) desiredTileHeight;
-(void) regenerateStatusText;

@end
