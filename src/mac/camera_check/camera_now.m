// camera_now.m
#import <Foundation/Foundation.h>
#import <CoreMediaIO/CMIOHardware.h>
#import <stdlib.h>

static NSString *getDeviceName(CMIOObjectID deviceID) {
    CMIOObjectPropertyAddress addr = {
        kCMIOObjectPropertyName,
        kCMIOObjectPropertyScopeGlobal,
        kCMIOObjectPropertyElementMain
    };

    CFStringRef name = NULL;
    UInt32 dataSize = sizeof(name);
    UInt32 dataUsed = 0;

    OSStatus err = CMIOObjectGetPropertyData(
        deviceID,
        &addr,
        0,
        NULL,
        dataSize,
        &dataUsed,
        &name
    );

    if (err != noErr || name == NULL) {
        return @"<unknown>";
    }

    return CFBridgingRelease(name);
}

static BOOL isDeviceRunning(CMIOObjectID deviceID) {
    CMIOObjectPropertyAddress addr = {
        kCMIODevicePropertyDeviceIsRunningSomewhere,
        kCMIOObjectPropertyScopeWildcard,
        kCMIOObjectPropertyElementMain
    };

    UInt32 running = 0;
    UInt32 dataSize = sizeof(running);
    UInt32 dataUsed = 0;

    OSStatus err = CMIOObjectGetPropertyData(
        deviceID,
        &addr,
        0,
        NULL,
        dataSize,
        &dataUsed,
        &running
    );

    if (err != noErr) {
        return NO;
    }

    return running != 0;
}

int main(void) {
    @autoreleasepool {
        CMIOObjectPropertyAddress addr = {
            kCMIOHardwarePropertyDevices,
            kCMIOObjectPropertyScopeGlobal,
            kCMIOObjectPropertyElementMain
        };

        UInt32 dataSize = 0;
        OSStatus err = CMIOObjectGetPropertyDataSize(
            kCMIOObjectSystemObject,
            &addr,
            0,
            NULL,
            &dataSize
        );

        if (err != noErr) {
            fprintf(stderr, "Failed to get device list size: %d\n", (int)err);
            return 2;
        }

        UInt32 count = dataSize / sizeof(CMIOObjectID);
        CMIOObjectID *devices = calloc(count, sizeof(CMIOObjectID));
        if (devices == NULL) {
            fprintf(stderr, "Out of memory\n");
            return 2;
        }

        UInt32 dataUsed = 0;
        err = CMIOObjectGetPropertyData(
            kCMIOObjectSystemObject,
            &addr,
            0,
            NULL,
            dataSize,
            &dataUsed,
            devices
        );

        if (err != noErr) {
            fprintf(stderr, "Failed to get device list: %d\n", (int)err);
            free(devices);
            return 2;
        }

        BOOL anyRunning = NO;

        for (UInt32 i = 0; i < count; i++) {
            BOOL running = isDeviceRunning(devices[i]);
            NSString *name = getDeviceName(devices[i]);
            printf("%s\t%s\n", running ? "ON " : "OFF", name.UTF8String);
            if (running) {
                anyRunning = YES;
            }
        }

        free(devices);
        return anyRunning ? 0 : 1;
    }
}
