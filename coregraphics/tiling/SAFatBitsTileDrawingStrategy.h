//
//  SAFatBitsTileDrawingStrategy.h
//  spiritedarray
//
//  Created by Dave Horlick on 3/18/13.
//  Copyleft 2013 River Porpoise Software
//

#import <Foundation/Foundation.h>
#import "SATileDrawingStrategy.h"

@interface SAFatBitsTileDrawingStrategy : SATileDrawingStrategy
{
    uint metapixelWidthInPixelsMinusAnyTrim;
    uint metapixelHeightInPixelsMinusAnyTrim;
}

/**
 * The color of unfilled bits and of the grid between bits.
 */
-(SAColorType) paperColor;

/**
 * The color of filled bits.
 */
-(SAColorType) inkColor;

@end
