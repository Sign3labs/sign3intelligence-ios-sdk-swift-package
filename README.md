# Sign3 SDK Integration Guide for iOS

The Sign3 SDK is an iOS-based fraud prevention toolkit designed to assess device security, detecting potential risks such as jailbroken devices, app tampering, VPN connections, or screen mirroring and much more. Providing insights into the device's safety, it enhances security measures against fraudulent activities and ensures a robust protection system. 

<br>

## Recommended
- iOS 15.0 or higher
- [Access WiFi Information entitlement](https://developer.apple.com/documentation/bundleresources/entitlements/com_apple_developer_networking_wifi-info) 
- [Location permission](https://developer.apple.com/documentation/corelocation/)
- [iCloud](https://developer.apple.com/documentation/CloudKit)

> __NOTE:__ If the listed permissions are unavailable for the application, the corresponding values will not be collected, potentially limiting the reliability of Device Intelligence. We recommend enabling as many permissions as possible based on your use case to enhance the accuracy and completeness of the data collected.

<br>

## Installation

#### Using CocoaPods

1. To integrate Sign3Intelligence into your Xcode project using CocoaPods, specify it in your Podfile
2. Checkout the [latest_version](https://github.com/Sign3labs/sign3intelligence-ios-sdk-swift-package/tree/main?tab=readme-ov-file#changelog)
```
pod 'Sign3Intelligence', '~> <latest_version>'
```

#### Using Swift package manager

URL for the repository: https://github.com/Sign3labs/sign3intelligence-ios-sdk-swift-package

<br>

## Integration

The SDK can be imported like any other library:

### For Swift
``` swift
import Sign3Intelligence
```

### For Objective-C
``` objective-c
#import "Sign3Intelligence/Sign3Intelligence-Swift.h"
```

<br>

## Initializing the SDK

1. Initialize the SDK in your **AppDelegate** class within the **application(_:didFinishLaunchingWithOptions:)** method.
2. Use the ClientID and Client Secret shared with the credentials document.

### For Swift
``` swift
if #available(iOS 15.0, *) {
    let options = Options.OptionBuilder()
        .setClientId("<SIGN3_CLIENT_ID>")
        .setClientSecret("<SIGN3_CLIENT_SECRET>")
        .setEnvironment(Environment.PROD) // For Prod: Environment.PROD, For Dev: Environment.DEV
        .build()

    Sign3SDK.getInstance().initAsync(options: options){isInitialize in
        // To check if the SDK is initialized correctly or not
    }
}
```

### For Objective-C
``` objective-c
if #available(iOS 15.0, *) {
    OptionBuilder *builder = [[OptionBuilder alloc] init];
    builder = [builder setClientId:@"<SIGN3_CLIENT_ID>"];
    builder = [builder setClientSecret:@"<SIGN3_CLIENT_SECRET>"];
    builder = [builder setEnvironment:EnvironmentPROD];
    Options *options = [builder build];

    [[Sign3SDK getInstance] initAsyncWithOptions:options completion:^(
        BOOL isInitialize
    ) {
        // Handle initialization result
        NSLog(@"TAG_Initialization status: %@", isInitialize ? @"YES" : @"NO");
    }];
}
```

<br>

## Optional Parameters
1.    You can add optional parameters like UserId, Phone Number, etc., at any time and update the instance of Sign3Intelligence.
3. Once the options are updated, they get reset. Clients need to explicitly update the options again to ingest them, or else the default value of OTHERS in userEventType will be sent to the backend.
4. You need to call **getIntelligence()** function whenever you update the options.
5. To update the Sign3Intelligence instance with optional parameters, including additional attributes, you can use the following examples.

### For Swift
``` swift
if #available(iOS 15.0, *) {
    Sign3SDK.getInstance().updateOptions(updateOption:  UpdateOption.Builder()
        .setPhoneNumber("1234567890")
        .setUserId("12345")
        .setPhoneInputType(PhoneInputType.GOOGLE_HINT)
        .setOtpInputType(OtpInputType.AUTO_FILLED)
        .setUserEventType(UserEventType.TRANSACTION)
        .setMerchantId("1234567890")
        .setAdditionalAttributes(
            ["SIGN_UP_TIMESTAMP": String(Date().timeIntervalSince1970 * 1000),
             "SIGNUP_METHOD": "PASSWORD",
             "REFERRED_BY": "UserID",
             "PREFERRED_LANGUAGE": "English"
            ]
    ).build())
}
```

### For Objective-C
``` objective-c
if #available(iOS 15.0, *) {
    UpdateOptionBuilder *builder = [[UpdateOptionBuilder alloc] init];
    builder = [builder setPhoneNumber:@"1234567890"];
    builder = [builder setUserId:@"vy53jbdg8"];
    builder = [builder setPhoneInputType:PhoneInputTypeMANUAL];
    builder = [builder setOtpInputType:OtpInputTypeCOPY_PASTED];
    builder = [builder setUserEventType:UserEventTypeLOGIN];
    builder = [builder setMerchantId:@"1234567890"];
    NSDictionary *additionalAttributes = @{
        @"SIGN_UP_TIMESTAMP": [NSString stringWithFormat:@"%f", [[NSDate date] timeIntervalSince1970] * 1000],
        @"SIGNUP_METHOD": @"PASSWORD",
        @"REFERRED_BY": @"UserID",
        @"PREFERRED_LANGUAGE": @"English"
    };
    builder = [builder setAdditionalAttributes:additionalAttributes];
    UpdateOption *updateOption = [builder build];
    [[Sign3SDK getInstance] updateOptionsWithUpdateOption:updateOption];
}
```

<br>

## Get Session ID

1. The Session ID is the unique identifier of a user's app session and serves as a reference point when retrieving the device result for that session.
2. The Session ID follows the OS lifecycle management, in line with industry best practices. This means that a user's session remains active as long as the device maintains it, unless the user terminates the app or the device runs out of memory and has to kill the app.

### For Swift

 ```swift
if #available(iOS 15.0, *) {
    let sessionId = Sign3SDK.getInstance().getSessionId()
}
```

### For Objective-C

 ```objective-c
if #available(iOS 15.0, *) {
    NSString *sessionId = [[Sign3SDK getInstance] getSessionId];
}
```

<br>

## Screen Capture Protection

  1. Use **protectScreenCapture()** to keep a screen out of screenshots and screen recordings. Pass the view controller of the screen you want to protect. Protection applies only while that screen is showing. Other screens of your app are
  not affected.
  2. Use **stopScreenCaptureProtection()** with the same view controller to remove the protection.

  ### For Swift
  ``` swift
  // Start protecting this screen
  Sign3SDK.getInstance().protectScreenCapture(self)

  // Stop protecting this screen
  Sign3SDK.getInstance().stopScreenCaptureProtection(self)
  ```
  ### For Objective-C
  ``` objective-c
  // Start protecting this screen
  [[Sign3SDK getInstance] protectScreenCapture:self];

  // Stop protecting this screen
  [[Sign3SDK getInstance] stopScreenCaptureProtection:self];
  ```

<br>

## Behavioural Biometrics
The Behavioural biometrics feature measures how a user interacts with your app and returns behavioural insights you
can act on — drift between the same user's sessions, differences across distinct users, typing rhythm, typing
consistency and similar indicators. These insights help you tell a genuine returning user apart from someone else
operating the account, surfacing account takeover, automation and other suspicious activity.

### StartAnalyzingBehaviour

- Use this method to start capturing the user’s behavioural data.
- Call it at the point in your app where you want to track interactions, such as on a specific screen
  or during flows like login, signup, or payment.
- The function returns a capture ID for detailed insights tracking.

### For Swift

```swift
Sign3SDK.getInstance().startAnalyzingBehaviour()
```

### For Objective-C

```objc
[[Sign3SDK getInstance] startAnalyzingBehaviour];
```

### StopAnalyzingBehaviour

- Use the function below to safely halt behavioural data collection.
- Manually stop tracking at the appropriate point, such as after a user completes login, signup, or
  payment.
- The SDK continues collecting data until you explicitly stop it.
- Data collection will automatically stop if the app is killed, but it is recommended to stop it
  manually.

### For Swift

```swift
Sign3SDK.getInstance().stopAnalyzingBehaviour()
```

### For Objective-C

```objc
[[Sign3SDK getInstance] stopAnalyzingBehaviour];
```

### Set Capture Context

- Use this method to label a behavioural capture with a name and, optionally, your own custom
  attributes, so the session can be identified in insights and reports.
- The capture context accepts two types of fields:
    - `name` — a short label for the flow or screen being captured (e.g. `login`, `add_card`,
      `payment`). This field is required.
    - `attributes` — an optional `[String: String]` of your own key–value pairs carrying extra detail
      about the capture.
- Call it before `startAnalyzingBehaviour()` to label the capture from the very beginning.
- You can also set multiple contexts between `startAnalyzingBehaviour()` and
  `stopAnalyzingBehaviour()`, and the capture context is not carried over to the next capture — call
  `setCaptureContext()` again for every capture you want labelled.

### For Swift

```swift
Sign3SDK.getInstance().setCaptureContext(name: "login", attributes: nil)
```

```swift
Sign3SDK.getInstance().setCaptureContext(
    name: "add_card",
    attributes: [
        "card_type": "credit",
        "entry_mode": "manual",
        "attempt_number": "2"
    ]
)
```

### For Objective-C

```objc
[[Sign3SDK getInstance] setCaptureContextWithName:@"login" attributes:nil];
```

```objc
[[Sign3SDK getInstance] setCaptureContextWithName:@"add_card"
                                       attributes:@{
    @"card_type": @"credit",
    @"entry_mode": @"manual",
    @"attempt_number": @"2"
}];
```

<br>

## Rule Action Dialog

1. The Rule Action Dialog is a ready-made security dialog that the SDK builds from the **ruleAction** returned in the intelligence response. It warns the user, or restricts them from continuing, when a rule is triggered on the device.
2. By default, the SDK shows its own default dialog. If you want the dialog to match your app theme use **createRuleActionDialog()** on the main thread with the IntelligenceResponse received in **onSuccess**, pass a **Sign3RuleActionDialogTheme**, and present the view controller it returns.
3. A rule can have one of two actions:
      - **Warning**: The user can skip the dialog and continue with the app flow.
      - **Restricted**: The user cannot skip the dialog, and the app is closed 5 seconds after the dialog is shown. This duration is configurable; contact the Sign3 team to change it.

### For Swift
``` swift
let theme = Sign3RuleActionDialogTheme()
theme.surfaceColor = .white
theme.titleColor = UIColor(red: 0x23 / 255, green: 0x23 / 255, blue: 0x23 / 255, alpha: 1)
theme.messageColor = UIColor(red: 0x2C / 255, green: 0x2C / 255, blue: 0x2C / 255, alpha: 1)
theme.appTileColor = UIColor(red: 0xF7 / 255, green: 0xF8 / 255, blue: 0xF9 / 255, alpha: 1)
theme.restrictedColor = UIColor(red: 0xF4 / 255, green: 0x43 / 255, blue: 0x36 / 255, alpha: 1)
theme.warningColor = UIColor(red: 0x62 / 255, green: 0x00 / 255, blue: 0xEE / 255, alpha: 1)
theme.restrictedButtonTextColor = .white
theme.warningButtonTextColor = .black

if let dialog = Sign3SDK.getInstance().createRuleActionDialog(response: response, theme: theme) {
    present(dialog, animated: true)
}
```

### For Objective-C
``` objective-c
Sign3RuleActionDialogTheme *theme = [[Sign3RuleActionDialogTheme alloc] init];
theme.surfaceColor = [UIColor secondarySystemBackgroundColor];
theme.titleColor = [UIColor labelColor];
theme.messageColor = [UIColor secondaryLabelColor];
theme.restrictedColor = [UIColor systemRedColor];
theme.warningColor = [UIColor systemOrangeColor];
theme.restrictedButtonTextColor = [UIColor whiteColor];
theme.warningButtonTextColor = [UIColor whiteColor];

UIViewController *dialog = [[Sign3SDK getInstance] createRuleActionDialogWithResponse:response
                                                                                theme:theme];
if (dialog) {
    [self presentViewController:dialog animated:YES completion:nil];
}
```

<br>

## Fetch Device Intelligence Result

1. To fetch the device intelligence data refer to the following code snippet.
2. Create a class that inherits from IntelligenceResponseListener and override the onSuccess and onError methods. Create an instance of the Sign3 class. Pass the instance to the getIntelligence method.
3. IntelligenceResponse and IntelligenceError models are exposed by the SDK.

 ### For Swift
``` swift
if #available(iOS 15.0, *) {
    Sign3SDK.getInstance().getIntelligence(listener: Sign3())
    
    class Sign3: IntelligenceResponseListener{
        
        func onSuccess(response: IntelligenceResponse) {
            if let jsonString = response.toJson() {
                DispatchQueue.main.async {
                    // Do something with the response
                }
            }
        }
        
        func onError(error: IntelligenceError) {
            // Something went wrong, handle the error message
        }
    }
}
```

 ### For Objective-C
``` objective-c
if #available(iOS 15.0, *) {
    Sign3 *listener = [[Sign3 alloc] init];
    [[Sign3SDK getInstance] getIntelligenceWithListener:self.listener];
    
    @interface Sign3 : NSObject <IntelligenceResponseListener>
    @end
    
    @implementation Sign3
    
    - (void)onErrorWithError:(IntelligenceError * _Nonnull)error {
        // Something went wrong, handle the error message
    }
    
    - (void)onSuccessWithResponse:(IntelligenceResponse * _Nonnull)response {
        dispatch_async(dispatch_get_main_queue(), ^{
            // Do something with the response
        });
    }
    @end
}
```

<br>

## Sample Device Result Response

### Successful Intelligence Response

```response
{
    "deviceRiskScore": 49.83302,
    "geoSpoofed": true,
    "vpn": false,
    "hooking": true,
    "appAnalytics": {
        "affinity": {
            "entertainment": 0.5
        }
    },
    "simulator": true,
    "proxy": false,
    "newDevice": true,
    "factoryReset": false,
    "sessionRiskScore": 63.636364,
    "clientUserIds": [],
    "ip": "106.194.108.233",
    "jailbroken": false,
    "requestId": "1b1459a5-bc57-45c7-8a24-4a8fbde6777d",
    "gpsLocation": {
        "longitude": 72.8561644,
        "latitude": 19.0176147,
        "altitude": 87.0239993,
        "featureName": "B1, Road Number 19",
        "countryCode": "IN",
        "postalCode": "400031",
        "address": "B1, Road Number 19, Mumbai, Maharashtra, 400031, India",
        "countryName": "India",
        "locality": "Mumbai",
        "subLocality": "Wadala West",
        "subAdminArea": "Mumbai",
        "adminArea": "Maharashtra"
    },
    "deviceId": "872dcb31-7a38-426d-8a66-88bb70024a80",
    "ipDetails": {
        "isp": "Patna (Police Colony)",
        "asn": "45609",
        "fraudScore": 0,
        "city": "Patna (Police Colony)",
        "region": "Patna (Police Colony)",
        "longitude": 85.0818,
        "country": "Patna (Police Colony)",
        "latitude": 25.5819
    },
    "sessionId": "02430cb5-84b9-4750-b48e-08a2dcf0814d",
    "cloned": true,
    "deviceMeta": {
        "cpuType": "ARM64 CPU",
        "product": "iPhone 7""iOSVersion": "18.2",
        "iOSVersion": "18.2",
        "totalRAM": "9.42 GB",
        "brand": "Apple",
        "model": "iPhone",
        "storageAvailable": "62949584896",
        "screenResolution": "1320x2868",
        "storageTotal": "494384795648"
    },
    "ruleAction": {
        "action": "warning/restricted",
        "name": "VPN enabled",
        "description": "A VPN connection was detected on this device.",
        "message": "For security reasons, please disable your VPN and try again."
    },
    "factoryResetTime": 1746337162,
    "appTampering": true,
    "mirroredScreen": false,
    "harmfulAppDetected": false,
    "unsecuredWifi": false,
    "blacklistedDevice": false,
    "remoteAppProviders": false,
    "remoteAppProvidersCount": -1
    "riskScores": {
        "sessionRiskScore": 61.2,
        "deviceRiskScore": 22.0,
        "behaviouralRiskScore": 58,
        "automationRiskScore": 6,
        "socialEngineeringRiskScore": 42,
        "accountTakeoverRiskScore": 42
    },
    "behaviourInsights": {
        "behaviouralAnomaly": "High",
        "copyPasteAnomaly": "Low",
        "pasteCount": 2,
        "autofillCount": 1,
        "suspiciousTouchPattern": false,
        "suspiciousKeypressPattern": false,
        "suspiciousFormFillout": false,
        "suspiciousDeviceMotion": false,
        "potentialCoachedInteraction": true
    },
    "riskReasonCodes": [
        "ACTIVE_CALL_DURING_ENTRY",
        "REMOTE_ACCESS_APP_PRESENT"
    ]
}
```

### Error Response

```error
{
  "requestId": "53D0BD3F-9D30-472E-91E1-27F8D6962404",
  "errorMessage": "Sign3 Server Error"
}
```

<br>

## Intelligence Response

The intelligence response includes the following keys:

- **sessionId**: A Session ID uniquely tracks an app session until it's closed or killed.
- **requestId**: A unique identifier for the specific request.
- **newDevice**: Indicates if the device is new.
- **deviceId**: A unique identifier for the device.
- **vpn**: Indicates whether a VPN is active on the device.
- **proxy**: Indicates whether a proxy server is in use.
- **simulator**: Indicates if the app is running on an emulator.
- **mirroredScreen**: Indicates if the device's screen is being mirrored.
- **cloned**: Indicates if the user is using a cloned instance of the app.
- **geoSpoofed**: Indicates if the device's location is being faked.
- **jailbroken**: Indicates if the device has been modified for root access.
- **sessionRiskScore**: A score representing the risk level of the session.
- **hooking**: Indicates if the app has been altered by malicious code.
- **factoryReset**: Indicates if a suspicious factory reset has been performed.
- **appTampering**: Indicates if the app has been modified in an unauthorized way.
- **clientUserIds**: An array of user IDs assigned by the client that a device has seen till now.
- **gpsLocation**: Details of the device's current GPS location, including latitude, longitude, and address information.
- **ip**: The current IP address of the device.
- **ipDetails**: Object added to capture ip related information and fraudScore related to ip address.
- **deviceRiskScore**: The risk score of the device. Note: sessionRiskScore is derived from the latest state of the device but deviceRiskScore also factors in the historical state of the device (whether a device was rooted in any of the past sessions).
- **additionalData**: Reserved for any extra or custom data not present in the IntelligenceResponse, providing a customized response based on specific requirements.
- **deviceMeta**: Contains all device-related information such as brand, model, screen resolution, total storage, etc.  
- **appAnalytics**: An object containing an affinity field, which holds key-value pairs where each key is a category (e.g., entertainment, tech, gaming), and the value is a floating-point number between 0 and 1 representing the user's affinity score for that category. Higher scores indicate stronger interest, and lower scores suggest less interest. These scores are based on the apps installed on the user's device.
- **ruleAction**: Returns the triggered rule details along with the recommended action (e.g., allow, warn, block), enabling the app to take immediate action based on the specific rule that was fired.
- **riskScores**: Key-value pairs containing the full set of risk scores computed for the session, providing a breakdown beyond the top-level sessionRiskScore and deviceRiskScore for example behaviouralRiskScore, automationRiskScore, socialEngineeringRiskScore, and accountTakeoverRiskScore. Scores may be null until computed. Defaults to an empty object.
- **behaviourInsights**: Key-value pairs describing how the user interacted with the app during the session, covering interaction anomalies and input characteristics — for example behaviouralAnomaly, copyPasteAnomaly, pasteCount, autofillCount, suspiciousTouchPattern, suspiciousKeypressPattern, suspiciousFormFillout, suspiciousDeviceMotion, potentialCoachedInteraction. Defaults to an empty object.
- **riskReasonCodes**: A list of machine-readable codes explaining which signals contributed to the returned risk scores (e.g., ACTIVE_CALL_DURING_ENTRY, REMOTE_ACCESS_APP_PRESENT). Useful for surfacing the reasoning behind a score rather than the score alone. New codes may be added over time, so unrecognised values should be handled gracefully. Defaults to an empty list.
- **blacklistedDevice**: Indicates whether the device is identified as blacklisted based on internal risk evaluation.
- **harmfulAppDetected**: Indicates whether potentially harmful or risky applications are detected on the device.
- **unsecuredWifi**: Indicates whether the device is connected to an unsecured or potentially risky Wi-Fi network.
- **remoteAppProviders**: Indicates whether any remote applications are installed on the device.
- **remoteAppProvidersCount**: The number of remote application providers detected on the device.
<br>



