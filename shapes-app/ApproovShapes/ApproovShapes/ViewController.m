// MIT License
//
// Copyright (c) 2016-present, Critical Blue Ltd.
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


#import "ViewController.h"
#import "ShapesClient.h"
#import "ShapesView.h"

// *** STEP 4: UNCOMMENT THE LINE BELOW TO ADD APPROOV ***
//#import "ApproovNSURLSession.h"

@interface ViewController ()
@property (strong, nonatomic) ShapesClient *shapesClient;
@end

@implementation ViewController

// Hello URL endpoint
NSString* helloEndpoint = @"https://shapes.approov.io/hello";

// Header name holding Api-Key value
NSString* apiKeyHeader = @"Api-Key";

// Sent on every request in the X-Approov-Quickstart header
NSString* quickstartID = @"quickstart-ios-objectivec-nsurlsession";

// session to be used for requests
NSURLSession* defaultSession;

// STEP 7: change v1 to v3. STEP 8: change v3 to v5. STEP 9: change back to v1.
NSString* shapesEndpoint = @"https://shapes.approov.io/v1/shapes";

// STEP 9: replace the API key with shapes_api_key_placeholder
NSString* apiSecretKey = @"yXClypapWNHIifHUWmBIyPFAm";

- (void)viewDidLoad {
    [super viewDidLoad];

    // *** STEP 4: UNCOMMENT THE LINES BELOW AND ADD YOUR CONFIG STRING ***
    //NSError* error = nil;
    //[ApproovService initialize:@"<enter-your-config-string-here>" error:&error];
    //if (error != nil) {
    //    NSLog(@"Approov initialization failed: %@", error.localizedDescription);
    //}

    // *** STEP 5: UNCOMMENT THE LINE BELOW AND ADD YOUR DEV KEY ***
#if DEBUG
    //[ApproovService setDevKey:@"<enter-your-dev-key-here>"];
#endif

    // *** STEP 6: COMMENT OUT THE LINE BELOW ***
    defaultSession = [NSURLSession sessionWithConfiguration:NSURLSessionConfiguration.defaultSessionConfiguration];

    // *** STEP 6: UNCOMMENT THE LINE BELOW TO SEND REQUESTS THROUGH APPROOV ***
    //defaultSession = [ApproovNSURLSession sessionWithConfiguration:NSURLSessionConfiguration.defaultSessionConfiguration];

    // *** STEP 8: UNCOMMENT THE LINE BELOW TO SIGN EACH REQUEST ***
    //[ApproovService setMessageSigningMode:ApproovMessageSigningModeInstall];

    // *** STEP 9: UNCOMMENT THE LINE BELOW TO PROTECT THE API KEY ***
    //[ApproovService addSubstitutionHeader:apiKeyHeader requiredPrefix:nil];

    // Set up the screen (see ShapesView.m)
    [self.shapesView configureWithSubtitle:@"Objective-C · NSURLSession" shapesPath:self.shapesClient.shapesURL.path];
    [self.shapesView.helloButton addTarget:self action:@selector(checkHello:) forControlEvents:UIControlEventTouchUpInside];
    [self.shapesView.shapeButton addTarget:self action:@selector(checkShape:) forControlEvents:UIControlEventTouchUpInside];
}

// The screen, from Main.storyboard
- (ShapesView *)shapesView {
    return (ShapesView *)self.view;
}

// The client that makes the requests and reads the results (see ShapesClient.m). It is created on first use, after
// viewDidLoad has set up defaultSession.
- (ShapesClient *)shapesClient {
    if (_shapesClient == nil) {
        _shapesClient = [[ShapesClient alloc] initWithSession:defaultSession
                                                     helloURL:[NSURL URLWithString:helloEndpoint]
                                                    shapesURL:[NSURL URLWithString:shapesEndpoint]
                                                 apiKeyHeader:apiKeyHeader
                                                       apiKey:apiSecretKey
                                                 quickstartID:quickstartID];
    }
    return _shapesClient;
}

// check unprotected hello endpoint
- (IBAction)checkHello:(id)sender {
    BOOL started = [self.shapesClient sayHello:^(ShapesResult *result) {
        [self.shapesView showResult:result];
    }];
    if (started) {
        [self.shapesView showLoadingPath:self.shapesClient.helloURL.path fromButton:self.shapesView.helloButton];
    }
}

// check shapes endpoint
- (IBAction)checkShape:(id)sender {
    BOOL started = [self.shapesClient getShape:^(ShapesResult *result) {
        [self.shapesView showResult:result];
    }];
    if (started) {
        [self.shapesView showLoadingPath:self.shapesClient.shapesURL.path fromButton:self.shapesView.shapeButton];
    }
}

@end
