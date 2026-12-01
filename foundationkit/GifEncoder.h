//
//  GifEncoder.h
//  spiritedarray
//
//  Created by Dave Horlick on 4/21/13.
//  Copyleft 2013 River Porpoise Software
//

#import <Foundation/Foundation.h>
#import "SpiritedArray.h"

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

@end
