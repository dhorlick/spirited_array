//
//  spiritedarrayTests.m
//  spiritedarrayTests
//
//  Created by Dave Horlick on 10/19/12.
//  Copyleft 2012 River Porpoise Software
//

#import "spiritedarrayTests.h"
#import "MemorizedSpiritedArray.h"
#import "UnUpSampler.h"
#import "SpiritedArray.h"
#import "OptimizedSpiritedArray.h"
#import "StreamedGifDecoder.h"
#import "GifEncoder.h"
#import "SAViewHelper.h"
#import "SAConcreteBounded.h"
#import "SATileDrawingStrategy.h"
#import <ImageIO/ImageIO.h>
#import "SpiritedArrayFactory.h"
#import "AppKitAwareSpiritedArrayFactory.h"

@implementation spiritedarrayTests

- (void)setUp
{
    [super setUp];
    
    // Set-up code here.
}

- (void)tearDown
{
    // Tear-down code here.
    
    [super tearDown];
}

- (void)testStuff
{
    // STFail(@"Unit tests are not implemented yet in spiritedarrayTests");
    MemorizedSpiritedArray* msa = [[MemorizedSpiritedArray alloc] initWith:1 Width:9 Height:6];
    
    SAColorType red;
    red.Red = 100;
    red.Green = 0;
    red.Blue = 0;
    
    SAColorType green;
    green.Red = 0;
    green.Green = 100;
    green.Blue = 0;
    
    SAColorType blue;
    green.Red = 0;
    green.Green = 0;
    green.Blue = 100;
    
    [msa writePixelColorAtFrame:0 X:0 Y:0 Color:red];
    [msa writePixelColorAtFrame:0 X:1 Y:0 Color:red];
    [msa writePixelColorAtFrame:0 X:2 Y:0 Color:red];
    [msa writePixelColorAtFrame:0 X:3 Y:0 Color:green];
    [msa writePixelColorAtFrame:0 X:4 Y:0 Color:green];
    [msa writePixelColorAtFrame:0 X:5 Y:0 Color:green];
    [msa writePixelColorAtFrame:0 X:6 Y:0 Color:blue];
    [msa writePixelColorAtFrame:0 X:7 Y:0 Color:blue];
    [msa writePixelColorAtFrame:0 X:8 Y:0 Color:blue];
    
    [msa writePixelColorAtFrame:0 X:0 Y:1 Color:red];
    [msa writePixelColorAtFrame:0 X:1 Y:1 Color:red];
    [msa writePixelColorAtFrame:0 X:2 Y:1 Color:red];
    [msa writePixelColorAtFrame:0 X:3 Y:1 Color:green];
    [msa writePixelColorAtFrame:0 X:4 Y:1 Color:green];
    [msa writePixelColorAtFrame:0 X:5 Y:1 Color:green];
    [msa writePixelColorAtFrame:0 X:6 Y:1 Color:blue];
    [msa writePixelColorAtFrame:0 X:7 Y:1 Color:blue];
    [msa writePixelColorAtFrame:0 X:8 Y:1 Color:blue];
    
    [msa writePixelColorAtFrame:0 X:0 Y:2 Color:red];
    [msa writePixelColorAtFrame:0 X:1 Y:2 Color:red];
    [msa writePixelColorAtFrame:0 X:2 Y:2 Color:red];
    [msa writePixelColorAtFrame:0 X:3 Y:2 Color:green];
    [msa writePixelColorAtFrame:0 X:4 Y:2 Color:green];
    [msa writePixelColorAtFrame:0 X:5 Y:2 Color:green];
    [msa writePixelColorAtFrame:0 X:6 Y:2 Color:blue];
    [msa writePixelColorAtFrame:0 X:7 Y:2 Color:blue];
    [msa writePixelColorAtFrame:0 X:8 Y:2 Color:blue];
    
    [msa writePixelColorAtFrame:0 X:0 Y:3 Color:green];
    [msa writePixelColorAtFrame:0 X:1 Y:3 Color:green];
    [msa writePixelColorAtFrame:0 X:2 Y:3 Color:green];
    [msa writePixelColorAtFrame:0 X:3 Y:3 Color:red];
    [msa writePixelColorAtFrame:0 X:4 Y:3 Color:red];
    [msa writePixelColorAtFrame:0 X:5 Y:3 Color:red];
    [msa writePixelColorAtFrame:0 X:6 Y:3 Color:blue];
    [msa writePixelColorAtFrame:0 X:7 Y:3 Color:blue];
    [msa writePixelColorAtFrame:0 X:8 Y:3 Color:blue];
    
    [msa writePixelColorAtFrame:0 X:0 Y:4 Color:green];
    [msa writePixelColorAtFrame:0 X:1 Y:4 Color:green];
    [msa writePixelColorAtFrame:0 X:2 Y:4 Color:green];
    [msa writePixelColorAtFrame:0 X:3 Y:4 Color:red];
    [msa writePixelColorAtFrame:0 X:4 Y:4 Color:red];
    [msa writePixelColorAtFrame:0 X:5 Y:4 Color:red];
    [msa writePixelColorAtFrame:0 X:6 Y:4 Color:blue];
    [msa writePixelColorAtFrame:0 X:7 Y:4 Color:blue];
    [msa writePixelColorAtFrame:0 X:8 Y:4 Color:blue];
    
    [msa writePixelColorAtFrame:0 X:0 Y:5 Color:green];
    [msa writePixelColorAtFrame:0 X:1 Y:5 Color:green];
    [msa writePixelColorAtFrame:0 X:2 Y:5 Color:green];
    [msa writePixelColorAtFrame:0 X:3 Y:5 Color:red];
    [msa writePixelColorAtFrame:0 X:4 Y:5 Color:red];
    [msa writePixelColorAtFrame:0 X:5 Y:5 Color:red];
    [msa writePixelColorAtFrame:0 X:6 Y:5 Color:blue];
    [msa writePixelColorAtFrame:0 X:7 Y:5 Color:blue];
    [msa writePixelColorAtFrame:0 X:8 Y:5 Color:blue];
    XCTAssertEqual(1U, [msa frames], @"msa reports incorrect number of frames.");
    [self makeSureArrayLooksRight: msa Red:red Green:green Blue:blue];
    [self makeSureArrayLooksRight: msa Red:red Green:green Blue:blue];
    
    UnUpSampler* uus = [[UnUpSampler alloc] initWith:msa TargetWidth:100 TargetHeight:100 TileWidth:1 TileHeight:1];
    XCTAssertEqual(UN_UP, [uus samplingType], @"wrong sampling type");
    SpiritedArray* content = [uus content];
    XCTAssertEqual(3U, [content width]);  // [NSString localizedStringWithFormat: @"wrong width %u", [content width]]
    XCTAssertEqual(2U, [content height]);  // [NSString localizedStringWithFormat: @"wrong height %u", [content height]]
    
    XCTAssertTrue(SAEqualColorTypes(red, [content pixelColorAtFrame:0 X:0 Y:0]));  // @"pixel #1 isn't red"
    XCTAssertTrue(SAEqualColorTypes(green, [content pixelColorAtFrame:0 X:1 Y:0]));  // @"pixel #2 isn't green"
    XCTAssertTrue(SAEqualColorTypes(blue, [content pixelColorAtFrame:0 X:2 Y:0]));  // @"pixel #3 isn't blue"
    
    SAColorType pixel = [content pixelColorAtFrame:0 X:0 Y:1];
	XCTAssertTrue(SAEqualColorTypes(green, pixel)); // @"pixel #4 isn't green, it's %@", SADescribeColorType(pixel)
    pixel = [content pixelColorAtFrame:0 X:1 Y:1];
    XCTAssertTrue(SAEqualColorTypes(red, pixel));  // @"pixel #5 isn't red, it's %@", SADescribeColorType(pixel)
    pixel = [content pixelColorAtFrame:0 X:2 Y:1];
    XCTAssertTrue(SAEqualColorTypes(blue, pixel));  // @"pixel #6 isn't blue, it's %@" SADescribeColorType(pixel)
    
    SpiritedArrayIterator* sai =[[SpiritedArrayIterator alloc] initWithSpiritedArray:content];
    XCTAssertEqual(1U, [sai frames]);
    XCTAssertEqual([sai width], [content width]);  // @"iterator and iterator source report different widths"
    XCTAssertEqual([sai height], [content height]);  // @"iterator and iterator source report different heights"
    XCTAssertTrue([sai arrayHasAnotherFrame]);  //  @"sai claims not to have any frames."
    
    uint x=0U,y=0U,frame=0U;
    
    while ([sai arrayHasAnotherFrame])
    {
        x = -1;
        y = -1;
        [sai nextFrame];
        
        while ([sai imageHasAnotherRow])
        {
            x = -1;
            [sai nextRow];
            
            while ([sai rowHasAnotherPixel])
            {
                [sai nextPixel];
                x++;
            }
            
            y++;
        }
        
        frame++;
    }
    
    XCTAssertEqual(y, [content height]-1, @"iterator iterated over all rows");
    XCTAssertEqual(x, [content width]-1, @"iterator iterated over all column");
    
    [sai close];
    
    OptimizedSpiritedArray* osa = [[OptimizedSpiritedArray alloc] initWith:msa];
    [self makeSureArrayLooksRight:osa Red:red Green:green Blue:blue];
    
    SAColorType filtered1 = filterPixel(red, red);
    XCTAssertTrue(SAEqualColorTypes(filtered1, red), @"Red filtered against Red != Red; it's %@", SADescribeColorType(filtered1));
    
    SAColorType white = {100, 100, 100};
    
    SAColorType filtered2 = filterPixel(white, red);
    XCTAssertTrue(SAEqualColorTypes(filtered2, red), @"White filtered against Red != Red; it's %@", SADescribeColorType(filtered2));
    
    SAColorType black = {0, 0, 0};
    
    SAColorType filtered3 = filterPixel(blue, red);
    XCTAssertTrue(SAEqualColorTypes(filtered3, black), @"Blue filtered against Red != Black; it's %@", SADescribeColorType(filtered3));
    
    SAColorType purple = {50, 0, 50};
    SAColorType darkRed = {50, 0, 0};
    
    SAColorType filtered4 = filterPixel(purple, red);
    XCTAssertTrue(SAEqualColorTypes(filtered4, darkRed), @"Purple filtered against Red != Dark Red; it's %@", SADescribeColorType(filtered4));
    
    /* SAColorType filtered5 = filterPixel(red, purple);
    XCTAssertTrue(SAEqualColorTypes(filtered5, purple), @"Red filtered against Purple != Purple; it's %@", SADescribeColorType(filtered5)); */
}

