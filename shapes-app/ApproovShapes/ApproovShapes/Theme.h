// MIT License
//
// Copyright (c) 2016-present, Approov Ltd.
//
// Permission is hereby granted, free of charge, to any person obtaining a copy of this software and associated documentation files
// (the "Software"), to deal in the Software without restriction, including without limitation the rights to use, copy, modify, merge,
// publish, distribute, sublicense, and/or sell copies of the Software, and to permit persons to whom the Software is furnished to do so,
// subject to the following conditions:
//
// The above copyright notice and this permission notice shall be included in all copies or substantial portions of the Software.
//
// THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF
// MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR
// ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH
// THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.


// The colours, type and sizes of the Shapes screen. Colours are the colour sets in Assets.xcassets/Colors, each with
// a light and a dark value.

#import <UIKit/UIKit.h>
#import "ShapesClient.h"

NS_ASSUME_NONNULL_BEGIN

// Space and size, in points
static const CGFloat ThemeSpace1 = 4;
static const CGFloat ThemeSpace2 = 8;
static const CGFloat ThemeSpace3 = 12;
static const CGFloat ThemeSpace4 = 16;
static const CGFloat ThemeSpace5 = 20;
static const CGFloat ThemeSpace6 = 24;
static const CGFloat ThemeRadiusSmall = 6;
static const CGFloat ThemeRadiusMedium = 12;
static const CGFloat ThemeRadiusLarge = 16;
static const CGFloat ThemeButtonHeight = 52;
static const CGFloat ThemeStageSize = 168;
static const CGFloat ThemeStageMinSize = 88;
static const CGFloat ThemeColumnWidth = 480;

@interface Theme : NSObject

// Colours
@property (class, nonatomic, readonly) UIColor *canvas;
@property (class, nonatomic, readonly) UIColor *surface;
@property (class, nonatomic, readonly) UIColor *surfaceSunken;
@property (class, nonatomic, readonly) UIColor *line;
@property (class, nonatomic, readonly) UIColor *lineStrong;
@property (class, nonatomic, readonly) UIColor *ink;
@property (class, nonatomic, readonly) UIColor *inkMuted;
@property (class, nonatomic, readonly) UIColor *inkFaint;
@property (class, nonatomic, readonly) UIColor *stageOutline;
@property (class, nonatomic, readonly) UIColor *markOK;
@property (class, nonatomic, readonly) UIColor *markError;
@property (class, nonatomic, readonly) UIColor *markNetwork;
@property (class, nonatomic, readonly) UIColor *onStatus;
@property (class, nonatomic, readonly) UIColor *actionPrimary;
@property (class, nonatomic, readonly) UIColor *onActionPrimary;
+ (UIColor *)colorForShape:(ShapesStage)stage;
+ (UIColor *)colorForTone:(ShapesTone)tone;

// A layer colour resolved for a light or dark appearance. It is retained and autoreleased, so it outlives the
// resolved UIColor. Layers do not follow the appearance by themselves: set it again in traitCollectionDidChange:.
+ (CGColorRef)cgColor:(UIColor *)color traits:(UITraitCollection *)traits CF_RETURNS_NOT_RETAINED;

// Type: the system font, scaled with the user's text size
@property (class, nonatomic, readonly) UIFont *titleFont;
@property (class, nonatomic, readonly) UIFont *subtitleFont;
@property (class, nonatomic, readonly) UIFont *cardTitleFont;
@property (class, nonatomic, readonly) UIFont *bodyFont;
@property (class, nonatomic, readonly) UIFont *captionFont;
@property (class, nonatomic, readonly) UIFont *captionStrongFont;
@property (class, nonatomic, readonly) UIFont *buttonFont;
@property (class, nonatomic, readonly) UIFont *codeFont;
@property (class, nonatomic, readonly) UIFont *pillFont;
@property (class, nonatomic, readonly) UIFont *pathFont;

// A label that follows the user's text size. lines 0 wraps.
+ (UILabel *)labelWithFont:(UIFont *)font color:(UIColor *)color lines:(NSInteger)lines;

// Whether animations should be reduced
@property (class, nonatomic, readonly) BOOL reduceMotion;

@end

NS_ASSUME_NONNULL_END
