// camera_in_use.m
#import <Foundation/Foundation.h>
#import <AVFoundation/AVFoundation.h>

int main(void) {
    @autoreleasepool {
        NSArray<AVCaptureDevice *> *devices =
            [AVCaptureDevice devicesWithMediaType:AVMediaTypeVideo];

        for (AVCaptureDevice *device in devices) {
            printf("%s: in use by another app = %s\n",
                   device.localizedName.UTF8String,
                   device.inUseByAnotherApplication ? "yes" : "no");
        }
    }
    return 0;
}
