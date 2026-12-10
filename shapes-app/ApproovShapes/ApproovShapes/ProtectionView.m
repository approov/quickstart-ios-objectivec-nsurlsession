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


#import "ProtectionView.h"
#import "Theme.h"

static NSArray<NSString *> *SegmentTitles(void) {
    return @[@"API key", @"Approov", @"Signature"];
}

@implementation ProtectionLevel

- (instancetype)initWithPath:(NSString *)rawPath installSignature:(NSString *)installSignature {
    self = [super init];
    if (self) {
        NSString *path = rawPath;
        while (path.length > 1 && [path hasSuffix:@"/"]) {
            path = [path substringToIndex:path.length - 1];
        }
        _path = path;
        if ([path isEqualToString:@"/v1/shapes"]) {
            _filled = 1;
            _sentence = @"API key only. Anyone who copies the key can call the API.";
        } else if ([path isEqualToString:@"/v3/shapes"]) {
            _filled = 2;
            _sentence = @"Only the genuine app on a safe device gets a shape.";
        } else if ([path isEqualToString:@"/v5/shapes"] && [installSignature isEqualToString:@"valid"]) {
            _filled = 3;
            _sentence = @"Each request is also signed by this app install.";
        } else if ([path isEqualToString:@"/v5/shapes"] && [installSignature isEqualToString:@"not_required"]) {
            _filled = 2;
            _sentence = @"Message signing is off for this app, so its requests are not signed.";
        } else if ([path isEqualToString:@"/v5/shapes"]) {
            _filled = 2;
            _sentence = @"The API also checks request signatures when message signing is on.";
        } else {
            _filled = -1;
            _sentence = nil;
        }
    }
    return self;
}

- (NSString *)spokenLabel {
    if (self.filled < 0) {
        return [NSString stringWithFormat:@"Protection: GET %@", self.path];
    }
    NSMutableArray<NSString *> *states = [NSMutableArray array];
    [SegmentTitles() enumerateObjectsUsingBlock:^(NSString *title, NSUInteger index, BOOL *stop) {
        [states addObject:[NSString stringWithFormat:@"%@ %@", title, (NSInteger)index < self.filled ? @"on" : @"off"]];
    }];
    return [@"Protection: " stringByAppendingString:[states componentsJoinedByString:@", "]];
}

@end

// A rectangle with one corner radius on the left side and another on the right
static UIBezierPath *RoundedPath(CGRect r, CGFloat left, CGFloat right) {
    left = MIN(left, r.size.height / 2);
    right = MIN(right, r.size.height / 2);
    UIBezierPath *path = [UIBezierPath bezierPath];
    [path moveToPoint:CGPointMake(CGRectGetMinX(r) + left, CGRectGetMinY(r))];
    [path addLineToPoint:CGPointMake(CGRectGetMaxX(r) - right, CGRectGetMinY(r))];
    [path addArcWithCenter:CGPointMake(CGRectGetMaxX(r) - right, CGRectGetMinY(r) + right) radius:right
                startAngle:-M_PI_2 endAngle:0 clockwise:YES];
    [path addLineToPoint:CGPointMake(CGRectGetMaxX(r), CGRectGetMaxY(r) - right)];
    [path addArcWithCenter:CGPointMake(CGRectGetMaxX(r) - right, CGRectGetMaxY(r) - right) radius:right
                startAngle:0 endAngle:M_PI_2 clockwise:YES];
    [path addLineToPoint:CGPointMake(CGRectGetMinX(r) + left, CGRectGetMaxY(r))];
    [path addArcWithCenter:CGPointMake(CGRectGetMinX(r) + left, CGRectGetMaxY(r) - left) radius:left
                startAngle:M_PI_2 endAngle:M_PI clockwise:YES];
    [path addLineToPoint:CGPointMake(CGRectGetMinX(r), CGRectGetMinY(r) + left)];
    [path addArcWithCenter:CGPointMake(CGRectGetMinX(r) + left, CGRectGetMinY(r) + left) radius:left
                startAngle:M_PI endAngle:3 * M_PI_2 clockwise:YES];
    [path closePath];
    return path;
}

// One segment of the meter. The outer ends are fully rounded and the inner corners 4pt, so the row reads as one.
@interface ProtectionSegmentView : UIView
- (instancetype)initWithPosition:(NSInteger)position;
- (void)configureWithTitle:(NSString *)title on:(BOOL)on;
@end

@implementation ProtectionSegmentView {
    NSInteger _position;
    CAShapeLayer *_shapeLayer;
    UIImageView *_tick;
    UILabel *_label;
    BOOL _on;
}

- (instancetype)initWithPosition:(NSInteger)position {
    self = [super initWithFrame:CGRectZero];
    if (self) {
        _position = position;
        _shapeLayer = [CAShapeLayer layer];
        [self.layer addSublayer:_shapeLayer];
        _tick = [UIImageView new];
        _tick.image = [UIImage systemImageNamed:@"checkmark"
                              withConfiguration:[UIImageSymbolConfiguration configurationWithPointSize:10
                                                                                                weight:UIImageSymbolWeightBold]];
        _tick.contentMode = UIViewContentModeCenter;
        [_tick setContentHuggingPriority:UILayoutPriorityRequired forAxis:UILayoutConstraintAxisHorizontal];
        _label = [Theme labelWithFont:Theme.captionFont color:Theme.inkMuted lines:1];
        _label.adjustsFontSizeToFitWidth = YES;
        _label.minimumScaleFactor = 0.7;
        UIStackView *content = [[UIStackView alloc] initWithArrangedSubviews:@[_tick, _label]];
        content.axis = UILayoutConstraintAxisHorizontal;
        content.spacing = 5;
        content.alignment = UIStackViewAlignmentCenter;
        content.translatesAutoresizingMaskIntoConstraints = NO;
        [self addSubview:content];
        [NSLayoutConstraint activateConstraints:@[
            [content.centerXAnchor constraintEqualToAnchor:self.centerXAnchor],
            [content.centerYAnchor constraintEqualToAnchor:self.centerYAnchor],
            [content.leadingAnchor constraintGreaterThanOrEqualToAnchor:self.leadingAnchor constant:6],
            [content.topAnchor constraintGreaterThanOrEqualToAnchor:self.topAnchor constant:4],
        ]];
    }
    return self;
}

