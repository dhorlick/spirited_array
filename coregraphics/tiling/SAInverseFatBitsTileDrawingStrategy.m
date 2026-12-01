//
//  SAInverseFatBitsTileDrawingStrategy.m
//  spiritedarray
//
//  Created by Dave Horlick on 12/1/26.
//  Copyleft 2026 River Porpoise Software
//

#import "SAInverseFatBitsTileDrawingStrategy.h"

@implementation SAInverseFatBitsTileDrawingStrategy

-(SAColorType) paperColor
{
    return [super inkColor];
}

-(SAColorType) inkColor
{
    return [super paperColor];
}

@end
