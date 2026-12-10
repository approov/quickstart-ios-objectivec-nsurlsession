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


#import "ShapesView.h"
#import "ProtectionView.h"
#import "ResultCardView.h"
#import "ShapeStageView.h"
#import "Theme.h"

@implementation ShapesView {
    UILabel *_titleLabel;
    UILabel *_subtitleLabel;
    ProtectionView *_protectionView;
    UIView *_stageArea;
    ShapeStageView *_stageView;
    UILabel *_stageCaption;
    UIScrollView *_cardScroll;
    ResultCardView *_cardView;
    UILabel *_toast;
    NSLayoutConstraint *_cardHidden;
    NSLayoutConstraint *_stageAreaMinimum;
    NSString *_shapesPath;
    NSString *_installSignature;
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

#pragma mark - State

- (void)configureWithSubtitle:(NSString *)subtitle shapesPath:(NSString *)shapesPath {
    _subtitleLabel.text = subtitle;
    _shapesPath = [shapesPath copy];
    [_protectionView showLevel:[[ProtectionLevel alloc] initWithPath:_shapesPath installSignature:_installSignature]];
    // before the first request
    [_stageView showStage:ShapesStageIdle];
    [self setCaption:@"Tap Get shape to call the API"];
}

- (void)showLoadingPath:(NSString *)path fromButton:(UIButton *)button {
    [_stageView showStage:ShapesStageIdle];
    [self setCaption:[NSString stringWithFormat:@"Calling %@…", path]];
    UIButtonConfiguration *config = button.configuration;
    // with reduce motion on, a still ring takes the place of the spinning indicator
    if (Theme.reduceMotion) {
        config.image = [ShapesView stillSpinner];
    } else {
        config.showsActivityIndicator = YES;
    }
    button.configuration = config;
}

- (void)showResult:(ShapesResult *)result {
    for (UIButton *button in @[_helloButton, _shapeButton]) {
        UIButtonConfiguration *config = button.configuration;
        config.showsActivityIndicator = NO;
        config.image = nil;
        button.configuration = config;
    }
    // a shape response can change the v5 level; a rejected request leaves the meter as it was
    if (result.tone == ShapesToneOK && result.stage != ShapesStageHello) {
        _installSignature = result.installSignature;
        [_protectionView showLevel:[[ProtectionLevel alloc] initWithPath:_shapesPath installSignature:_installSignature]];
    }
    [_stageView showStage:result.stage];
    [self setCaption:nil];
    [_cardView showResult:result];
    _cardScroll.hidden = NO;
    _cardHidden.active = NO;
    [self layoutIfNeeded];
    [_cardScroll setContentOffset:CGPointZero animated:NO];
    _cardView.alpha = 0;
    [UIView animateWithDuration:0.12 animations:^{
        self->_cardView.alpha = 1;
    }];
    // the card is a polite live region
    NSMutableArray<NSString *> *parts = [NSMutableArray arrayWithObjects:result.pill, result.title, nil];
    if (result.body != nil) {
        [parts addObject:result.body];
    }
    UIAccessibilityPostNotification(UIAccessibilityAnnouncementNotification, [parts componentsJoinedByString:@". "]);
}

- (void)setCaption:(NSString *)text {
    _stageCaption.text = text;
    _stageCaption.hidden = text == nil;
    // keep room for the stage at its smallest size, and the caption when it shows
    _stageAreaMinimum.constant = ThemeSpace6 + ThemeStageMinSize + ThemeSpace4 + (text == nil ? 0 : 30);
}

- (void)showToast:(NSString *)text {
    _toast.text = [NSString stringWithFormat:@"  %@  ", text];
    UIAccessibilityPostNotification(UIAccessibilityAnnouncementNotification, text);
    [_toast.layer removeAllAnimations];
    _toast.alpha = 0;
    [UIView animateWithDuration:0.15 animations:^{
        self->_toast.alpha = 1;
    } completion:^(BOOL finished) {
        [UIView animateWithDuration:0.3 delay:1.5 options:0 animations:^{
            self->_toast.alpha = 0;
        } completion:nil];
    }];
}

#pragma mark - Layout

- (void)setUp {
    self.backgroundColor = Theme.canvas;
    _shapesPath = @"";

    // the column is the full width on phones and 480pt wide, centred, on tablets
    UILayoutGuide *safe = self.safeAreaLayoutGuide;
    UIView *column = [UIView new];
    column.translatesAutoresizingMaskIntoConstraints = NO;
    [self addSubview:column];
    NSLayoutConstraint *fullWidth = [column.widthAnchor constraintEqualToAnchor:safe.widthAnchor];
    fullWidth.priority = UILayoutPriorityDefaultHigh;
    [NSLayoutConstraint activateConstraints:@[
        [column.topAnchor constraintEqualToAnchor:safe.topAnchor],
        [column.bottomAnchor constraintEqualToAnchor:safe.bottomAnchor],
        [column.centerXAnchor constraintEqualToAnchor:safe.centerXAnchor],
        [column.widthAnchor constraintLessThanOrEqualToConstant:ThemeColumnWidth],
        [column.widthAnchor constraintLessThanOrEqualToAnchor:safe.widthAnchor],
        fullWidth,
    ]];

    // header
    _titleLabel = [Theme labelWithFont:Theme.titleFont color:Theme.ink lines:0];
    _titleLabel.attributedText = [[NSAttributedString alloc] initWithString:@"Shapes"
                                                                 attributes:@{NSKernAttributeName: @(-0.4)}];
    _titleLabel.accessibilityTraits = UIAccessibilityTraitHeader;
    _subtitleLabel = [Theme labelWithFont:Theme.subtitleFont color:Theme.inkMuted lines:0];
    _protectionView = [ProtectionView new];
    UIStackView *header = [[UIStackView alloc] initWithArrangedSubviews:@[_titleLabel, _subtitleLabel, _protectionView]];
    header.axis = UILayoutConstraintAxisVertical;
    header.spacing = ThemeSpace1;
    [header setCustomSpacing:ThemeSpace4 afterView:_subtitleLabel];
    header.translatesAutoresizingMaskIntoConstraints = NO;

    // stage: the graphic and its caption, centred in the free space
    _stageArea = [UIView new];
    _stageArea.translatesAutoresizingMaskIntoConstraints = NO;
    _stageView = [ShapeStageView new];
    _stageView.translatesAutoresizingMaskIntoConstraints = NO;
    _stageCaption = [Theme labelWithFont:Theme.captionFont color:Theme.inkMuted lines:0];
    _stageCaption.textAlignment = NSTextAlignmentCenter;
    UIStackView *stageStack = [[UIStackView alloc] initWithArrangedSubviews:@[_stageView, _stageCaption]];
    stageStack.axis = UILayoutConstraintAxisVertical;
    stageStack.alignment = UIStackViewAlignmentCenter;
    stageStack.spacing = ThemeSpace3;
    stageStack.translatesAutoresizingMaskIntoConstraints = NO;
    [_stageArea addSubview:stageStack];
    NSLayoutConstraint *preferredSize = [_stageView.heightAnchor constraintEqualToConstant:ThemeStageSize];
    preferredSize.priority = UILayoutPriorityDefaultLow;
    _stageAreaMinimum = [_stageArea.heightAnchor constraintGreaterThanOrEqualToConstant:0];
    [NSLayoutConstraint activateConstraints:@[
        [_stageView.widthAnchor constraintEqualToAnchor:_stageView.heightAnchor],
        [_stageView.heightAnchor constraintLessThanOrEqualToConstant:ThemeStageSize],
        preferredSize,
        [_stageCaption.widthAnchor constraintLessThanOrEqualToAnchor:_stageArea.widthAnchor],
        [stageStack.centerXAnchor constraintEqualToAnchor:_stageArea.centerXAnchor],
        [stageStack.centerYAnchor constraintEqualToAnchor:_stageArea.centerYAnchor constant:(ThemeSpace6 - ThemeSpace4) / 2],
        [stageStack.topAnchor constraintGreaterThanOrEqualToAnchor:_stageArea.topAnchor constant:ThemeSpace6],
        [stageStack.bottomAnchor constraintLessThanOrEqualToAnchor:_stageArea.bottomAnchor constant:-ThemeSpace4],
        _stageAreaMinimum,
    ]];

    // result card, hidden until the first response; it scrolls when it is taller than the space left
    _cardScroll = [UIScrollView new];
    _cardScroll.translatesAutoresizingMaskIntoConstraints = NO;
    _cardScroll.alwaysBounceVertical = NO;
    _cardScroll.hidden = YES;
    _cardView = [ResultCardView new];
    [_cardScroll addSubview:_cardView];
    __weak ShapesView *weakSelf = self;
    _cardView.onCopy = ^{
        [weakSelf showToast:@"Request ID copied"];
    };
    NSLayoutConstraint *cardFits = [_cardScroll.heightAnchor constraintEqualToAnchor:_cardView.heightAnchor];
    cardFits.priority = UILayoutPriorityDefaultHigh;
    _cardHidden = [_cardScroll.heightAnchor constraintEqualToConstant:0];
    [NSLayoutConstraint activateConstraints:@[
        [_cardView.topAnchor constraintEqualToAnchor:_cardScroll.contentLayoutGuide.topAnchor],
        [_cardView.bottomAnchor constraintEqualToAnchor:_cardScroll.contentLayoutGuide.bottomAnchor],
        [_cardView.leadingAnchor constraintEqualToAnchor:_cardScroll.contentLayoutGuide.leadingAnchor],
        [_cardView.trailingAnchor constraintEqualToAnchor:_cardScroll.contentLayoutGuide.trailingAnchor],
        [_cardView.widthAnchor constraintEqualToAnchor:_cardScroll.frameLayoutGuide.widthAnchor],
        cardFits,
        _cardHidden,
    ]];

    // action bar, pinned to the bottom
    _helloButton = [ShapesView buttonWithTitle:@"Say hello" primary:NO];
    _shapeButton = [ShapesView buttonWithTitle:@"Get shape" primary:YES];
    UIStackView *actions = [[UIStackView alloc] initWithArrangedSubviews:@[_helloButton, _shapeButton]];
    actions.axis = UILayoutConstraintAxisHorizontal;
    actions.distribution = UIStackViewDistributionFillEqually;
    actions.spacing = ThemeSpace3;
    actions.translatesAutoresizingMaskIntoConstraints = NO;
    [actions.heightAnchor constraintGreaterThanOrEqualToConstant:ThemeButtonHeight].active = YES;

    // toast for "Request ID copied"
    _toast = [Theme labelWithFont:Theme.captionFont color:Theme.onActionPrimary lines:1];
    _toast.backgroundColor = Theme.actionPrimary;
    _toast.layer.cornerRadius = 14;
    _toast.layer.masksToBounds = YES;
    _toast.textAlignment = NSTextAlignmentCenter;
    _toast.alpha = 0;
    _toast.isAccessibilityElement = NO;

    for (UIView *view in @[header, _stageArea, _cardScroll, actions, _toast]) {
        [column addSubview:view];
    }
    CGFloat gutter = ThemeSpace5;
    [NSLayoutConstraint activateConstraints:@[
        [header.topAnchor constraintEqualToAnchor:column.topAnchor constant:gutter],
        [header.leadingAnchor constraintEqualToAnchor:column.leadingAnchor constant:gutter],
        [header.trailingAnchor constraintEqualToAnchor:column.trailingAnchor constant:-gutter],

        [_stageArea.topAnchor constraintEqualToAnchor:header.bottomAnchor],
        [_stageArea.leadingAnchor constraintEqualToAnchor:column.leadingAnchor constant:gutter],
        [_stageArea.trailingAnchor constraintEqualToAnchor:column.trailingAnchor constant:-gutter],

        [_cardScroll.topAnchor constraintEqualToAnchor:_stageArea.bottomAnchor],
        [_cardScroll.leadingAnchor constraintEqualToAnchor:column.leadingAnchor constant:gutter],
        [_cardScroll.trailingAnchor constraintEqualToAnchor:column.trailingAnchor constant:-gutter],

        [actions.topAnchor constraintEqualToAnchor:_cardScroll.bottomAnchor constant:gutter],
        [actions.leadingAnchor constraintEqualToAnchor:column.leadingAnchor constant:gutter],
        [actions.trailingAnchor constraintEqualToAnchor:column.trailingAnchor constant:-gutter],
        [actions.bottomAnchor constraintEqualToAnchor:column.bottomAnchor constant:-gutter],

        [_toast.centerXAnchor constraintEqualToAnchor:column.centerXAnchor],
        [_toast.bottomAnchor constraintEqualToAnchor:actions.topAnchor constant:-ThemeSpace3],
        [_toast.heightAnchor constraintGreaterThanOrEqualToConstant:28],
    ]];
    [self setCaption:nil];
}

// The spinner with reduce motion on: a full ring at 0.6 opacity in the button's text colour
+ (UIImage *)stillSpinner {
    static UIImage *image;
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        UIGraphicsImageRenderer *renderer = [[UIGraphicsImageRenderer alloc] initWithSize:CGSizeMake(16, 16)];
        image = [[renderer imageWithActions:^(UIGraphicsImageRendererContext *context) {
            UIBezierPath *ring = [UIBezierPath bezierPathWithOvalInRect:CGRectMake(1, 1, 14, 14)];
            ring.lineWidth = 2;
            [[UIColor.blackColor colorWithAlphaComponent:0.6] setStroke];
            [ring stroke];
        }] imageWithRenderingMode:UIImageRenderingModeAlwaysTemplate];
    });
    return image;
}