- (void)configureWithTitle:(NSString *)title on:(BOOL)on {
    _on = on;
    _label.text = title;
    _label.font = on ? Theme.captionStrongFont : Theme.captionFont;
    _label.textColor = on ? Theme.onActionPrimary : Theme.inkMuted;
    _tick.tintColor = Theme.onActionPrimary;
    _tick.hidden = !on;
    [self setNeedsLayout];
}

- (void)traitCollectionDidChange:(UITraitCollection *)previousTraitCollection {
    [super traitCollectionDidChange:previousTraitCollection];
    [self setNeedsLayout];
}

- (void)layoutSubviews {
    [super layoutSubviews];
    CGFloat full = self.bounds.size.height / 2;
    CGFloat inner = 4;
    CGFloat left = _position == 0 ? full : inner;
    CGFloat right = _position == 2 ? full : inner;
    CGRect rect = _on ? self.bounds : CGRectInset(self.bounds, 0.5, 0.5);
    UITraitCollection *traits = self.traitCollection;
    [CATransaction begin];
    [CATransaction setDisableActions:YES];
    _shapeLayer.frame = self.bounds;
    UIBezierPath *path = RoundedPath(rect, left, right);
    _shapeLayer.path = path.CGPath;
    _shapeLayer.fillColor = [Theme cgColor:(_on ? Theme.actionPrimary : Theme.surfaceSunken) traits:traits];
    _shapeLayer.strokeColor = _on ? nil : [Theme cgColor:Theme.line traits:traits];
    _shapeLayer.lineWidth = 1;
    [CATransaction commit];
}

@end

@implementation ProtectionView {
    UILabel *_pathLabel;
    UILabel *_noteLabel;
    UIStackView *_track;
    NSArray<ProtectionSegmentView *> *_segments;
}

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        self.translatesAutoresizingMaskIntoConstraints = NO;
        UILabel *titleLabel = [Theme labelWithFont:Theme.captionStrongFont color:Theme.ink lines:1];
        titleLabel.text = @"Protection";
        _pathLabel = [Theme labelWithFont:Theme.pathFont color:Theme.inkFaint lines:1];
        _pathLabel.textAlignment = NSTextAlignmentRight;
        [_pathLabel setContentCompressionResistancePriority:UILayoutPriorityRequired forAxis:UILayoutConstraintAxisHorizontal];
        _noteLabel = [Theme labelWithFont:Theme.captionFont color:Theme.inkMuted lines:0];

        UIStackView *top = [[UIStackView alloc] initWithArrangedSubviews:@[titleLabel, _pathLabel]];
        top.axis = UILayoutConstraintAxisHorizontal;
        top.alignment = UIStackViewAlignmentFirstBaseline;
        top.spacing = ThemeSpace2;

        _segments = @[[[ProtectionSegmentView alloc] initWithPosition:0],
                      [[ProtectionSegmentView alloc] initWithPosition:1],
                      [[ProtectionSegmentView alloc] initWithPosition:2]];
        _track = [[UIStackView alloc] initWithArrangedSubviews:_segments];
        _track.axis = UILayoutConstraintAxisHorizontal;
        _track.distribution = UIStackViewDistributionFillEqually;
        _track.spacing = 4;
        [_track.heightAnchor constraintGreaterThanOrEqualToConstant:32].active = YES;

        UIStackView *stack = [[UIStackView alloc] initWithArrangedSubviews:@[top, _track, _noteLabel]];
        stack.axis = UILayoutConstraintAxisVertical;
        stack.spacing = ThemeSpace2;
        stack.translatesAutoresizingMaskIntoConstraints = NO;
        [self addSubview:stack];
        [NSLayoutConstraint activateConstraints:@[
            [stack.topAnchor constraintEqualToAnchor:self.topAnchor],
            [stack.leadingAnchor constraintEqualToAnchor:self.leadingAnchor],
            [stack.trailingAnchor constraintEqualToAnchor:self.trailingAnchor],
            [stack.bottomAnchor constraintEqualToAnchor:self.bottomAnchor],
        ]];
        // one element for screen readers
        self.isAccessibilityElement = YES;
    }
    return self;
}

- (void)showLevel:(ProtectionLevel *)level {
    _pathLabel.text = [@"GET " stringByAppendingString:level.path];
    _track.hidden = level.filled < 0;
    _noteLabel.hidden = level.sentence == nil;
    _noteLabel.text = level.sentence;
    NSArray<NSString *> *titles = SegmentTitles();
    for (NSUInteger index = 0; index < _segments.count; index++) {
        [_segments[index] configureWithTitle:titles[index] on:(NSInteger)index < level.filled];
    }
    self.accessibilityLabel = level.spokenLabel;
}

@end