- (void)testGifExportOfMoreThan256ColorsKeepsFrameDelays
{
    MemorizedSpiritedArray* msa = [[MemorizedSpiritedArray alloc] initWith:3 Width:32 Height:32];
    uint delays[3] = {5U, 40U, 300U};
    
    for (uint frame=0U; frame<3U; frame++)
    {
        for (uint y=0U; y<32U; y++)
        {
            for (uint x=0U; x<32U; x++)
            {
                SAColorType color = {x*8U, y*8U, frame*100U};
                [msa writePixelColorAtFrame:frame X:x Y:y Color:color];
            }
        }
        
        [msa setDelayInCentisTo:delays[frame] AfterFrame:frame];
    }
    
    NSString* path = [self pathForTemporaryFileWithPrefix:@"export"];
    XCTAssertTrue([[GifEncoder new] encode:msa FilePath:path]);
    
    CGImageSourceRef source = CGImageSourceCreateWithURL((__bridge CFURLRef)[NSURL fileURLWithPath:path], NULL);
    XCTAssertTrue(source!=NULL);
    
    if (source==NULL)
        return;
    
    XCTAssertEqual((size_t)3, CGImageSourceGetCount(source));

    for (uint frame=0U; frame<3U; frame++)
    {
        NSDictionary* frameProperties = CFBridgingRelease(CGImageSourceCopyPropertiesAtIndex(source, frame, NULL));
        NSNumber* delay = frameProperties[(__bridge NSString*)kCGImagePropertyGIFDictionary][(__bridge NSString*)kCGImagePropertyGIFUnclampedDelayTime];
        XCTAssertEqualWithAccuracy(delays[frame] / 100.0, [delay doubleValue], 0.001);
    }

    CFRelease(source);
    [[NSFileManager defaultManager] removeItemAtPath:path error:nil];
}