// "Say hello" is secondary and "Get shape" primary. While a request is in flight, the tapped button shows a spinner
// before its label; both stay enabled and ViewController ignores their taps.
+ (UIButton *)buttonWithTitle:(NSString *)title primary:(BOOL)primary {
    UIButtonConfiguration *config = primary ? [UIButtonConfiguration filledButtonConfiguration]
                                            : [UIButtonConfiguration plainButtonConfiguration];
    config.title = title;
    config.cornerStyle = UIButtonConfigurationCornerStyleCapsule;
    config.imagePadding = ThemeSpace2;
    config.titleLineBreakMode = NSLineBreakByTruncatingTail;
    config.titleTextAttributesTransformer = ^NSDictionary<NSAttributedStringKey, id> *(NSDictionary<NSAttributedStringKey, id> *attributes) {
        NSMutableDictionary<NSAttributedStringKey, id> *updated = [attributes mutableCopy];
        updated[NSFontAttributeName] = Theme.buttonFont;
        return updated;
    };
    if (primary) {
        config.baseBackgroundColor = Theme.actionPrimary;
        config.baseForegroundColor = Theme.onActionPrimary;
    } else {
        config.baseForegroundColor = Theme.ink;
        config.background.backgroundColor = UIColor.clearColor;
        config.background.strokeColor = Theme.lineStrong;
        config.background.strokeWidth = 1.5;
    }
    UIButton *button = [UIButton buttonWithConfiguration:config primaryAction:nil];
    // pressed: 0.98 scale, with the platform's own highlight; no scale with reduce motion on
    button.configurationUpdateHandler = ^(UIButton *button) {
        BOOL pressed = button.isHighlighted && !Theme.reduceMotion;
        [UIView animateWithDuration:0.1 animations:^{
            button.transform = pressed ? CGAffineTransformMakeScale(0.98, 0.98) : CGAffineTransformIdentity;
        }];
    };
    return button;
}

@end
