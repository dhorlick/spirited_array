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
 * Frames are encoded in the background. When that ends, or if it can't start, the completion handler is called on the
 * main queue, with nil to indicate success.
 */
-(void) encodeViewHelper:(SAViewHelper*)viewHelper BlurRadius:(uint)blurRadius Url:(NSURL*)url QuicktimeContainer:(BOOL)quicktimeContainer CompletionHandler:(void (^)(NSError* error))completionHandler;

@end