- (void)testGifExportFramedAndBlurred
{
    MemorizedSpiritedArray* msa = [[MemorizedSpiritedArray alloc] initWith:2 Width:8 Height:8];
    
    for (uint frame=0U; frame<2U; frame++)
    {
        [msa fillWithColor:[SpiritedArray black]];
        [msa writePixelColorAtFrame:frame X:frame Y:0 Color:(SAColorType){255, 0, 0}];
        [msa setDelayInCentisTo:10U AfterFrame:frame];
    }
    
    NSString* sourcePath = [self pathForTemporaryFileWithPrefix:@"source"];
    sourcePath = [sourcePath stringByAppendingPathExtension:@"gif"];
    XCTAssertTrue([[GifEncoder new] encode:msa FilePath:sourcePath]);
    
    SAConcreteBounded* bounded = [[SAConcreteBounded alloc] initWith:NSMakeRect(0, 0, 321, 183)];
    SAViewHelper* viewHelper = [[SAViewHelper alloc] initWith:bounded Path:sourcePath];
    [viewHelper setTileDrawingStrategy:[SATileDrawingStrategy new]];
    
    NSString* path = [self pathForTemporaryFileWithPrefix:@"export"];
    XCTAssertTrue([[GifEncoder new] encodeViewHelper:viewHelper BlurRadius:3 FilePath:path]);
    
    CGImageSourceRef source = CGImageSourceCreateWithURL((__bridge CFURLRef)[NSURL fileURLWithPath:path], NULL);
    XCTAssertTrue(source!=NULL);
    
    if (source==NULL)
        return;
    
    XCTAssertEqual((size_t)2, CGImageSourceGetCount(source));
    
    NSDictionary* properties = CFBridgingRelease(CGImageSourceCopyPropertiesAtIndex(source, 0, NULL));
    XCTAssertEqual(321, [properties[(__bridge NSString*)kCGImagePropertyPixelWidth] intValue]);
    XCTAssertEqual(183, [properties[(__bridge NSString*)kCGImagePropertyPixelHeight] intValue]);
    
    CFRelease(source);
    [[NSFileManager defaultManager] removeItemAtPath:sourcePath error:nil];
    [[NSFileManager defaultManager] removeItemAtPath:path error:nil];
}

