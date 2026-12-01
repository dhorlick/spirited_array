//
//  SAH264AvEncoder.h
//  spiritedarray
//
//  Created by Dave Horlick on 9/18/13.
//  Copyleft 2013 River Porpoise Software
//

#import <Foundation/Foundation.h>
#import "SAViewHelper.h"

@interface SAH264AvEncoder : NSObject
{
}

/**
 * The view helper's bounds supply the video dimensions, which should be even.
 *
 * Frames are encoded in the background. After each one, the progress handler is called with the fraction of frames
 * encoded so far. The file isn't ready until the completion handler is called, with nil to indicate success. That also
 * happens if encoding can't start. Both handlers are called on the main queue.
 */
-(void) encodeViewHelper:(SAViewHelper*)viewHelper BlurRadius:(uint)blurRadius Url:(NSURL*)url QuicktimeContainer:(BOOL)quicktimeContainer ProgressHandler:(void (^)(double fraction))progressHandler CompletionHandler:(void (^)(NSError* error))completionHandler;

@end
