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


#import "ShapeStageView.h"
#import "Theme.h"

@implementation ShapeStageView {
    CAShapeLayer *_outlineLayer;   // dashed outline
    CAShapeLayer *_fillLayer;      // the shape
    CAShapeLayer *_ringLayer;      // circle around the hello tick
    CAShapeLayer *_markLayer;      // tick, cross or "!" stroke
    CAShapeLayer *_dotLayer;       // dot of the "!"
}

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        [self setUp];
    }
    return self;
}

- (instancetype)initWithCoder:(NSCoder *)coder {
    self = [super initWithCoder:coder];
    if (self) {
        [self setUp];
    }
    return self;
}

- (NSArray<CAShapeLayer *> *)allLayers {
    return @[_outlineLayer, _fillLayer, _ringLayer, _markLayer, _dotLayer];
}

- (void)setUp {
    self.backgroundColor = UIColor.clearColor;
    _stage = ShapesStageIdle;
    _outlineLayer = [CAShapeLayer layer];
    _fillLayer = [CAShapeLayer layer];
    _ringLayer = [CAShapeLayer layer];
    _markLayer = [CAShapeLayer layer];
    _dotLayer = [CAShapeLayer layer];
    for (CAShapeLayer *layer in [self allLayers]) {
        layer.fillColor = nil;
        layer.lineCap = kCALineCapRound;
        layer.lineJoin = kCALineJoinRound;
        [self.layer addSublayer:layer];
    }
    self.isAccessibilityElement = YES;
    self.accessibilityTraits = UIAccessibilityTraitImage;
    self.accessibilityLabel = ShapesStageAccessibilityLabel(_stage);
}

- (void)showStage:(ShapesStage)stage {
    BOOL changed = stage != _stage;
    _stage = stage;
    self.accessibilityLabel = ShapesStageAccessibilityLabel(stage);
    [self setNeedsLayout];
    [self layoutIfNeeded];
    if (!changed || !ShapesStageIsShape(stage)) {
        return;
    }
    CABasicAnimation *fade = [CABasicAnimation animationWithKeyPath:@"opacity"];
    fade.fromValue = @0;
    fade.toValue = @1;
    NSMutableArray<CAAnimation *> *animations = [NSMutableArray arrayWithObject:fade];
    if (!Theme.reduceMotion) {
        CABasicAnimation *scale = [CABasicAnimation animationWithKeyPath:@"transform.scale"];
        scale.fromValue = @0.92;
        scale.toValue = @1;
        [animations addObject:scale];
    }
    CAAnimationGroup *group = [CAAnimationGroup animation];
    group.animations = animations;
    group.duration = 0.18;
    group.timingFunction = [CAMediaTimingFunction functionWithName:kCAMediaTimingFunctionEaseOut];
    [self.layer addAnimation:group forKey:@"enter"];
}

- (void)traitCollectionDidChange:(UITraitCollection *)previousTraitCollection {
    [super traitCollectionDidChange:previousTraitCollection];
    [self setNeedsLayout];
}

// A colour for a layer, resolved for the current light or dark appearance
- (CGColorRef)cg:(UIColor *)color {
    return [Theme cgColor:color traits:self.traitCollection];
}

