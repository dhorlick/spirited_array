//
//  GifEncoder.h
//  spiritedarray
//
//  Created by Dave Horlick on 4/21/13.
//  Copyleft 2013 River Porpoise Software
//

#import <Foundation/Foundation.h>
#import "SpiritedArray.h"

@class SAViewHelper;

@interface GifEncoder : NSObject
{
}

/**
 * Attempts to encode and output the animation to a new GIF file, preserving the delay after each frame.
 * Colors are reduced as necessary to suit the GIF format.
 *
 * Returns NO if the file couldn't be written.
 */
-(BOOL) encode: (SpiritedArray*) designatedSpiritedArray FilePath: (NSString*)designatedFilePath;

/**
 * Like encode:FilePath:, but re-pixelates the animation with the view helper, framed to fit
 * the view helper's bounds, and applies a Gaussian blur if blurRadius is nonzero.
 */
-(BOOL) encodeViewHelper: (SAViewHelper*) viewHelper BlurRadius: (float)blurRadius FilePath: (NSString*)designatedFilePath;

@end
