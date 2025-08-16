//
//  TestModuleBridge.m
//  RNNativeModDemo
//
//  Created by beaker on 8/16/25.
//
//  TestModule을 위한 React Native 브리지 파일
//  이 파일은 Swift의 TestModule을 React Native에 노출시키는 역할
//  실제 프로덕션에서는 제거하거나 더 유용한 기능으로 대체
//

#import <React/RCTBridgeModule.h>  // React Native 브리지 모듈 헤더

// MARK: - TestModule React Native 인터페이스 선언
@interface RCT_EXTERN_MODULE(TestModule, NSObject)
// RCT_EXTERN_MODULE(클래스명, 상속클래스)
// - 클래스명: Swift에서 @objc(TestModule)으로 선언한 이름
// - 상속클래스: NSObject

// MARK: - 테스트 메서드 노출
RCT_EXTERN_METHOD(testMethod:(RCTPromiseResolveBlock)resolve
                  rejecter:(RCTPromiseRejectBlock)reject)
// RCT_EXTERN_METHOD(메서드명:파라미터타입 파라미터명)
// - 메서드명: Swift에서 @objc func testMethod로 선언한 메서드명
// - 파라미터타입: RCTPromiseResolveBlock (성공 콜백)
// - 파라미터명: resolve (JavaScript의 Promise.resolve)
// - rejecter: RCTPromiseRejectBlock (실패 콜백)
// - 파라미터명: reject (JavaScript의 Promise.reject)

@end
