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


#import "ResultCardView.h"
#import "Theme.h"

// The status pill: the HTTP status, "Not sent" or "No response" on the status colour. It never wraps.
@interface ResultPillLabel : UILabel
@end

@implementation ResultPillLabel

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        self.font = Theme.pillFont;
        self.adjustsFontForContentSizeCategory = YES;
        self.textColor = Theme.onStatus;
        self.textAlignment = NSTextAlignmentCenter;
        self.numberOfLines = 1;
        self.layer.cornerRadius = ThemeRadiusSmall;
        self.layer.masksToBounds = YES;
        [self setContentHuggingPriority:UILayoutPriorityDefaultHigh forAxis:UILayoutConstraintAxisHorizontal];
        [self setContentCompressionResistancePriority:UILayoutPriorityRequired forAxis:UILayoutConstraintAxisHorizontal];
    }
    return self;
}

- (CGSize)intrinsicContentSize {
    CGSize size = [super intrinsicContentSize];
    return CGSizeMake(size.width + 14, MAX(22, size.height + 6));
}

@end

// The copy button: 36pt to see, 44pt to touch
@interface ResultCopyButton : UIButton
@end

@implementation ResultCopyButton

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        UIImageSymbolConfiguration *config = [UIImageSymbolConfiguration configurationWithPointSize:15
                                                                                             weight:UIImageSymbolWeightMedium];
        [self setImage:[UIImage systemImageNamed:@"doc.on.doc" withConfiguration:config] forState:UIControlStateNormal];
        self.tintColor = Theme.ink;
        self.backgroundColor = Theme.surfaceSunken;
        self.layer.cornerRadius = ThemeRadiusMedium;
        self.accessibilityLabel = @"Copy request ID";
        self.translatesAutoresizingMaskIntoConstraints = NO;
        [NSLayoutConstraint activateConstraints:@[
            [self.widthAnchor constraintEqualToConstant:36],
            [self.heightAnchor constraintEqualToConstant:36],
        ]];
    }
    return self;
}

- (BOOL)pointInside:(CGPoint)point withEvent:(UIEvent *)event {
    return CGRectContainsPoint(CGRectInset(self.bounds, -4, -4), point);
}

- (void)setHighlighted:(BOOL)highlighted {
    [super setHighlighted:highlighted];
    self.alpha = highlighted ? 0.6 : 1;
}

@end