- (void)testStillGifWithoutGraphicsControlExtension
{
    NSMutableData* gif = [self gifDataWithScreenWidth:4 Height:4];
    [self appendImageTo:gif Left:0 Top:0 Width:4 Height:4 ColorIndex:1];
    NSString* path = [self writeGif:gif];

    // Memorizes the image, as happens when a small GIF is opened. Doing that asks for the delay.
    SpiritedArray* result = [[OptimizedSpiritedArray alloc] initWith:[SpiritedArrayFactory build:path]];
    XCTAssertEqual(1U, [result frames]);
    XCTAssertEqual(0U, [result delayInCentisAfterFrame:0]);
    XCTAssertTrue(SAEqualColorTypes([SpiritedArray white], [result pixelColorAtFrame:0 X:3 Y:3]));

    [[NSFileManager defaultManager] removeItemAtPath:path error:nil];
}

- (void)testInterlacedStillGifWithoutGraphicsControlExtension
{
    // Interlaced rows are stored out of order. For a height of 8, that's rows 0, 4, 2, 6, 1, 3, 5 and 7. These colors
    // make the top half of the picture black and the bottom half white.
    const uint8_t storedRowColors[] = {0, 1, 0, 1, 0, 0, 1, 1};
    const uint8_t* colors = storedRowColors; // blocks can't capture arrays

    NSMutableData* gif = [self gifDataWithScreenWidth:4 Height:8];
    NSUInteger imageStart = [gif length];
    [self appendImageTo:gif Left:0 Top:0 Width:4 Height:8 ColorIndexForRow:^uint8_t(uint row)
    {
        return colors[row];
    }];
    ((uint8_t*)[gif mutableBytes])[imageStart+9] |= 0x40; // the interlace flag, in the image descriptor
    NSString* path = [self writeGif:gif];

    SpiritedArray* result = [[OptimizedSpiritedArray alloc] initWith:[SpiritedArrayFactory build:path]];
    XCTAssertEqual(1U, [result frames]);
    XCTAssertEqual(0U, [result delayInCentisAfterFrame:0]);

    for (uint y=0U; y<8U; y++)
    {
        SAColorType expected = y<4U ? [SpiritedArray black] : [SpiritedArray white];
        XCTAssertTrue(SAEqualColorTypes(expected, [result pixelColorAtFrame:0 X:0 Y:y]), @"wrong color in row %u", y);
    }

    [[NSFileManager defaultManager] removeItemAtPath:path error:nil];
}

