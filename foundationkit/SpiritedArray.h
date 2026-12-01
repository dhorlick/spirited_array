#import <Foundation/Foundation.h>
#import "SAHyperPlane.h"

@class MemorizedSpiritedArray;

typedef unsigned char SAByteType;

typedef struct SAColorType {
    SAByteType Red, Green, Blue;
} SAColorType;

BOOL SAEqualColorTypes(SAColorType aColorType, SAColorType bColorType);

NSString* SADescribeColorType(SAColorType colorType);

SAColorType filterPixel(SAColorType originalPixel, SAColorType filter);

@interface SpiritedArray : SAHyperPlane
{
    
}

- (id) initWithFileNameToRead: (NSString*) fileName;
- (SAColorType) pixelColorAtFrame:(uint)frame X:(uint)x Y:(uint)y;
- (void) writePixelColorAtFrame:(uint)frame X:(uint)x Y:(uint)y Color:(SAColorType)color;
- (void) close;
- (BOOL) streamed;
- (MemorizedSpiritedArray *) fitCopyToWidth:(uint)width Height:(uint)height;

/** The delay as recorded in the source, which can be zero. For timing playback, see playbackDelayInCentisAfterFrame:. */
- (uint) delayInCentisAfterFrame: (uint)frame;

/**
 * How long to show a frame when playing or exporting. This is the recorded delay, except that a delay of zero, which
 * includes none being specified, becomes a tenth of a second, as web browsers commonly do.
 */
- (uint) playbackDelayInCentisAfterFrame: (uint)frame;
- (uint) averagePlaybackDelayInCentisBetweenFrames;

+ (SAColorType) white;
+ (SAColorType) black;

@end

