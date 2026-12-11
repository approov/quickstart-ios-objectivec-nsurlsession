# Shapes Example

This quickstart is written specifically for native iOS apps that are written in ObjectiveC for making the API calls that you wish to protect with Approov. This quickstart provides a step-by-step example of integrating Approov into an app using a simple `Shapes` example that shows a geometric shape based on a request to an API backend that can be protected with Approov.

## WHAT YOU WILL NEED
* Access to a trial or paid Approov account
* The `approov` command line tool [installed](https://approov.io/docs/latest/approov-installation/) with access to your account
* [Xcode](https://developer.apple.com/xcode/) version 27 installed (version 27.2 is used in this guide)
* The contents of this repo
* An Apple mobile device or simulator with iOS 15 or higher
* CocoaPods [installed](https://cocoapods.org) (you must use version 1.9+ which offers support for xcframeworks)

## RUNNING THE SHAPES APP WITHOUT APPROOV

Open the `ApproovShapes.xcodeproj` project in the `shapes-app/ApproovShapes` folder using `File->Open` in Xcode. Ensure the `ApproovShapes` project is selected at the top of Xcode's project explorer panel.

Select your codesigning certificate in the `Signing & Capabilities` tab and run the application on your preferred device. Note that if you have difficulties codesigning the application, change the `Bundle identifier` in the `General` tab to contain a unique prefix.

![Codesign App](readme-images/codesign-app.png)

> The sample targets iOS 15 or later and loads Main.storyboard through its scene configuration.

Once the application is running you will see the Shapes screen:

<p>
    <img src="readme-images/app-startup.png" width="256" title="Shapes App Startup">
</p>

The protection meter at the top shows which checks the shapes endpoint makes. It reads the path of `shapesEndpoint` in `ViewController.m`, so it changes as you follow this guide. On `/v1/shapes` only the API key segment is filled.

Tap `Say hello` and you should see this:

<p>
    <img src="readme-images/hello-okay.png" width="256" title="Hello Okay">
</p>

This checks the connectivity by connecting to the endpoint `https://shapes.approov.io/hello`. Now tap `Get shape` and you will see this (or a different shape):

<p>
    <img src="readme-images/shape.png" width="256" title="Shape">
</p>

This contacts `https://shapes.approov.io/v1/shapes` to get the name of a random shape. This endpoint is protected with an API key that is built into the code, and therefore can be easily extracted from the app.

The card under the shape shows the HTTP status, the API's reason and hint when a request is rejected, and the start of the request ID. The copy button copies the full request ID. The app also logs one line for each result, which you can paste into a support ticket:

```
Shapes GET /v1/shapes 200 - 3f0d6c1e-8a4b-4c7e-9a52-0b6f1d2e7c91
```

Every request sends an `X-Approov-Quickstart` header that names this quickstart, so Approov can see which quickstarts are used.

The code you change in this guide is all in `ViewController.m`. The screen is in `ShapesView.m` and the files it uses (`ProtectionView.m`, `ShapeStageView.m`, `ResultCardView.m` and `Theme.m`). `ShapesClient.m` makes the requests and explains each result. You do not need to change those files.

The subsequent steps of this guide show you how to provide better protection, either using an Approov token or by migrating the API key to become an Approov managed secret.

## ADD THE APPROOV SDK AND THE APPROOV SERVICE NSURLSESSION

Get the latest Approov SDK by using `CocoaPods`. The `Podfile` configuration file is located in the `shapes-app/ApproovShapes` directory. It contains `approov-service-nsurlsession` 3.7.0 and the Approov SDK 3.7.0 that it uses. The `approov-service-nsurlsession` is actually an open source wrapper layer that allows you to easily use Approov with `NSURLSession`. The CocoaPods trunk does not have version 3.7.0 of either pod, so the `Podfile` takes both from GitHub:

```
pod 'approov-service-nsurlsession', :git => 'https://github.com/approov/approov-service-nsurlsession.git', :tag => '3.7.0'
pod 'approov-ios-sdk', :git => 'https://github.com/approov/approov-ios-sdk.git', :tag => '3.7.0'
```

Install the dependency by executing this in the `shapes-app/ApproovShapes` directory:

```
$ pod install
Analyzing dependencies
Pre-downloading: `approov-ios-sdk` from `https://github.com/approov/approov-ios-sdk.git`, tag `3.7.0`
Pre-downloading: `approov-service-nsurlsession` from `https://github.com/approov/approov-service-nsurlsession.git`, tag `3.7.0`
Downloading dependencies
Installing approov-ios-sdk (3.7.0)
Installing approov-service-nsurlsession (3.7.0)
Installing swift-http-structured-headers (1.4.0)
Generating Pods project
Integrating client project
Pod installation complete! There are 2 dependencies from the Podfile and 3 total pods installed.
```

The Approov SDK and `approov-service-nsurlsession` are now included as dependencies in your project. `swift-http-structured-headers` is used by the service layer for message signing.

> **IMPORTANT:** Close the project in Xcode and open `ApproovShapes.xcworkspace` instead. From this point on, always use the workspace.

## ENSURE THE SHAPES API IS ADDED

In order for Approov tokens to be generated for `https://shapes.approov.io/v3/shapes` it is necessary to inform Approov about it:

```
approov api -add shapes.approov.io
```

Approov tokens for this domain will be automatically signed with the specific secret for this domain, rather than the normal one for your account.

## MODIFY THE APP TO USE APPROOV

The `approov-service-nsurlsession` includes the definition and implementation of the `ApproovNSURLSession` class. Import the `ApproovNSURLSession.h` header so we can use its definitions in the `ApproovShapes` project. Uncomment the import statement in `ViewController.m`:

```ObjectiveC
// *** UNCOMMENT THE LINE BELOW TO USE APPROOV
#import "ApproovNSURLSession.h"
```

Now you need to replace `NSURLSession` with `ApproovNSURLSession` and initialize the ApproovService using the appropriate configuration string. The Approov SDK needs a configuration string to identify the account associated with the app. You will have received this in your Approov onboarding email (it will be something like `#123456#K/XPlLtfcwnWkzv99Wj5VmAxo4CrU267J1KlQyoz8Qo=`). Find the `viewDidLoad` method. Comment out the line that creates the plain `NSURLSession`, and uncomment the lines below it by removing the `/*` and `*/`:

```ObjectiveC
// *** COMMENT THE LINE BELOW TO USE APPROOV
//defaultSession = [NSURLSession sessionWithConfiguration:NSURLSessionConfiguration.defaultSessionConfiguration];

// *** UNCOMMENT THE LINES BELOW TO USE APPROOV
NSError* error;
[ApproovService initialize:@"<enter-your-config-string-here>" error:&error];
if (error != nil) {
    NSLog(@"Approov initialization failed: %@", error.localizedDescription);
}
defaultSession = [ApproovNSURLSession sessionWithConfiguration:NSURLSessionConfiguration.defaultSessionConfiguration];
```

Replace `<enter-your-config-string-here>` with your configuration string.

Lastly, make sure we are using the Approov protected endpoint for the shapes server. Uncomment the line below the comment (commenting the previous definition):

```ObjectiveC
// *** UNCOMMENT THE LINE BELOW FOR APPROOV API PROTECTION
NSString* shapesEndpoint = @"https://shapes.approov.io/v3/shapes";
```

The `ApproovNSURLSession` class adds the `Approov-Token` header and also applies pinning for the connections to ensure that no Man-in-the-Middle can eavesdrop on any communication being made. The `Approov-Token` header is checked by the server at `https://shapes.approov.io/v3/shapes` (along with the API key) and if the validity of the token is verified, a shape should be displayed.

## ADD YOUR SIGNING CERTIFICATE TO APPROOV

You should add the signing certificate used to sign apps. These are available in your Apple development account portal. Go to the initial screen showing program resources:

![Apple Program Resources](readme-images/program-resources.png)

Click on `Certificates` and you will be presented with the full list of development and distribution certificates for the account. Click on the certificate being used to sign applications from your particular Xcode installation and you will be presented with the following dialog:

![Download Certificate](readme-images/download-cert.png)

Now click on the `Download` button and a file with a `.cer` extension is downloaded, e.g. `development.cer`. Add it to Approov with:

```
approov appsigncert -add development.cer -autoReg
```

This ensures that any app signed with the certificate will be recognized by Approov.

If it is not possible to download the correct certificate from the portal then it is also possible to [add app signing certificates from the app](https://approov.io/docs/latest/approov-usage-documentation/#adding-apple-app-signing-certificates-from-app).

> **IMPORTANT:** Apps built to run on the iOS simulator are not code signed and thus auto-registration does not work for them. In this case you can consider [forcing a device ID to pass](https://approov.io/docs/latest/approov-usage-documentation/#forcing-a-device-id-to-pass) to get a valid attestation.

## RUNNING THE SHAPES APP WITH APPROOV

Run the app (without any debugger attached) and tap `Get shape`. You should now see this (or another shape):

<p>
    <img src="readme-images/shape-approoved.png" width="256" title="Shape Approoved">
</p>

This means that the app is getting a validly signed Approov token to present to the shapes endpoint. The protection meter now fills the API key and Approov segments.

## ADD MESSAGE SIGNING

Approov can also sign each request with a key that is unique to the app install, so the backend knows the request was not changed on the way. This is [installation message signing](https://docs.approov.io/operations/message-signing/installation/). The endpoint `https://shapes.approov.io/v5/shapes` checks the signature as well as the Approov token and the API key.

The backend can check the install signature only if the Approov token carries the install public key. Turn that on for your account:

```
approov policy -setInstallPubKey on
```

> Note that this command requires an [admin role](https://approov.io/docs/latest/approov-usage-documentation/#account-access-roles).

In `ViewController.m`, use the v5 endpoint. Uncomment this line and comment out the v3 line:

```ObjectiveC
// *** UNCOMMENT THE LINE BELOW FOR APPROOV INSTALLATION MESSAGE SIGNING
NSString* shapesEndpoint = @"https://shapes.approov.io/v5/shapes";
```

Then, in `viewDidLoad`, uncomment the line that turns on message signing. It comes after `initialize`, because `initialize` resets the service layer's settings:

```ObjectiveC
// *** UNCOMMENT THE LINE BELOW TO USE APPROOV INSTALLATION MESSAGE SIGNING
[ApproovService setMessageSigningMode:ApproovMessageSigningModeInstall];
```

Run the app and tap `Get shape`. You should see this (or another shape):

<p>
    <img src="readme-images/shape-signed.png" width="256" title="Shape Signed">
</p>

All three segments of the protection meter are filled, and the card shows the request ID. The meter fills the Signature segment only after the API reports a valid install signature. If message signing is off for your account, the API still returns a shape, and the meter says that the requests are not signed.

## WHAT IF I DON'T GET SHAPES

If you still don't get a valid shape then there are some things you can try. Remember this may be because the device you are using has some characteristics that cause rejection for the currently set [Security Policy](https://approov.io/docs/latest/approov-usage-documentation/#security-policies) on your account:

* Read the card. It shows the API's reason and a "What to check" hint. If Approov stopped the request before it was sent, the pill says "Not sent" and the card says why.
* Ensure that the version of the app you are running is signed with the correct certificate.
* Look at the [`syslog`](https://developer.apple.com/documentation/os/logging) output from the device. The `Shapes GET` line gives the status, the API's error code and the request ID. Errors from the service layer start with `ApproovService:`. To see the [loggable form](https://approov.io/docs/latest/approov-usage-documentation/#loggable-tokens) of each Approov token, call `[ApproovService setLoggingLevel:ApproovLogLevelDebug];` after `initialize`.
* Use `approov metrics` to see [Live Metrics](https://approov.io/docs/latest/approov-usage-documentation/#metrics-graphs) of the cause of failure.
* You can use a debugger or simulator and get valid Approov tokens on a specific device by ensuring you are [forcing a device ID to pass](https://approov.io/docs/latest/approov-usage-documentation/#forcing-a-device-id-to-pass). As a shortcut, you can use the `latest` as discussed so that the `device ID` doesn't need to be extracted from the logs or an Approov token.
* Also, you can use a debugger and get valid Approov tokens on any device if you [mark the signing certificate as being for development](https://approov.io/docs/latest/approov-usage-documentation/#development-app-signing-certificates).
* Check the `NSError` from `initialize`. It is written to the log as `Approov initialization failed`.

## SHAPES APP WITH SECRETS PROTECTION

This section provides an illustration of an alternative option for Approov protection if you are not able to modify the backend to add an Approov Token check. We are still going to be using `https://shapes.approov.io/v1/shapes` that simply checks for an API key, so please change the code so it points to `https://shapes.approov.io/v1/shapes`.

The `apiSecretKey` variable should also be changed to `shapes_api_key_placeholder`, removing the actual API key out of the code:

```ObjectiveC
// *** UNCOMMENT THE LINE BELOW IF USING APPROOV SECRETS PROTECTION
NSString* apiSecretKey = @"shapes_api_key_placeholder";
```

You must inform Approov that it should map `shapes_api_key_placeholder` to `yXClypapWNHIifHUWmBIyPFAm` (the actual API key) in requests as follows:

```
approov secstrings -addKey shapes_api_key_placeholder -predefinedValue yXClypapWNHIifHUWmBIyPFAm
```

> Note that this command requires an [admin role](https://approov.io/docs/latest/approov-usage-documentation/#account-access-roles).

Next we need to inform Approov that it needs to substitute the placeholder value for the real API key on the `Api-Key` header. Uncomment this line in `viewDidLoad` in `shapes-app/ApproovShapes/ApproovShapes/ViewController.m`:

```ObjectiveC
// *** UNCOMMENT THE LINE BELOW TO USE APPROOV SECRETS PROTECTION
[ApproovService addSubstitutionHeader:apiKeyHeader requiredPrefix:@""];
```

This processes the headers and replaces in the actual API key as required.

Build and run and tap `Get shape`. You should now see this (or another shape):

<p>
    <img src="readme-images/shape.png" width="256" title="Shape">
</p>

This means that the app is able to access the API key, even though it is no longer embedded in the app code, and provide it to the shapes request.

If the app does not pass attestation, the service layer sends the status name, such as `REJECTED`, in place of the API key. The card then shows the API's `api_key_invalid` error.
