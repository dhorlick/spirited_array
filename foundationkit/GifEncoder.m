//
//  GifEncoder.m
//  spiritedarray
//
//  Created by Dave Horlick on 4/21/13.
//  Copyleft 2013 River Porpoise Software
//

#import "GifEncoder.h"
#import "SACoreGraphicsConverter.h"
#import "SAViewHelper.h"
#import <ImageIO/ImageIO.h>

@implementation GifEncoder

-(BOOL) encode: (SpiritedArray*) designatedSpiritedArray FilePath: (NSString*)designatedFilePath
{
    return [self encodeAnimation:designatedSpiritedArray FilePath:designatedFilePath ImageForFrame:^CGImageRef(uint frame)
        {
            return [SACoreGraphicsConverter convertToCoreGraphicsImage:designatedSpiritedArray Frame:frame];
        }];
}

-(BOOL) encodeViewHelper: (SAViewHelper*) viewHelper BlurRadius: (float)blurRadius FilePath: (NSString*)designatedFilePath
{
    if ([viewHelper bounds].size.width < 1 || [viewHelper bounds].size.height < 1)
        return NO;
    
    return [self encodeAnimation:[viewHelper obtainSpiritedArray] FilePath:designatedFilePath ImageForFrame:^CGImageRef(uint frame)
        {
            return [viewHelper createImageOfFrame:frame BlurRadius:blurRadius];
        }];
}

/**
 * The animation supplies the frame count and delays. imageForFrameFn must return a retained image.
 */
-(BOOL) encodeAnimation: (SpiritedArray*) animation FilePath: (NSString*)designatedFilePath ImageForFrame: (CGImageRef (^)(uint frame))imageForFrameFn
{
    uint frames = [animation frames];
    
    CGImageDestinationRef destination = CGImageDestinationCreateWithURL(
            (__bridge CFURLRef)[NSURL fileURLWithPath:designatedFilePath],
            CFSTR("com.compuserve.gif"), frames, NULL);
    
    if (destination==NULL)
        return NO;
    
    for (uint frame=0U; frame<frames; frame++)
    {
        @autoreleasepool
        {
            CGImageRef image = imageForFrameFn(frame);
            
            if (image==NULL)
            {
                CFRelease(destination);
                return NO;
            }
            
            // GIF delays are in hundredths of a second, but ImageIO expects seconds.
            NSNumber* delayInSeconds = @([animation playbackDelayInCentisAfterFrame:frame] / 100.0);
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
