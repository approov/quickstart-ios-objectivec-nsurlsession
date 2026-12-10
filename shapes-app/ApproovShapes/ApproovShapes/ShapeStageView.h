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


// The large graphic in the middle of the screen: a shape, or a state graphic when there is no shape. It is drawn with
// vector layers on the 160 x 160 grid of the design, filled with the theme colours.

#import <UIKit/UIKit.h>
#import "ShapesClient.h"

NS_ASSUME_NONNULL_BEGIN

@interface ShapeStageView : UIView

@property (nonatomic, readonly) ShapesStage stage;

// Shows a graphic. A new shape scales and fades in; with reduce motion on it only fades.
- (void)showStage:(ShapesStage)stage;

@end

NS_ASSUME_NONNULL_END
