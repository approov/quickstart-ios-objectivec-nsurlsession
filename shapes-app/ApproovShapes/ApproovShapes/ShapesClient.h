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


// Calls the Shapes API and turns each response or error into a ShapesResult for the screen. You do not need to
// change this file to add Approov: the tutorial steps are in ViewController.m.

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

// The graphic in the middle of the screen
typedef NS_ENUM(NSInteger, ShapesStage) {
    ShapesStageIdle,            // dashed outline, before the first request and while loading
    ShapesStageHello,           // tick
    ShapesStageRejected,        // dashed outline and a cross
    ShapesStageNoResponse,      // dashed outline and "!"
    ShapesStageCircle,          // the shapes, each in its colour
    ShapesStageSquare,
    ShapesStageTriangle,
    ShapesStageRectangle,
    ShapesStageUnknownShape,    // dashed outline, for a shape the app does not know
};

// The name a screen reader reads for the stage graphic
NSString *ShapesStageAccessibilityLabel(ShapesStage stage);

// YES for the four shapes
BOOL ShapesStageIsShape(ShapesStage stage);

// The colour of the status pill
typedef NS_ENUM(NSInteger, ShapesTone) {
    ShapesToneOK,
    ShapesToneError,
    ShapesToneNetwork,
};

// What the screen shows for one request
@interface ShapesResult : NSObject
@property (nonatomic) ShapesStage stage;
@property (nonatomic, copy) NSString *pill;                         // HTTP status, "Not sent" or "No response"
@property (nonatomic) ShapesTone tone;
@property (nonatomic, copy, nullable) NSString *code;               // error.code from the API
@property (nonatomic, copy) NSString *title;
@property (nonatomic, copy, nullable) NSString *body;
@property (nonatomic, copy, nullable) NSString *hint;               // shown under "What to check"
@property (nonatomic, copy, nullable) NSString *requestID;
@property (nonatomic, copy, nullable) NSString *installSignature;   // message_signature.install from a shape response
@property (nonatomic, copy) NSString *logStatus;                    // HTTP status, "not-sent" or "no-response"
@end

typedef void (^ShapesCompletion)(ShapesResult *result);

@interface ShapesClient : NSObject

// 15 seconds for each request, including the Approov token fetch
@property (class, nonatomic, readonly) NSTimeInterval timeout;

@property (nonatomic, readonly) NSURL *helloURL;
@property (nonatomic, readonly) NSURL *shapesURL;

// YES while a request is in flight; only read and written on the main queue
@property (nonatomic, readonly) BOOL isBusy;

- (instancetype)initWithSession:(NSURLSession *)session
                       helloURL:(NSURL *)helloURL
                      shapesURL:(NSURL *)shapesURL
                   apiKeyHeader:(NSString *)apiKeyHeader
                         apiKey:(NSString *)apiKey
                   quickstartID:(NSString *)quickstartID NS_DESIGNATED_INITIALIZER;
- (instancetype)init NS_UNAVAILABLE;

// Calls /hello. Returns NO and does nothing while another request is in flight. The completion runs on the main queue.
- (BOOL)sayHello:(ShapesCompletion)completion;

// Calls the shapes URL. Returns NO and does nothing while another request is in flight. The completion runs on the
// main queue.
- (BOOL)getShape:(ShapesCompletion)completion;

// The result for an HTTP response, whatever its status
+ (ShapesResult *)resultForResponse:(NSHTTPURLResponse *)response data:(nullable NSData *)data isHello:(BOOL)isHello;

// The result for a request that failed before a response arrived
+ (ShapesResult *)resultForError:(NSError *)error;

// One line per result, for support tickets: Shapes GET /v3/shapes 400 token_missing <request ID>
+ (NSString *)logLineForPath:(NSString *)path result:(ShapesResult *)result;

@end

NS_ASSUME_NONNULL_END
