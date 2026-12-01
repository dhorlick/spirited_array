//
//  GifEncoder.m
//  spiritedarray
//
//  Created by Dave Horlick on 4/21/13.
//  Copyleft 2013 River Porpoise Software
//

#import "GifEncoder.h"
#import "SACoreGraphicsConverter.h"
#import <ImageIO/ImageIO.h>

@implementation GifEncoder

-(BOOL) encode: (SpiritedArray*) designatedSpiritedArray FilePath: (NSString*)designatedFilePath
{
    uint frames = [designatedSpiritedArray frames];
    
    CGImageDestinationRef destination = CGImageDestinationCreateWithURL(
            (__bridge CFURLRef)[NSURL fileURLWithPath:designatedFilePath],
            CFSTR("com.compuserve.gif"), frames, NULL);
    
    if (destination==NULL)
        return NO;
    
    for (uint frame=0U; frame<frames; frame++)
    {
        @autoreleasepool
        {
            CGImageRef image = [SACoreGraphicsConverter convertToCoreGraphicsImage:designatedSpiritedArray Frame:frame];
            
            if (image==NULL)
            {
                CFRelease(destination);
                return NO;
            }
            
            // GIF delays are in hundredths of a second, but ImageIO expects seconds.
            NSNumber* delayInSeconds = @([designatedSpiritedArray delayInCentisAfterFrame:frame] / 100.0);
            NSDictionary* frameProperties = @{(__bridge NSString*)kCGImagePropertyGIFDictionary:
                    @{(__bridge NSString*)kCGImagePropertyGIFDelayTime: delayInSeconds,
                      (__bridge NSString*)kCGImagePropertyGIFUnclampedDelayTime: delayInSeconds}};
            
            // ImageIO takes care of reducing colors to fit within GIF's limit of 256.
            CGImageDestinationAddImage(destination, image, (__bridge CFDictionaryRef)frameProperties);
            CGImageRelease(image);
        }
    }
    
    BOOL succeeded = CGImageDestinationFinalize(destination);
    CFRelease(destination);
    
    return succeeded;
}

@end
