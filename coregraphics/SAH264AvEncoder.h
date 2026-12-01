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
 */
-(void) encodeViewHelper:(SAViewHelper*)viewHelper BlurRadius:(uint)blurRadius Url:(NSURL*)url QuicktimeContainer:(BOOL)quicktimeContainer;

@end