- (void)testStillGifCanBeOpenedAndSavedAsGif
{
    NSMutableData* gif = [self gifDataWithScreenWidth:4 Height:4];
    [self appendImageTo:gif Left:0 Top:0 Width:4 Height:4 ColorIndex:1];
    NSString* sourcePath = [self writeGif:gif];

    SAConcreteBounded* bounded = [[SAConcreteBounded alloc] initWith:NSMakeRect(0, 0, 40, 40)];
    SAViewHelper* viewHelper = [[SAViewHelper alloc] initWith:bounded Path:sourcePath];
    [viewHelper setTileDrawingStrategy:[SATileDrawingStrategy new]];

    NSString* path = [self pathForTemporaryFileWithPrefix:@"export"];
    XCTAssertTrue([[GifEncoder new] encodeViewHelper:viewHelper BlurRadius:0 FilePath:path]);

    CGImageSourceRef source = CGImageSourceCreateWithURL((__bridge CFURLRef)[NSURL fileURLWithPath:path], NULL);
    XCTAssertTrue(source!=NULL);

    if (source==NULL)
        return;

    XCTAssertEqual((size_t)1, CGImageSourceGetCount(source));

    NSDictionary* properties = CFBridgingRelease(CGImageSourceCopyPropertiesAtIndex(source, 0, NULL));
    XCTAssertEqual(40, [properties[(__bridge NSString*)kCGImagePropertyPixelWidth] intValue]);
    XCTAssertEqual(40, [properties[(__bridge NSString*)kCGImagePropertyPixelHeight] intValue]);

    CFRelease(source);
    [[NSFileManager defaultManager] removeItemAtPath:sourcePath error:nil];
    [[NSFileManager defaultManager] removeItemAtPath:path error:nil];
}

- (void)testGifFramesAreCountedEvenWithoutGraphicsControlExtensions
{
    NSMutableData* gif = [self gifDataWithScreenWidth:4 Height:4];
    [self appendImageTo:gif Left:0 Top:0 Width:4 Height:4 ColorIndex:1];
    [self appendGraphicsControlTo:gif DelayInCentis:25];
    [self appendImageTo:gif Left:0 Top:0 Width:4 Height:4 ColorIndex:0];
    [self appendImageTo:gif Left:0 Top:0 Width:4 Height:4 ColorIndex:1];
    NSString* path = [self writeGif:gif];

    SpiritedArray* decoder = [SpiritedArrayFactory build:path];
    XCTAssertEqual(3U, [decoder frames]);

    // A delay applies only to the image right after it.
    XCTAssertEqual(0U, [decoder delayInCentisAfterFrame:0]);
    XCTAssertEqual(25U, [decoder delayInCentisAfterFrame:1]);
    XCTAssertEqual(0U, [decoder delayInCentisAfterFrame:2]);

    SpiritedArray* result = [[OptimizedSpiritedArray alloc] initWith:decoder];
    XCTAssertTrue(SAEqualColorTypes([SpiritedArray white], [result pixelColorAtFrame:0 X:0 Y:0]));
    XCTAssertTrue(SAEqualColorTypes([SpiritedArray black], [result pixelColorAtFrame:1 X:0 Y:0]));
    XCTAssertTrue(SAEqualColorTypes([SpiritedArray white], [result pixelColorAtFrame:2 X:0 Y:0]));
    XCTAssertEqual(25U, [result delayInCentisAfterFrame:1]);

    [[NSFileManager defaultManager] removeItemAtPath:path error:nil];
}

- (void)testGifFramesThatDontFitOnTheScreenAreRejected
{
    uint16_t frames[][4] = { // left, top, width, height
        {0, 0, 4000, 2},
        {0, 0, 4, 3},
        {1, 0, 4, 2},
        {0, 1, 4, 2},
    };

    for (uint i=0U; i<4U; i++)
    {
        NSMutableData* gif = [self gifDataWithScreenWidth:4 Height:2];
        [self appendImageTo:gif Left:frames[i][0] Top:frames[i][1] Width:frames[i][2] Height:frames[i][3] ColorIndex:1];
        NSString* path = [self writeGif:gif];

        XCTAssertThrows([SpiritedArrayFactory build:path], @"frame #%u should have been rejected", i);

        [[NSFileManager defaultManager] removeItemAtPath:path error:nil];
    }
}

