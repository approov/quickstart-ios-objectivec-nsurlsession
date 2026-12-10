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


#import "ShapesClient.h"

static NSString *const QuickstartHeader = @"X-Approov-Quickstart";

// Errors from the Approov service layer have this domain. Their userInfo "type" is "rejection", "network" or
// "general". Matching the domain by name lets this file build before the Approov package is added.
static NSString *const ApproovErrorDomainName = @"approov";

NSString *ShapesStageAccessibilityLabel(ShapesStage stage) {
    switch (stage) {
        case ShapesStageIdle: return @"No shape yet";
        case ShapesStageHello: return @"Connected";
        case ShapesStageRejected: return @"Request rejected";
        case ShapesStageNoResponse: return @"No response";
        case ShapesStageCircle: return @"Circle";
        case ShapesStageSquare: return @"Square";
        case ShapesStageTriangle: return @"Triangle";
        case ShapesStageRectangle: return @"Rectangle";
        case ShapesStageUnknownShape: return @"Unknown shape";
    }
    return @"";
}

BOOL ShapesStageIsShape(ShapesStage stage) {
    return stage == ShapesStageCircle || stage == ShapesStageSquare || stage == ShapesStageTriangle ||
        stage == ShapesStageRectangle;
}

@implementation ShapesResult
@end

// A string value, or nil when the value is missing, empty or not a string
static NSString *_Nullable NonEmptyString(id _Nullable value) {
    if (![value isKindOfClass:[NSString class]] || [(NSString *)value length] == 0) {
        return nil;
    }
    return value;
}

// A dictionary value, or nil
static NSDictionary *_Nullable DictionaryValue(id _Nullable value) {
    return [value isKindOfClass:[NSDictionary class]] ? value : nil;
}

// The text with its first letter in upper case
static NSString *CapitalizeFirst(NSString *text) {
    if (text.length == 0) {
        return text;
    }
    NSRange first = [text rangeOfComposedCharacterSequenceAtIndex:0];
    return [[[text substringWithRange:first] uppercaseString] stringByAppendingString:[text substringFromIndex:NSMaxRange(first)]];
}

@interface ShapesClient ()
@property (nonatomic, readwrite) BOOL isBusy;
@end

@implementation ShapesClient {
    NSURLSession *_session;
    NSString *_apiKeyHeader;
    NSString *_apiKey;
    NSString *_quickstartID;
}

+ (NSTimeInterval)timeout {
    return 15;
}

- (instancetype)initWithSession:(NSURLSession *)session
                       helloURL:(NSURL *)helloURL
                      shapesURL:(NSURL *)shapesURL
                   apiKeyHeader:(NSString *)apiKeyHeader
                         apiKey:(NSString *)apiKey
                   quickstartID:(NSString *)quickstartID {
    self = [super init];
    if (self) {
        _session = session;
        _helloURL = [helloURL copy];
        _shapesURL = [shapesURL copy];
        _apiKeyHeader = [apiKeyHeader copy];
        _apiKey = [apiKey copy];
        _quickstartID = [quickstartID copy];
    }
    return self;
}

- (BOOL)sayHello:(ShapesCompletion)completion {
    return [self send:self.helloURL isHello:YES completion:completion];
}

- (BOOL)getShape:(ShapesCompletion)completion {
    return [self send:self.shapesURL isHello:NO completion:completion];
}