@implementation ResultCardView {
    ResultPillLabel *_pill;
    UILabel *_codeLabel;
    UILabel *_titleLabel;
    UILabel *_bodyLabel;
    UIView *_hintView;
    UILabel *_hintLabel;
    UIStackView *_footer;
    UILabel *_requestLabel;
    UIStackView *_stack;
    NSString *_requestID;
}

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        self.translatesAutoresizingMaskIntoConstraints = NO;
        self.backgroundColor = Theme.surface;
        self.layer.cornerRadius = ThemeRadiusLarge;
        self.layer.borderWidth = 1;
        [self updateBorder];

        _pill = [ResultPillLabel new];
        _codeLabel = [Theme labelWithFont:Theme.codeFont color:Theme.inkFaint lines:0];
        _titleLabel = [Theme labelWithFont:Theme.cardTitleFont color:Theme.ink lines:0];
        _bodyLabel = [Theme labelWithFont:Theme.bodyFont color:Theme.inkMuted lines:0];
        _hintLabel = [Theme labelWithFont:Theme.bodyFont color:Theme.inkMuted lines:0];
        _requestLabel = [Theme labelWithFont:Theme.codeFont color:Theme.inkFaint lines:1];

        // the pill and code sit at the left; the spacer takes the rest of the row
        UIView *spacer = [UIView new];
        [spacer setContentHuggingPriority:1 forAxis:UILayoutConstraintAxisHorizontal];
        [_codeLabel setContentHuggingPriority:UILayoutPriorityDefaultHigh forAxis:UILayoutConstraintAxisHorizontal];
        UIStackView *meta = [[UIStackView alloc] initWithArrangedSubviews:@[_pill, _codeLabel, spacer]];
        meta.axis = UILayoutConstraintAxisHorizontal;
        meta.alignment = UIStackViewAlignmentCenter;
        meta.spacing = ThemeSpace2;

        // the hint sits under a hairline, labelled "What to check"
        UILabel *hintTitle = [Theme labelWithFont:Theme.captionStrongFont color:Theme.ink lines:0];
        hintTitle.text = @"What to check";
        UIView *hintRule = [UIView new];
        hintRule.backgroundColor = Theme.line;
        hintRule.translatesAutoresizingMaskIntoConstraints = NO;
        _hintView = [UIView new];
        _hintView.translatesAutoresizingMaskIntoConstraints = NO;
        [_hintView addSubview:hintRule];
        [_hintView addSubview:hintTitle];
        [_hintView addSubview:_hintLabel];
        [NSLayoutConstraint activateConstraints:@[
            [hintRule.topAnchor constraintEqualToAnchor:_hintView.topAnchor],
            [hintRule.leadingAnchor constraintEqualToAnchor:_hintView.leadingAnchor],
            [hintRule.trailingAnchor constraintEqualToAnchor:_hintView.trailingAnchor],
            [hintRule.heightAnchor constraintEqualToConstant:1],
            [hintTitle.topAnchor constraintEqualToAnchor:hintRule.bottomAnchor constant:ThemeSpace3],
            [hintTitle.leadingAnchor constraintEqualToAnchor:_hintView.leadingAnchor],
            [hintTitle.trailingAnchor constraintEqualToAnchor:_hintView.trailingAnchor],
            [_hintLabel.topAnchor constraintEqualToAnchor:hintTitle.bottomAnchor constant:ThemeSpace1],
            [_hintLabel.leadingAnchor constraintEqualToAnchor:_hintView.leadingAnchor],
            [_hintLabel.trailingAnchor constraintEqualToAnchor:_hintView.trailingAnchor],
            [_hintLabel.bottomAnchor constraintEqualToAnchor:_hintView.bottomAnchor],
        ]];

        ResultCopyButton *copyButton = [ResultCopyButton new];
        [copyButton addTarget:self action:@selector(copyRequestID) forControlEvents:UIControlEventTouchUpInside];
        _footer = [[UIStackView alloc] initWithArrangedSubviews:@[_requestLabel, copyButton]];
        _footer.axis = UILayoutConstraintAxisHorizontal;
        _footer.alignment = UIStackViewAlignmentCenter;
        _footer.spacing = ThemeSpace2;

        _stack = [[UIStackView alloc] initWithArrangedSubviews:@[meta, _titleLabel, _bodyLabel, _hintView, _footer]];
        _stack.axis = UILayoutConstraintAxisVertical;
        _stack.alignment = UIStackViewAlignmentFill;
        _stack.spacing = ThemeSpace2;
        [_stack setCustomSpacing:ThemeSpace3 afterView:_bodyLabel];
        [_stack setCustomSpacing:ThemeSpace3 afterView:_hintView];
        _stack.translatesAutoresizingMaskIntoConstraints = NO;
        [self addSubview:_stack];
        [NSLayoutConstraint activateConstraints:@[
            [_stack.topAnchor constraintEqualToAnchor:self.topAnchor constant:ThemeSpace4],
            [_stack.leadingAnchor constraintEqualToAnchor:self.leadingAnchor constant:ThemeSpace4],
            [_stack.trailingAnchor constraintEqualToAnchor:self.trailingAnchor constant:-ThemeSpace4],
            [_stack.bottomAnchor constraintEqualToAnchor:self.bottomAnchor constant:-ThemeSpace4],
        ]];
    }
    return self;
}

- (void)showResult:(ShapesResult *)result {
    _pill.text = result.pill;
    _pill.backgroundColor = [Theme colorForTone:result.tone];
    BOOL numeric = [result.pill rangeOfCharacterFromSet:NSCharacterSet.decimalDigitCharacterSet.invertedSet].location == NSNotFound;
    _pill.accessibilityLabel = numeric ? [@"Status " stringByAppendingString:result.pill] : result.pill;
    _codeLabel.text = result.code;
    _codeLabel.hidden = result.code == nil;
    _titleLabel.text = result.title;
    _bodyLabel.text = result.body;
    _bodyLabel.hidden = result.body == nil;
    _hintLabel.text = result.hint;
    _hintView.hidden = result.hint == nil;
    // the title is spaced from a hint by space-3 when there is no body
    [_stack setCustomSpacing:(result.body == nil ? ThemeSpace3 : ThemeSpace2) afterView:_titleLabel];
    _requestID = result.requestID;
    _footer.hidden = result.requestID == nil;
    if (result.requestID != nil) {
        NSString *shortID = result.requestID.length > 8 ? [result.requestID substringToIndex:8] : result.requestID;
        _requestLabel.text = [@"Request " stringByAppendingString:shortID];
    }
}

- (void)copyRequestID {
    if (_requestID == nil) {
        return;
    }
    UIPasteboard.generalPasteboard.string = _requestID;
    if (self.onCopy != nil) {
        self.onCopy();
    }
}

- (void)traitCollectionDidChange:(UITraitCollection *)previousTraitCollection {
    [super traitCollectionDidChange:previousTraitCollection];
    [self updateBorder];
}

- (void)updateBorder {
    self.layer.borderColor = [Theme cgColor:Theme.line traits:self.traitCollection];
}

@end