- (void)testReadingBackwardWithinAGifFrameBelowTheTopOfTheScreen
{
    NSMutableData* gif = [self gifDataWithScreenWidth:4 Height:6];
    [self appendImageTo:gif Left:0 Top:2 Width:4 Height:4 ColorIndexForRow:^uint8_t(uint row)
    {
        return row % 2U; // black and white stripes
    }];
    NSString* path = [self writeGif:gif];

    StreamedGifDecoder* decoder = (StreamedGifDecoder*)[SpiritedArrayFactory build:path];
    __block uint respools = 0U;
    [decoder setRespoolHandler:^()
    {
        respools++;
    }];

    // Screen row 4 is the image's row 2.
    XCTAssertTrue(SAEqualColorTypes([SpiritedArray black], [decoder pixelColorAtFrame:0 X:0 Y:4]));
    XCTAssertEqual(0U, respools);

    // Going back to the image's row 1 means starting over.
    XCTAssertTrue(SAEqualColorTypes([SpiritedArray white], [decoder pixelColorAtFrame:0 X:0 Y:3]));
    XCTAssertEqual(1U, respools);

    [decoder close];
    [[NSFileManager defaultManager] removeItemAtPath:path error:nil];
}

- (void)testReadingBackToAnEarlierGifFrameWithADifferentArea
{
    NSMutableData* gif = [self gifDataWithScreenWidth:4 Height:4];
    [self appendImageTo:gif Left:0 Top:0 Width:4 Height:4 ColorIndex:1]; // white, over the whole screen
    [self appendImageTo:gif Left:2 Top:2 Width:2 Height:2 ColorIndex:0]; // black, in the bottom right corner
    NSString* path = [self writeGif:gif];

    StreamedGifDecoder* decoder = (StreamedGifDecoder*)[SpiritedArrayFactory build:path];
    __block uint respools = 0U;
    [decoder setRespoolHandler:^()
    {
        respools++;
    }];

    XCTAssertTrue(SAEqualColorTypes([SpiritedArray black], [decoder pixelColorAtFrame:1 X:3 Y:3]));
    XCTAssertEqual(0U, respools);

    // The second frame doesn't cover this pixel, so checking against its area would give the wrong answer.
    XCTAssertTrue(SAEqualColorTypes([SpiritedArray white], [decoder pixelColorAtFrame:0 X:0 Y:0]));
    XCTAssertEqual(1U, respools);

    [decoder close];
    [[NSFileManager defaultManager] removeItemAtPath:path error:nil];
}

- (void)testGifWithoutAnyImagesIsRejected
{
    NSString* path = [self writeGif:[self gifDataWithScreenWidth:4 Height:4]];

    XCTAssertThrows([SpiritedArrayFactory build:path]);

    [[NSFileManager defaultManager] removeItemAtPath:path error:nil];
}

- (void)testZeroDelaysGetADefaultForPlaybackAndExport
{
    MemorizedSpiritedArray* msa = [[MemorizedSpiritedArray alloc] initWith:2 Width:4 Height:4];
    [msa fillWithColor:[SpiritedArray black]];
    [msa writePixelColorAtFrame:1 X:0 Y:0 Color:[SpiritedArray white]];
    [msa setDelayInCentisTo:0U AfterFrame:0U];
    [msa setDelayInCentisTo:25U AfterFrame:1U];

    XCTAssertEqual(0U, [msa delayInCentisAfterFrame:0], @"the recorded delay shouldn't change");
    XCTAssertEqual(10U, [msa playbackDelayInCentisAfterFrame:0]);
    XCTAssertEqual(25U, [msa playbackDelayInCentisAfterFrame:1]);
    XCTAssertEqual(17U, [msa averagePlaybackDelayInCentisBetweenFrames]);

    NSString* path = [self pathForTemporaryFileWithPrefix:@"export"];
    XCTAssertTrue([[GifEncoder new] encode:msa FilePath:path]);

    CGImageSourceRef source = CGImageSourceCreateWithURL((__bridge CFURLRef)[NSURL fileURLWithPath:path], NULL);
    XCTAssertTrue(source!=NULL);

    if (source==NULL)
        return;

    NSDictionary* frameProperties = CFBridgingRelease(CGImageSourceCopyPropertiesAtIndex(source, 0, NULL));
    NSNumber* delay = frameProperties[(__bridge NSString*)kCGImagePropertyGIFDictionary][(__bridge NSString*)kCGImagePropertyGIFUnclampedDelayTime];
    XCTAssertEqualWithAccuracy(0.1, [delay doubleValue], 0.001);

    CFRelease(source);
    [[NSFileManager defaultManager] removeItemAtPath:path error:nil];
}