- (BOOL)send:(NSURL *)url isHello:(BOOL)isHello completion:(ShapesCompletion)completion {
    if (self.isBusy) {
        return NO;
    }
    self.isBusy = YES;
    NSMutableURLRequest *request = [NSMutableURLRequest requestWithURL:url];
    request.timeoutInterval = ShapesClient.timeout;
    [request setValue:_apiKey forHTTPHeaderField:_apiKeyHeader];
    [request setValue:_quickstartID forHTTPHeaderField:QuickstartHeader];

    // The first result wins: the response, or the timeout. Only touched on the main queue.
    __block BOOL finished = NO;
    __block dispatch_source_t timer = nil;
    void (^finish)(ShapesResult *) = ^(ShapesResult *result) {
        if (finished) {
            return;
        }
        finished = YES;
        if (timer != nil) {
            dispatch_source_cancel(timer);
            timer = nil;
        }
        self.isBusy = NO;
        NSLog(@"%@", [ShapesClient logLineForPath:url.path result:result]);
        completion(result);
    };

    NSURLSessionDataTask *task = [_session dataTaskWithRequest:request
            completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) {
        ShapesResult *result;
        if (error != nil) {
            result = [ShapesClient resultForError:error];
        } else if ([response isKindOfClass:[NSHTTPURLResponse class]]) {
            result = [ShapesClient resultForResponse:(NSHTTPURLResponse *)response data:data isHello:isHello];
        } else {
            result = [ShapesClient noResponseWithMessage:@"The response was not an HTTP response."];
        }
        dispatch_async(dispatch_get_main_queue(), ^{
            finish(result);
        });
    }];

    // The timeout covers the whole request. The task's own timeout only starts once the Approov token fetch is
    // done, so a strict timer ends the request after 15 seconds and the late result is dropped.
    timer = dispatch_source_create(DISPATCH_SOURCE_TYPE_TIMER, 0, DISPATCH_TIMER_STRICT, dispatch_get_main_queue());
    dispatch_source_set_timer(timer, dispatch_time(DISPATCH_TIME_NOW, (int64_t)(ShapesClient.timeout * NSEC_PER_SEC)),
                              DISPATCH_TIME_FOREVER, 20 * NSEC_PER_MSEC);
    __weak NSURLSessionDataTask *weakTask = task;
    dispatch_source_set_event_handler(timer, ^{
        finish([ShapesClient timeoutResult]);
        [weakTask cancel];
    });
    dispatch_resume(timer);
    [task resume];
    return YES;
}

+ (NSString *)logLineForPath:(NSString *)path result:(ShapesResult *)result {
    return [NSString stringWithFormat:@"Shapes GET %@ %@ %@ %@", path, result.logStatus, result.code ?: @"-",
            result.requestID ?: @"-"];
}

#pragma mark - Responses

+ (ShapesResult *)resultForResponse:(NSHTTPURLResponse *)response data:(NSData *)data isHello:(BOOL)isHello {
    NSInteger status = response.statusCode;
    // Every response except /hello is JSON. A body that is not JSON counts as having no error object.
    NSDictionary *json = nil;
    if (data.length > 0) {
        json = DictionaryValue([NSJSONSerialization JSONObjectWithData:data options:0 error:nil]);
    }
    NSDictionary *error = DictionaryValue(json[@"error"]);
    NSString *requestID = NonEmptyString(error[@"request_id"]) ?:
        NonEmptyString([response valueForHTTPHeaderField:@"X-Request-ID"]);
    NSString *pill = [NSString stringWithFormat:@"%ld", (long)status];

    ShapesResult *result = [ShapesResult new];
    result.pill = pill;
    result.logStatus = pill;
    result.requestID = requestID;
    result.code = NonEmptyString(error[@"code"]);

    if (status >= 200 && status <= 299) {
        result.tone = ShapesToneOK;
        if (isHello) {
            result.stage = ShapesStageHello;
            result.title = @"Connected";
            result.body = @"The app reached shapes.approov.io.";
            return result;
        }
        result.installSignature = NonEmptyString(DictionaryValue(json[@"message_signature"])[@"install"]);
        NSString *shape = NonEmptyString(json[@"shape"]);
        NSDictionary *stages = @{ @"circle": @(ShapesStageCircle), @"square": @(ShapesStageSquare),
                                  @"triangle": @(ShapesStageTriangle), @"rectangle": @(ShapesStageRectangle) };
        NSNumber *stage = shape != nil ? stages[shape.lowercaseString] : nil;
        if (stage != nil) {
            result.stage = (ShapesStage)stage.integerValue;
            result.title = CapitalizeFirst(shape.lowercaseString);
            result.body = NonEmptyString(json[@"status"]);
        } else {
            result.stage = ShapesStageUnknownShape;
            result.title = shape ?: @"";
            result.body = @"Unknown shape";
        }
        return result;
    }

    result.stage = ShapesStageRejected;
    result.tone = ShapesToneError;
    if (status >= 500) {
        result.title = @"The server failed";
        result.hint = @"Try again. If it keeps failing, send the request ID to Approov support.";
    } else if (error != nil) {
        result.title = CapitalizeFirst(NonEmptyString(error[@"reason"]) ?: @"Request rejected");
        result.hint = NonEmptyString(error[@"hint"]);
    } else {
        result.title = NonEmptyString(json[@"status"]) ?: @"Request rejected";
        result.hint = @"Check that the URL is https://shapes.approov.io and nothing between the app and the API blocks "
            @"the request.";
    }
    return result;
}

