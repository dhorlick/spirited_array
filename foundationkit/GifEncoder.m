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
            
            // ImageIO takes care of reducing colors to fit within GIF's limit of 256.
            CGImageDestinationAddImage(destination, image, NULL);
            CGImageRelease(image);
        }
    }
    
    BOOL succeeded = CGImageDestinationFinalize(destination);
    CFRelease(destination);
    
    return succeeded;
}

@end
