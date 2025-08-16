//
//  DeviceHealthModuleBridge.m
//  RNNativeModDemo
//
//  Created by beaker on 8/16/25.
//
//  DeviceHealthModule을 React Native에 연결하는 브리지
//

#import <React/RCTBridgeModule.h>

@interface RCT_EXTERN_MODULE(DeviceHealthModule, NSObject)

RCT_EXTERN_METHOD(checkDeviceHealth:(RCTPromiseResolveBlock)resolve
                  rejecter:(RCTPromiseRejectBlock)reject)

RCT_EXTERN_METHOD(performSecurityCheck:(RCTPromiseResolveBlock)resolve
                  rejecter:(RCTPromiseRejectBlock)reject)

RCT_EXTERN_METHOD(getUpdateRecommendations:(RCTPromiseResolveBlock)resolve
                  rejecter:(RCTPromiseRejectBlock)reject)

@end
