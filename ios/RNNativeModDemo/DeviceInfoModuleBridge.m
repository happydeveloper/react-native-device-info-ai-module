//
//  DeviceInfoModuleBridge.m
//  RNNativeModDemo
//
//  Created by beaker on 8/16/25.
//
//  React Native 브리지 파일 작성 방법:
//  1. RCT_EXTERN_MODULE로 Swift 클래스를 React Native에 노출
//  2. RCT_EXTERN_METHOD로 메서드를 JavaScript에서 호출 가능하게 만듦
//  3. Promise 기반 메서드는 resolver, rejecter 파라미터 필요
//  4. 이 파일은 Swift와 React Native 사이의 다리 역할
//

#import <React/RCTBridgeModule.h>  // React Native 브리지 모듈 헤더

// MARK: - React Native 모듈 인터페이스 선언
@interface RCT_EXTERN_MODULE(DeviceInfoModule, NSObject)
// RCT_EXTERN_MODULE(클래스명, 상속클래스)
// - 클래스명: Swift에서 @objc(클래스명)으로 선언한 이름
// - 상속클래스: 보통 NSObject

// MARK: - 메서드 노출
RCT_EXTERN_METHOD(getDeviceInfo:(RCTPromiseResolveBlock)resolve
                  rejecter:(RCTPromiseRejectBlock)reject)
// RCT_EXTERN_METHOD(메서드명:파라미터타입 파라미터명)
// - 메서드명: Swift에서 @objc func로 선언한 메서드명
// - 파라미터타입: RCTPromiseResolveBlock (성공 콜백)
// - 파라미터명: resolve (JavaScript의 Promise.resolve)
// - rejecter: RCTPromiseRejectBlock (실패 콜백)
// - 파라미터명: reject (JavaScript의 Promise.reject)

@end