#pragma mark - Errors

+ (ShapesResult *)resultForError:(NSError *)error {
    if ([error.domain isEqualToString:ApproovErrorDomainName]) {
        return [self resultForApproovError:error];
    }
    if ([error.domain isEqualToString:NSURLErrorDomain]) {
        switch (error.code) {
            case NSURLErrorServerCertificateUntrusted:
            case NSURLErrorServerCertificateHasBadDate:
            case NSURLErrorServerCertificateHasUnknownRoot:
            case NSURLErrorServerCertificateNotYetValid:
                // the Approov pinning check, or the platform's own certificate check, refused the connection
                return [self pinningWithMessage:error.localizedDescription];
            case NSURLErrorTimedOut:
                return [self timeoutResult];
            default:
                break;
        }
    }
    return [self noResponseWithMessage:error.localizedDescription];
}

// An error from the Approov service layer: the request was not sent
+ (ShapesResult *)resultForApproovError:(NSError *)error {
    NSString *type = NonEmptyString(error.userInfo[@"type"]);
    NSString *message = NonEmptyString(error.userInfo[@"message"]) ?: error.localizedDescription;
    if ([type isEqualToString:@"rejection"]) {
        NSMutableString *hint = [NSMutableString stringWithFormat:@"ARC: %@.",
                                 NonEmptyString(error.userInfo[@"rejectionARC"]) ?: @"none"];
        NSString *reasons = NonEmptyString(error.userInfo[@"rejectionReasons"]);
        if (reasons != nil) {
            [hint appendFormat:@" Rejection reasons: %@.", reasons];
        }
        [hint appendString:@" Send the ARC to Approov support to find out why."];
        return [self notSentWithStage:ShapesStageRejected tone:ShapesToneError
                                title:@"The device failed Approov's checks" body:message hint:hint];
    }
    if ([type isEqualToString:@"network"]) {
        return [self notSentWithStage:ShapesStageNoResponse tone:ShapesToneNetwork
                                title:@"Approov couldn't reach its service" body:message
                                 hint:@"Check that the device is online, then try again."];
    }
    return [self notSentWithStage:ShapesStageRejected tone:ShapesToneError title:@"Approov isn't set up correctly"
                             body:message
                             hint:@"Check the Approov setup steps in this quickstart's README: the config string, and "
                                  @"that the SDK starts before the first request."];
}

+ (ShapesResult *)pinningWithMessage:(NSString *)message {
    return [self notSentWithStage:ShapesStageRejected tone:ShapesToneError
                            title:@"The connection failed Approov's pinning check" body:message
                             hint:@"A proxy such as Charles or mitmproxy is intercepting the traffic, or the API's "
                                  @"certificate changed. Turn the proxy off and try again."];
}

+ (ShapesResult *)notSentWithStage:(ShapesStage)stage tone:(ShapesTone)tone title:(NSString *)title
                              body:(NSString *)body hint:(NSString *)hint {
    ShapesResult *result = [ShapesResult new];
    result.stage = stage;
    result.pill = @"Not sent";
    result.tone = tone;
    result.title = title;
    result.body = body;
    result.hint = hint;
    result.logStatus = @"not-sent";
    return result;
}

+ (ShapesResult *)timeoutResult {
    return [self noResponseWithMessage:[NSString stringWithFormat:@"The request timed out after %.0f seconds.",
                                        ShapesClient.timeout]];
}

+ (ShapesResult *)noResponseWithMessage:(NSString *)message {
    ShapesResult *result = [ShapesResult new];
    result.stage = ShapesStageNoResponse;
    result.pill = @"No response";
    result.tone = ShapesToneNetwork;
    result.title = @"Couldn't reach the server";
    result.body = message;
    result.hint = @"Check that the device is online and the URL is https://shapes.approov.io. A proxy can also cause "
        @"this.";
    result.logStatus = @"no-response";
    return result;
}

@end
