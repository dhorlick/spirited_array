//
//  SAMacroblockedBounded.h
//  spiritedarray
//
//  Created by Dave Horlick on 9/22/13.
//  Copyleft 2013 River Porpoise Software
//

#import <Foundation/Foundation.h>

/**
 * Wraps another object that has bounds, and reports that size rounded up to the next multiple of a block size you
 * choose. The width and height each have their own block size.
 *
 * With 8×8 blocks:
 *
 *      Wrapped size    Reported size
 *      853 × 480       856 × 480
 *      1920 × 1080     1920 × 1080
 *      641 × 363       648 × 368
 *
 * - Rounding: it never shrinks a size, and it leaves exact multiples alone.
 * - Origin: bounds always starts at (0, 0), whatever the wrapped object's origin is.
 * - Live values: it recalculates on every call, so changes to the wrapped object's size show up.
 * - Frame: this is passed through without rounding.
 *
 * It only changes the reported size and doesn't draw or pad anything itself. Whatever draws at that size has to fill
 * the extra space. SAViewHelper centers the tiles within it and, when a tiling style is set, fills the rest with that
 * style's background color.
 *
 * The name comes from the macroblocks that H.264 uses to compress video. These are normally 16×16 pixels, although
 * this project uses 8. H.264 can crop away any extra encoded area, so video dimensions don't have to be multiples of
 * either number. 1080 isn't a multiple of 16, for example.
 *
 * Block sizes by use:
 *
 *      Calculating "more-or-less window size"      8
 *      MP4 and QuickTime at other sizes            8
 *      MP4 and QuickTime trimmed to content        2, to get even dimensions
 *      GIF                                         1, so nothing changes for whole-number sizes
 */
@interface SAMacroblockedBounded : NSObject
{
    uint macroblockWidth;
    uint macroblockHeight;
}

@property id bounded;

-(id)initWithBounded:(NSObject*) designatedBounded AndMacroblockOfWidth:(uint)designatedMacroblockWidth AndHeight:(uint)designatedMacroblockHeight;
-(NSRect)bounds;
-(NSRect)frame;
+(NSRect)makeRectWithWidth:(int) width Height:(int) height;

@end
