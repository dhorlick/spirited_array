//
//  AppKitAwareSpirtedArrayFactory.m
//  spiritedarray
//
//  Created by Dave Horlick on 8/27/13.
//  Copyleft 2013 River Porpoise Software
//

#import "AppKitAwareSpiritedArrayFactory.h"
#import "MemorizedSpiritedArray.h"

@implementation AppKitAwareSpiritedArrayFactory

/**
 * PNG's come in many pixel formats (indexed, grayscale, RGB, RGBA, 16 bits per channel, etc.), so rather
 * than interpreting the encoded bytes ourselves, we let Core Graphics draw the image into a bitmap with a
 * layout that we choose. Transparent areas end up composited over black.
 */
+(SpiritedArray *) buildFromStillImage:(NSString *)imageFileName
{
    // Not +imageRepWithContentsOfFile:, which is inherited from NSImageRep and typed as one, so it lacks -CGImage.
    NSBitmapImageRep* imageRep = [NSBitmapImageRep imageRepWithData:[NSData dataWithContentsOfFile:imageFileName]];
    CGImageRef cgImage = [imageRep CGImage];
    if (cgImage == NULL)
    {
        @throw [NSException exceptionWithName:@"Can't open image file" reason:[NSString stringWithFormat:@"Attempt to open %@ failed.", imageFileName] userInfo: nil];
    }

    // These are dimensions in pixels. -[NSImage size] is in points, which differ for images that aren't 72 DPI.
    size_t width = CGImageGetWidth(cgImage);
    size_t height = CGImageGetHeight(cgImage);
    size_t bytesPerRow = 4 * width;

    NSMutableData* bitmapData = [NSMutableData dataWithLength:bytesPerRow * height]; // zero-filled, i.e. black
    CGColorSpaceRef colorSpace = CGColorSpaceCreateDeviceRGB();
    CGContextRef context = CGBitmapContextCreate([bitmapData mutableBytes], width, height, 8, bytesPerRow, colorSpace,
                                                 (CGBitmapInfo)kCGImageAlphaPremultipliedLast | kCGBitmapByteOrder32Big);
    CGColorSpaceRelease(colorSpace);

    if (context == NULL)
    {
        @throw [NSException exceptionWithName:NSInternalInconsistencyException reason:[NSString stringWithFormat:@"Couldn't create a bitmap context for %@", imageFileName] userInfo: nil];
    }

    CGContextDrawImage(context, CGRectMake(0, 0, width, height), cgImage);
    CGContextRelease(context);

    MemorizedSpiritedArray* result = [[MemorizedSpiritedArray alloc] initWith:1U Width:(uint)width Height:(uint)height];
    const UInt8* bytes = [bitmapData bytes];

    for (uint y=0U; y<height; y++)
    {
        for (uint x=0U; x<width; x++)
        {
            const UInt8* rgba = bytes + y*bytesPerRow + 4*x;
            SAColorType color = { .Red = rgba[0], .Green = rgba[1], .Blue = rgba[2] };
            [result writePixelColorAtFrame:0U X:x Y:y Color:color];
        }
    }

    [result setDelayInCentisTo:10U AfterFrame:0U];

    return result;
}

+(SpiritedArray *) build:(NSString *)imageFileName
{
	// NSLog(@"imageFileName = %@", imageFileName);
	NSString* extension = [SpiritedArrayFactory fileExtension: imageFileName];
	// NSLog(@"extension = %@", extension);
    // CGColorSpaceRef colorSpace = CGColorSpaceCreateDeviceRGB();
	
	if ([extension caseInsensitiveCompare: @"png"]==0)
	{
        return [AppKitAwareSpiritedArrayFactory buildFromStillImage:imageFileName];
	}
	else
	{
		return [[AppKitAwareSpiritedArrayFactory superclass] build:imageFileName];
	}
}


@end
