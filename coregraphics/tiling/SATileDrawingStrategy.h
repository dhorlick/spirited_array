//
//  SATileDrawingStrategy.h
//  spiritedarray
//
//  Created by Dave Horlick on 3/17/13.
//  Copyleft 2013 River Porpoise Software
//

#import <Foundation/Foundation.h>
#import "SpiritedArray.h"

/**
 * Strategies keep track of a tile size, which drawing code changes as needed. So that doing so on one thread can't
 * affect drawing on another, make a copy for anything that draws concurrently, such as an export.
 *
 * A subclass whose initializer takes parameters, or that gains other settings, needs to extend copyWithZone:.
 */
@interface SATileDrawingStrategy : NSObject <NSCopying>
{
    uint metapixelWidthInPixels;
    uint metapixelHeightInPixels;
}

-(uint) metapixelWidthInPixels;
-(uint) metapixelHeightInPixels;

-(void) setMetapixelWidthInPixels: (uint)designatedMetapixelWidthInPixels;
-(void) setMetapixelHeightInPixels: (uint)designatedMetapixelHeightInPixels;

/**
 * x and y are in the coordinate from of the input image, NOT the output image or view.
 */
-(void) drawX:(uint)x Y: (uint)y Color: (SAColorType) color Context:(CGContextRef)context Height:(uint)height;

-(SAColorType) backgroundColor;
-(void) adoptMetapixelSizeOf:(SATileDrawingStrategy*)other;
+(void) setFillColorTo: (SAColorType) color OnContext: (CGContextRef) context;

@end
