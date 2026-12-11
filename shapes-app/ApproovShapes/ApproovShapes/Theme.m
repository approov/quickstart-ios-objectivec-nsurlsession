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


#import "Theme.h"

static UIColor *NamedColor(NSString *name) {
    return [UIColor colorNamed:name] ?: UIColor.systemPinkColor;
}

// System font that scales with the user's text size
static UIFont *ScaledFont(CGFloat size, UIFontWeight weight, UIFontTextStyle style) {
    return [[UIFontMetrics metricsForTextStyle:style] scaledFontForFont:[UIFont systemFontOfSize:size weight:weight]];
}

// Monospaced system font that scales with the user's text size
static UIFont *ScaledMono(CGFloat size, UIFontWeight weight) {
    return [[UIFontMetrics metricsForTextStyle:UIFontTextStyleFootnote]
            scaledFontForFont:[UIFont monospacedSystemFontOfSize:size weight:weight]];
}

@implementation Theme

+ (UIColor *)canvas { return NamedColor(@"canvas"); }
+ (UIColor *)surface { return NamedColor(@"surface"); }
+ (UIColor *)surfaceSunken { return NamedColor(@"surface-sunken"); }
+ (UIColor *)line { return NamedColor(@"line"); }
+ (UIColor *)lineStrong { return NamedColor(@"line-strong"); }
+ (UIColor *)ink { return NamedColor(@"ink"); }
+ (UIColor *)inkMuted { return NamedColor(@"ink-muted"); }
+ (UIColor *)inkFaint { return NamedColor(@"ink-faint"); }
+ (UIColor *)stageOutline { return NamedColor(@"stage-outline"); }
+ (UIColor *)markOK { return NamedColor(@"mark-ok"); }
+ (UIColor *)markError { return NamedColor(@"mark-error"); }
+ (UIColor *)markNetwork { return NamedColor(@"mark-network"); }
+ (UIColor *)onStatus { return NamedColor(@"on-status"); }
+ (UIColor *)actionPrimary { return NamedColor(@"action-primary"); }
+ (UIColor *)onActionPrimary { return NamedColor(@"on-action-primary"); }

+ (UIColor *)colorForShape:(ShapesStage)stage {
    switch (stage) {
        case ShapesStageCircle: return NamedColor(@"shape-circle");
        case ShapesStageSquare: return NamedColor(@"shape-square");
        case ShapesStageTriangle: return NamedColor(@"shape-triangle");
        case ShapesStageRectangle: return NamedColor(@"shape-rectangle");
        default: return Theme.stageOutline;
    }
}

+ (UIColor *)colorForTone:(ShapesTone)tone {
    switch (tone) {
        case ShapesToneOK: return NamedColor(@"status-ok");
        case ShapesToneError: return NamedColor(@"status-error");
        case ShapesToneNetwork: return NamedColor(@"status-network");
    }
    return NamedColor(@"status-error");
}

+ (CGColorRef)cgColor:(UIColor *)color traits:(UITraitCollection *)traits {
    UIColor *resolved = [color resolvedColorWithTraitCollection:traits];
    return (CGColorRef)CFAutorelease(CGColorRetain(resolved.CGColor));
}

+ (UIFont *)titleFont { return ScaledFont(28, UIFontWeightSemibold, UIFontTextStyleLargeTitle); }
+ (UIFont *)subtitleFont { return ScaledFont(15, UIFontWeightRegular, UIFontTextStyleSubheadline); }
+ (UIFont *)cardTitleFont { return ScaledFont(17, UIFontWeightSemibold, UIFontTextStyleHeadline); }
+ (UIFont *)bodyFont { return ScaledFont(15, UIFontWeightRegular, UIFontTextStyleBody); }
+ (UIFont *)captionFont { return ScaledFont(13, UIFontWeightRegular, UIFontTextStyleFootnote); }
+ (UIFont *)captionStrongFont { return ScaledFont(13, UIFontWeightSemibold, UIFontTextStyleFootnote); }
+ (UIFont *)buttonFont { return ScaledFont(17, UIFontWeightSemibold, UIFontTextStyleHeadline); }
+ (UIFont *)codeFont { return ScaledMono(13, UIFontWeightRegular); }
+ (UIFont *)pillFont { return ScaledMono(13, UIFontWeightSemibold); }
+ (UIFont *)pathFont { return ScaledMono(12, UIFontWeightRegular); }

+ (UILabel *)labelWithFont:(UIFont *)font color:(UIColor *)color lines:(NSInteger)lines {
    UILabel *label = [UILabel new];
    label.font = font;
    label.textColor = color;
    label.numberOfLines = lines;
    label.adjustsFontForContentSizeCategory = YES;
    label.translatesAutoresizingMaskIntoConstraints = NO;
    return label;
}

+ (BOOL)reduceMotion {
    return UIAccessibilityIsReduceMotionEnabled();
}

@end
