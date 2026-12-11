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


// The Shapes screen: header, protection meter, stage, result card and action bar. Main.storyboard uses it as the view
// of ViewController, which makes the requests and passes each result to showResult:.

#import <UIKit/UIKit.h>
#import "ShapesClient.h"

NS_ASSUME_NONNULL_BEGIN

@interface ShapesView : UIView

@property (nonatomic, readonly) UIButton *helloButton;
@property (nonatomic, readonly) UIButton *shapeButton;

// Sets the subtitle and the shapes path that the protection meter reads
- (void)configureWithSubtitle:(NSString *)subtitle shapesPath:(NSString *)shapesPath;

// While a request is in flight: the previous card stays, and the tapped button shows a spinner
- (void)showLoadingPath:(NSString *)path fromButton:(UIButton *)button;

// The result of a request
- (void)showResult:(ShapesResult *)result;

@end

NS_ASSUME_NONNULL_END