- (void)layoutSubviews {
    [super layoutSubviews];
    CGRect bounds = self.bounds;
    CGFloat side = MIN(bounds.size.width, bounds.size.height);
    CGFloat scale = side / 160;
    CGAffineTransform transform = CGAffineTransformScale(
        CGAffineTransformMakeTranslation((bounds.size.width - side) / 2, (bounds.size.height - side) / 2), scale, scale);
    // sets a layer's path, drawn on the 160 grid and scaled to the view
    void (^setPath)(CAShapeLayer *, UIBezierPath *) = ^(CAShapeLayer *layer, UIBezierPath *path) {
        [path applyTransform:transform];
        layer.path = path.CGPath;
    };

    [CATransaction begin];
    [CATransaction setDisableActions:YES];
    for (CAShapeLayer *layer in [self allLayers]) {
        layer.frame = bounds;
        layer.path = nil;
        layer.fillColor = nil;
        layer.strokeColor = nil;
    }

    switch (_stage) {
        case ShapesStageIdle:
        case ShapesStageUnknownShape:
        case ShapesStageRejected:
        case ShapesStageNoResponse: {
            setPath(_outlineLayer, [UIBezierPath bezierPathWithRoundedRect:CGRectMake(12, 12, 136, 136) cornerRadius:24]);
            _outlineLayer.strokeColor = [self cg:Theme.stageOutline];
            _outlineLayer.lineWidth = 4 * scale;
            _outlineLayer.lineDashPattern = @[@(12 * scale), @(10 * scale)];
            if (_stage == ShapesStageRejected) {
                UIBezierPath *cross = [UIBezierPath bezierPath];
                [cross moveToPoint:CGPointMake(58, 58)];
                [cross addLineToPoint:CGPointMake(102, 102)];
                [cross moveToPoint:CGPointMake(102, 58)];
                [cross addLineToPoint:CGPointMake(58, 102)];
                setPath(_markLayer, cross);
                _markLayer.strokeColor = [self cg:Theme.markError];
                _markLayer.lineWidth = 10 * scale;
            } else if (_stage == ShapesStageNoResponse) {
                UIBezierPath *bar = [UIBezierPath bezierPath];
                [bar moveToPoint:CGPointMake(80, 50)];
                [bar addLineToPoint:CGPointMake(80, 92)];
                setPath(_markLayer, bar);
                _markLayer.strokeColor = [self cg:Theme.markNetwork];
                _markLayer.lineWidth = 10 * scale;
                setPath(_dotLayer, [UIBezierPath bezierPathWithOvalInRect:CGRectMake(74, 106, 12, 12)]);
                _dotLayer.fillColor = [self cg:Theme.markNetwork];
            }
            break;
        }
        case ShapesStageHello: {
            setPath(_ringLayer, [UIBezierPath bezierPathWithOvalInRect:CGRectMake(14, 14, 132, 132)]);
            _ringLayer.strokeColor = [self cg:Theme.markOK];
            _ringLayer.lineWidth = 8 * scale;
            UIBezierPath *tick = [UIBezierPath bezierPath];
            [tick moveToPoint:CGPointMake(52, 82)];
            [tick addLineToPoint:CGPointMake(72, 102)];
            [tick addLineToPoint:CGPointMake(110, 62)];
            setPath(_markLayer, tick);
            _markLayer.strokeColor = [self cg:Theme.markOK];
            _markLayer.lineWidth = 10 * scale;
            break;
        }
        case ShapesStageCircle:
            setPath(_fillLayer, [UIBezierPath bezierPathWithOvalInRect:CGRectMake(8, 8, 144, 144)]);
            _fillLayer.fillColor = [self cg:[Theme colorForShape:_stage]];
            break;
        case ShapesStageSquare:
            setPath(_fillLayer, [UIBezierPath bezierPathWithRoundedRect:CGRectMake(12, 12, 136, 136) cornerRadius:24]);
            _fillLayer.fillColor = [self cg:[Theme colorForShape:_stage]];
            break;
        case ShapesStageRectangle:
            setPath(_fillLayer, [UIBezierPath bezierPathWithRoundedRect:CGRectMake(4, 38, 152, 84) cornerRadius:18]);
            _fillLayer.fillColor = [self cg:[Theme colorForShape:_stage]];
            break;
        case ShapesStageTriangle: {
            UIBezierPath *triangle = [UIBezierPath bezierPath];
            [triangle moveToPoint:CGPointMake(80, 18)];
            [triangle addLineToPoint:CGPointMake(148, 136)];
            [triangle addLineToPoint:CGPointMake(12, 136)];
            [triangle closePath];
            setPath(_fillLayer, triangle);
            _fillLayer.fillColor = [self cg:[Theme colorForShape:_stage]];
            // a wide stroke in the same colour rounds the corners, as in the design
            _fillLayer.strokeColor = [self cg:[Theme colorForShape:_stage]];
            _fillLayer.lineWidth = 16 * scale;
            break;
        }
    }
    [CATransaction commit];
}

@end
