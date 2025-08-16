//
//  AIModuleBridge.m
//  RNNativeModDemo
//
//  Created by beaker on 8/16/25.
//
//  AIModule을 위한 React Native 브리지 파일
//  이 파일은 Swift의 AIModule을 React Native에 노출시키는 역할
//  AI 기반 디바이스 분석 및 권장사항 기능을 제공
//

#import <React/RCTBridgeModule.h>  // React Native 브리지 모듈 헤더

// MARK: - AIModule React Native 인터페이스 선언
@interface RCT_EXTERN_MODULE(AIModule, NSObject)
// RCT_EXTERN_MODULE(클래스명, 상속클래스)
// - 클래스명: Swift에서 @objc(AIModule)으로 선언한 이름
// - 상속클래스: NSObject

// MARK: - AI 분석 메서드 노출
RCT_EXTERN_METHOD(analyzeDeviceWithAI:(RCTPromiseResolveBlock)resolve
                  rejecter:(RCTPromiseRejectBlock)reject)
// RCT_EXTERN_METHOD(메서드명:파라미터타입 파라미터명)
// - 메서드명: Swift에서 @objc func analyzeDeviceWithAI로 선언한 메서드명
// - 파라미터타입: RCTPromiseResolveBlock (성공 콜백)
// - 파라미터명: resolve (JavaScript의 Promise.resolve)
// - rejecter: RCTPromiseRejectBlock (실패 콜백)
// - 파라미터명: reject (JavaScript의 Promise.reject)

// MARK: - 보안 점수 계산 메서드 노출
RCT_EXTERN_METHOD(calculateSecurityScore:(RCTPromiseResolveBlock)resolve
                  rejecter:(RCTPromiseRejectBlock)reject)
// RCT_EXTERN_METHOD(메서드명:파라미터타입 파라미터명)
// - 메서드명: Swift에서 @objc func calculateSecurityScore로 선언한 메서드명
// - 파라미터타입: RCTPromiseResolveBlock (성공 콜백)
// - 파라미터명: resolve (JavaScript의 Promise.resolve)
// - rejecter: RCTPromiseRejectBlock (실패 콜백)
// - 파라미터명: reject (JavaScript의 Promise.reject)

// MARK: - 성능 권장사항 메서드 노출
RCT_EXTERN_METHOD(getPerformanceRecommendations:(RCTPromiseResolveBlock)resolve
                  rejecter:(RCTPromiseRejectBlock)reject)
// RCT_EXTERN_METHOD(메서드명:파라미터타입 파라미터명)
// - 메서드명: Swift에서 @objc func getPerformanceRecommendations로 선언한 메서드명
// - 파라미터타입: RCTPromiseResolveBlock (성공 콜백)
// - 파라미터명: resolve (JavaScript의 Promise.resolve)
// - rejecter: RCTPromiseRejectBlock (실패 콜백)
// - 파라미터명: reject (JavaScript의 Promise.reject)

// MARK: - AI 비교 분석 메서드 노출
RCT_EXTERN_METHOD(performComparativeAnalysis:(RCTPromiseResolveBlock)resolve
                  rejecter:(RCTPromiseRejectBlock)reject)
// RCT_EXTERN_METHOD(메서드명:파라미터타입 파라미터명)
// - 메서드명: Swift에서 @objc func performComparativeAnalysis로 선언한 메서드명
// - 파라미터타입: RCTPromiseResolveBlock (성공 콜백)
// - 파라미터명: resolve (JavaScript의 Promise.resolve)
// - rejecter: RCTPromiseRejectBlock (실패 콜백)
// - 파라미터명: reject (JavaScript의 Promise.reject)

@end