/** The start of a GIF whose global color table is black, then white. */
- (NSMutableData*)gifDataWithScreenWidth:(uint16_t)width Height:(uint16_t)height
{
    NSMutableData* gif = [NSMutableData dataWithBytes:"GIF89a" length:6];
    [self appendShortTo:gif Value:width];
    [self appendShortTo:gif Value:height];
    const uint8_t rest[] = {0x80, 0, 0,   0, 0, 0,   255, 255, 255};
    [gif appendBytes:rest length:sizeof(rest)];
    return gif;
}

- (void)appendShortTo:(NSMutableData*)gif Value:(uint16_t)value
{
    const uint8_t bytes[] = {value & 0xFF, value >> 8}; // little-endian
    [gif appendBytes:bytes length:sizeof(bytes)];
}

- (void)appendGraphicsControlTo:(NSMutableData*)gif DelayInCentis:(uint8_t)delayInCentis
{
    const uint8_t bytes[] = {0x21, 0xF9, 4, 0, delayInCentis, 0, 0, 0};
    [gif appendBytes:bytes length:sizeof(bytes)];
}

/** Appends an image filled with one color. */
- (void)appendImageTo:(NSMutableData*)gif Left:(uint16_t)left Top:(uint16_t)top Width:(uint16_t)width Height:(uint16_t)height ColorIndex:(uint8_t)colorIndex
{
    [self appendImageTo:gif Left:left Top:top Width:width Height:height ColorIndexForRow:^uint8_t(uint row)
    {
        return colorIndex;
    }];
}

/** Appends an image in which each row is filled with one color. */
- (void)appendImageTo:(NSMutableData*)gif Left:(uint16_t)left Top:(uint16_t)top Width:(uint16_t)width Height:(uint16_t)height ColorIndexForRow:(uint8_t (^)(uint row))colorIndexForRow
{
    [gif appendBytes:"," length:1];
    [self appendShortTo:gif Value:left];
    [self appendShortTo:gif Value:top];
    [self appendShortTo:gif Value:width];
    [self appendShortTo:gif Value:height];
    const uint8_t flagsAndMinimumCodeSize[] = {0, 2};
    [gif appendBytes:flagsAndMinimumCodeSize length:sizeof(flagsAndMinimumCodeSize)];

    // Uncompressed LZW: a clear code before every pixel keeps all codes 3 bits wide.
    NSMutableData* packed = [NSMutableData data];
    __block uint32_t buffer = 0U;
    __block uint bits = 0U;

    void (^appendCode)(uint) = ^(uint code)
    {
        buffer |= code << bits;

        for (bits += 3U; bits >= 8U; bits -= 8U)
        {
            uint8_t byte = buffer & 0xFF;
            [packed appendBytes:&byte length:1];
            buffer >>= 8;
        }
    };

    for (uint32_t i=0U; i<(uint32_t)width*height; i++)
    {
        appendCode(4U); // clear
        appendCode(colorIndexForRow(i / width));
    }

    appendCode(5U); // end of information

    if (bits>0U)
    {
        uint8_t byte = buffer & 0xFF;
        [packed appendBytes:&byte length:1];
    }

    for (NSUInteger offset=0; offset<[packed length]; offset+=255)
    {
        uint8_t blockLength = (uint8_t)MIN((NSUInteger)255, [packed length]-offset);
        [gif appendBytes:&blockLength length:1];
        [gif appendBytes:(const uint8_t*)[packed bytes]+offset length:blockLength];
    }

    [gif appendBytes:"" length:1]; // block terminator
}

/** Adds the trailer and saves to a temporary file, which the caller should remove. */
- (NSString*)writeGif:(NSMutableData*)gif
{
    [gif appendBytes:";" length:1];
    NSString* path = [[self pathForTemporaryFileWithPrefix:@"handmade"] stringByAppendingPathExtension:@"gif"];
    XCTAssertTrue([gif writeToFile:path atomically:YES]);
    return path;
}

-(void) dontTestGif
{
    StreamedGifDecoder *spiritedArrayFromFile = (StreamedGifDecoder*) [SpiritedArrayFactory build:@"spiritedarrayTests2/nyan.gif"];  // TODO unbreak this resource
    
    [spiritedArrayFromFile setRespoolHandler: ^()
    {
        XCTFail(@"respooled, but shouldn't have");
    }];
    
    SpiritedArray* result = [[OptimizedSpiritedArray alloc] initWith:spiritedArrayFromFile];
    XCTAssertEqual([result frames], 6U, @"nyan.gif has wrong number of frames: %u", [result frames]);
    XCTAssertEqual([result width], 258U, @"nyan.gif has wrong width: %u", [result width]);
    XCTAssertEqual([result height], 181U, @"nyan.gif has wrong height: %u", [result height]);
    
    GifEncoder* encoder = [GifEncoder new];
    [encoder encode:result FilePath:[self pathForTemporaryFileWithPrefix:@"lalala"]];
}

