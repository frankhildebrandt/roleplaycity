#import <AVFoundation/AVFoundation.h>

// Query on the game thread. The OS response is observed on the next poll.
const char* microphonePermission(bool request) {
    switch ([AVCaptureDevice authorizationStatusForMediaType:AVMediaTypeAudio]) {
    case AVAuthorizationStatusAuthorized:
        return "granted";
    case AVAuthorizationStatusNotDetermined:
        if (request) {
            [AVCaptureDevice requestAccessForMediaType:AVMediaTypeAudio
                                     completionHandler:^(BOOL){
                                     }];
        }
        return "pending";
    default:
        return "denied";
    }
}
