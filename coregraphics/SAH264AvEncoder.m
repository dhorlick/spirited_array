//
//  SAH264AvEncoder.m
//  spiritedarray
//
//  Created by Dave Horlick on 9/18/13.
//  Copyleft 2013 River Porpoise Software
//

#import "SAH264AvEncoder.h"
#import <AVFoundation/AVFoundation.h>

@interface SAH264AvEncoder ()

+(CVPixelBufferRef) createPixelBufferOfFrame:(uint)frame ViewHelper:(SAViewHelper*)viewHelper BlurRadius:(uint)blurRadius Size:(CGSize)size ColorSpace:(CGColorSpaceRef)colorSpace Options:(NSDictionary*)options CF_RETURNS_RETAINED;
+(NSError*) errorWithDescription:(NSString*)description;
+(NSError*) errorFromWriter:(AVAssetWriter*)videoWriter;

@end

@implementation SAH264AvEncoder

-(void) encodeViewHelper:(SAViewHelper*)h264ViewHelper BlurRadius:(uint)blurRadius Url:(NSURL*)url QuicktimeContainer:(BOOL)quicktimeContainer ProgressHandler:(void (^)(double fraction))progressHandler CompletionHandler:(void (^)(NSError* error))completionHandler
{
    void (^report)(NSError*) = ^(NSError* failure)
    {
        if (failure!=nil)
            NSLog(@"Video export failed: %@", failure);
        
        dispatch_async(dispatch_get_main_queue(), ^{
            completionHandler(failure);
        });
    };
    
    CGSize frameSize = {[h264ViewHelper bounds].size.width, [h264ViewHelper bounds].size.height};
    
    // Check this before removing any existing file.
    if (frameSize.width < 1 || frameSize.height < 1)
    {
        report([SAH264AvEncoder errorWithDescription:@"The video width and height must be greater than zero."]);
        return;
    }
    
    NSError *error = nil;
    
	NSFileManager *fileManager = [NSFileManager defaultManager];
	if ([fileManager fileExistsAtPath:url.path] && ![fileManager removeItemAtURL:url error:&error]) {
		report(error);
		return;
	}
	
	// borrowed liberally from http://stackoverflow.com/questions/3741323/how-do-i-export-uiimage-array-as-a-movie/3742212#3742212 and http://www.codegod.com/AVAssetWriterInputPixelBufferAdaptor-use-to-append-QID1296437.aspx :
    
    NSString* outputFileType = nil;
    if (quicktimeContainer)
        outputFileType = AVFileTypeQuickTimeMovie;
    else
        outputFileType = AVFileTypeMPEG4;
    
    AVAssetWriter *videoWriter = [[AVAssetWriter alloc] initWithURL: url fileType:outputFileType error:&error];
    if (videoWriter==nil)
    {
        report(error!=nil ? error : [SAH264AvEncoder errorWithDescription:@"Couldn't create the video writer."]);
        return;
    }
    if (!quicktimeContainer)
        videoWriter.shouldOptimizeForNetworkUse = YES;
    
    NSDictionary *videoSettings = [NSDictionary dictionaryWithObjectsAndKeys:
								   AVVideoCodecTypeH264, AVVideoCodecKey,
                                   [NSNumber numberWithInt:frameSize.width], AVVideoWidthKey,
                                   [NSNumber numberWithInt:frameSize.height], AVVideoHeightKey,
                                   nil];
    AVAssetWriterInput* writerInput = [AVAssetWriterInput
                                       assetWriterInputWithMediaType:AVMediaTypeVideo
                                       outputSettings:videoSettings];
    
    if (writerInput==nil || ![videoWriter canAddInput:writerInput])
    {
        report([SAH264AvEncoder errorWithDescription:@"The video writer rejected the video settings."]);
        return;
    }
    [videoWriter addInput:writerInput];
    
    NSDictionary *options = [NSDictionary dictionaryWithObjectsAndKeys:
                             [NSNumber numberWithBool:YES], kCVPixelBufferCGBitmapContextCompatibilityKey,
                             [NSNumber numberWithInt:kCVPixelFormatType_32ARGB], kCVPixelBufferPixelFormatTypeKey, nil];
    
    AVAssetWriterInputPixelBufferAdaptor* adaptor = [AVAssetWriterInputPixelBufferAdaptor assetWriterInputPixelBufferAdaptorWithAssetWriterInput:writerInput sourcePixelBufferAttributes:options];
    
    if (![videoWriter startWriting])
    {
        report([SAH264AvEncoder errorFromWriter:videoWriter]);
        return;
    }
    [videoWriter startSessionAtSourceTime:kCMTimeZero];
    
    CGColorSpaceRef colorSpace = CGColorSpaceCreateDeviceRGB();
    
    __block int time = 0;
    __block uint frame = 0U;
    __block BOOL done = NO;
    
    dispatch_queue_t assetWriterQueue = dispatch_queue_create("AssetWriterQueue", DISPATCH_QUEUE_SERIAL); // thanks, http://stackoverflow.com/questions/14121511/avassetwriter-sometimes-fails-with-status-avassetwriterstatusfailed-seems-rando
    
    [writerInput requestMediaDataWhenReadyOnQueue:assetWriterQueue usingBlock:^(void)
        {
            // NSLog(@"    again, width=%f, height=%f", [h264ViewHelper bounds].size.width, [h264ViewHelper bounds].size.height);
            
            if (done)
                return;
            
            // Not [h264ViewHelper content], which is nil until the grid has been sampled at the current tile size.
            SpiritedArray* animation = [h264ViewHelper obtainSpiritedArray];
            uint frames = [animation frames];
            NSError* failure = nil;
            if (frames==0)
                failure = [SAH264AvEncoder errorWithDescription:@"There are no frames to export."];
            
            while (failure==nil && frame<frames && [writerInput isReadyForMoreMediaData])
            {
                // NSLog(@"encoding frame #%d", frame);
                @autoreleasepool
                {
                    CVPixelBufferRef pxbuffer = [SAH264AvEncoder createPixelBufferOfFrame:frame ViewHelper:h264ViewHelper BlurRadius:blurRadius Size:frameSize ColorSpace:colorSpace Options:options];
                    
                    if (pxbuffer==NULL)
                    {
                        failure = [SAH264AvEncoder errorWithDescription:[NSString stringWithFormat:@"Couldn't draw video frame %u.", frame]];
                    }
                    else
                    {
                        if ([adaptor appendPixelBuffer:pxbuffer withPresentationTime:CMTimeMake(time, 100)])
                        {
                            time += [animation playbackDelayInCentisAfterFrame:frame];
                            frame++;
                            
                            double fraction = (double)frame / (double)frames;
                            dispatch_async(dispatch_get_main_queue(), ^{
                                progressHandler(fraction);
                            });
                        }
                        else
                        {
                            failure = [SAH264AvEncoder errorFromWriter:videoWriter];
                        }
                        
                        // The adaptor holds its own reference for as long as it needs one.
                        CVPixelBufferRelease(pxbuffer);
                    }
                }
            }
            
            if (failure==nil && videoWriter.status==AVAssetWriterStatusFailed)
                failure = [SAH264AvEncoder errorFromWriter:videoWriter];
            
            if (failure!=nil)
            {
                done = YES;
                if (videoWriter.status==AVAssetWriterStatusWriting)
                    [writerInput markAsFinished];
                [videoWriter cancelWriting];
                CGColorSpaceRelease(colorSpace);
                report(failure);
            }
            else if (frame>=frames)
            {
                // NSLog(@"our work is done here.");
                done = YES;
                [writerInput markAsFinished];
                [videoWriter endSessionAtSourceTime:CMTimeMake(time,100)];
                CGColorSpaceRelease(colorSpace);
                [videoWriter finishWritingWithCompletionHandler:^{
                    report(videoWriter.status==AVAssetWriterStatusCompleted ? nil : [SAH264AvEncoder errorFromWriter:videoWriter]);
                }];
            }
        }
    ];
}