-(void) dontTestPng
{
    SpiritedArray *spiritedArrayFromFile = [AppKitAwareSpiritedArrayFactory build:@"spiritedarrayTests2/nyan_frame_1.png"];  // TODO unbreak this resource
    
    XCTAssertEqual([spiritedArrayFromFile frames], 1U, @"nyan_frame_1 has wrong number of frames: %u", [spiritedArrayFromFile frames]);
    XCTAssertEqual([spiritedArrayFromFile width], 258U, @"nyan_frame_1 has wrong width: %u", [spiritedArrayFromFile width]);
    XCTAssertEqual([spiritedArrayFromFile height], 181U, @"nyan_frame_1 has wrong height: %u", [spiritedArrayFromFile height]);
    
    SpiritedArray* result = [[OptimizedSpiritedArray alloc] initWith:spiritedArrayFromFile];
    XCTAssertEqual([result frames], 1U, @"optimized view of nyan_frame_1 has wrong number of frames: %u", [result frames]);
    XCTAssertEqual([result width], 258U, @"optimized view of nyan_frame_1 has wrong width: %u", [result width]);
    XCTAssertEqual([result height], 181U, @"optimized view of nyan_frame_1 has wrong height: %u", [result height]);
    
    @try {
        [AppKitAwareSpiritedArrayFactory build:@"spiritedarrayTests/i_dont_exist.png"];
        XCTFail(@"Attempt to open nonexistent PNG file didn't result in an exception.");
    }
    @catch (NSException * e) {
        // good
    }
}

-(void) makeSureArrayLooksRight: (SpiritedArray*)spiritedArray Red:(SAColorType)red Green:(SAColorType)green Blue:(SAColorType) blue
{
    SpiritedArrayIterator* sai2 =[[SpiritedArrayIterator alloc] initWithSpiritedArray:spiritedArray];
    [sai2 nextFrame];
    [sai2 nextRow];
    
    [self assertNextPixelColor:@"Test 1" SpiritedArrayIterator:sai2 Color:red];
    [self assertNextPixelColor:@"Test 2" SpiritedArrayIterator:sai2 Color:red];
    [self assertNextPixelColor:@"Test 3" SpiritedArrayIterator:sai2 Color:red];
    [self assertNextPixelColor:@"Test 4" SpiritedArrayIterator:sai2 Color:green];
    [self assertNextPixelColor:@"Test 5" SpiritedArrayIterator:sai2 Color:green];
    [self assertNextPixelColor:@"Test 6" SpiritedArrayIterator:sai2 Color:green];
    [self assertNextPixelColor:@"Test 7" SpiritedArrayIterator:sai2 Color:blue];
    [self assertNextPixelColor:@"Test 8" SpiritedArrayIterator:sai2 Color:blue];
    [self assertNextPixelColor:@"Test 9" SpiritedArrayIterator:sai2 Color:blue];
    [sai2 nextRow];
    [self assertNextPixelColor:@"Test 10" SpiritedArrayIterator:sai2 Color:red];
    
    [sai2 close];
}

-(void) assertNextPixelColor:(NSString*)message SpiritedArrayIterator:(SpiritedArrayIterator*)sai Color:(SAColorType) color
{
    SAColorType result = [sai nextPixel];
    XCTAssertTrue(SAEqualColorTypes(result, color), @"%@: %@ != %@", message, SADescribeColorType(color), SADescribeColorType(result));
}

- (NSString *)pathForTemporaryFileWithPrefix:(NSString *)prefix
{
    NSString *  result;
    CFUUIDRef   uuid;
    CFStringRef uuidStr;
    
    uuid = CFUUIDCreate(NULL);
    assert(uuid != NULL);
    
    uuidStr = CFUUIDCreateString(NULL, uuid);
    assert(uuidStr != NULL);
    
    result = [NSTemporaryDirectory() stringByAppendingPathComponent:[NSString stringWithFormat:@"%@-%@", prefix, uuidStr]];
    assert(result != nil);
    
    CFRelease(uuidStr);
    CFRelease(uuid);
    
    return result;
}

@end
