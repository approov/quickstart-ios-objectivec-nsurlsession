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


// The protection meter: which checks the request faces or passed (API key, Approov, Signature), read from the path of
// the shapes URL. Changing the URL in the tutorial updates the meter with no extra code.

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

// The level the meter shows
@interface ProtectionLevel : NSObject

@property (nonatomic, readonly) NSString *path;             // without a trailing slash
@property (nonatomic, readonly) NSInteger filled;           // segments filled, or -1 for a path that is not a Shapes endpoint
@property (nonatomic, readonly, nullable) NSString *sentence;
@property (nonatomic, readonly) NSString *spokenLabel;      // what a screen reader hears

// installSignature is message_signature.install from the last shape response, if any
- (instancetype)initWithPath:(NSString *)path installSignature:(nullable NSString *)installSignature;

@end

@interface ProtectionView : UIView

- (void)showLevel:(ProtectionLevel *)level;

@end

NS_ASSUME_NONNULL_END
