#import <Foundation/Foundation.h>
#import "SpiritedArray.h"
#include "gif_lib.h"
#include "MemorizedSpiritedArray.h"

@interface StreamedGifDecoder : SpiritedArray
{
	NSString* filePath;

	/**
	 * nil if closed
	 * not nil if open
	 */
	GifFileType* gifFile;
	
	BOOL readingImageData;
	
	int lineWithinFrame;
	int frameIndex;
	unsigned char* rasterBits;
    void (^respoolHandler)(void);
    int transparentColorIndex;
    uint disposalMethod;
    int backgroundColorIndex;

    BOOL mustMaintainTwoDimensionalState;
    MemorizedSpiritedArray* twoDimensionalState;
    BOOL interlaced;
    NSMutableArray* delayInCentisAfterFrames;
    /** From a graphics control extension, for the next image. Zero if there wasn't one. */
    uint pendingDelayInCentis;
}

/**
 * @param framesEncountered a pointer to the index of the most recently encountered image, which should start at -1.
 * Must not be NULL.
 * @return yes, if explicitly terminated
 */
- (BOOL) nextChunk: (int*) framesEncountered;
- (void (^)(void)) respoolHandler;
- (void) setRespoolHandler:(void (^)(void))designatedHandler NS_AVAILABLE_MAC(10_6);
- (unsigned char) colorTableIndexAtFrame:(uint)requestedFrameIndex X:(uint)requestedX Y:(uint)requestedY;
- (SAColorType) pixelColorForColorTableIndex:(unsigned char) colorIndex;
- (BOOL) interlaced;
- (MemorizedSpiritedArray*) unInterlace;

@end