/** Returns NULL if the frame can't be drawn. Otherwise, the caller must release the result. */
+(CVPixelBufferRef) createPixelBufferOfFrame:(uint)frame ViewHelper:(SAViewHelper*)viewHelper BlurRadius:(uint)blurRadius Size:(CGSize)size ColorSpace:(CGColorSpaceRef)colorSpace Options:(NSDictionary*)options CF_RETURNS_RETAINED
{
    CVPixelBufferRef pxbuffer = NULL;
    CVReturn status = CVPixelBufferCreate(kCFAllocatorDefault, size.width, size.height, kCVPixelFormatType_32ARGB,
                                          (__bridge CFDictionaryRef) options,
                                          &pxbuffer); // Note that kCVPixelFormatType_32RGBA, which we use elsewhere, is not supported
    if (status!=kCVReturnSuccess || pxbuffer==NULL)
        return NULL;
    
    CVPixelBufferLockBaseAddress(pxbuffer, 0);
    
    // Core Video may pad each row, so ask for the row length instead of assuming it.
    CGContextRef context = CGBitmapContextCreate(CVPixelBufferGetBaseAddress(pxbuffer), size.width, size.height, 8, CVPixelBufferGetBytesPerRow(pxbuffer), colorSpace, kCGImageAlphaNoneSkipFirst);
    CGImageRef image = context==NULL ? NULL : [viewHelper createImageOfFrame:frame BlurRadius:blurRadius];
    BOOL drawn = image!=NULL;
    
    if (drawn)
        CGContextDrawImage(context, CGRectMake(0, 0, size.width, size.height), image);
    
    CGImageRelease(image);
    CGContextRelease(context);
    CVPixelBufferUnlockBaseAddress(pxbuffer, 0);
    
    if (!drawn)
    {
        CVPixelBufferRelease(pxbuffer);
        return NULL;
    }
    
    return pxbuffer;
}

+(NSError*) errorWithDescription:(NSString*)description
{
    return [NSError errorWithDomain:@"SAH264AvEncoderErrorDomain" code:1 userInfo:@{NSLocalizedDescriptionKey: description}];
}

+(NSError*) errorFromWriter:(AVAssetWriter*)videoWriter
{
    if (videoWriter.error!=nil)
        return videoWriter.error;
    
    return [SAH264AvEncoder errorWithDescription:@"The video writer failed without giving a reason."];
}

@end
