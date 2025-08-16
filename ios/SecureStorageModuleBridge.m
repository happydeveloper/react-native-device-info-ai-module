//
//  SecureStorageModuleBridge.m
//  RNNativeModDemo
//
//  Created by beaker on 8/16/25.
//
//  SecureStorageModule을 위한 React Native 브리지 파일
//  이 파일은 Swift의 SecureStorageModule을 React Native에 노출시키는 역할
//  iOS Keychain을 사용한 보안 저장소 기능을 제공
//

#import <React/RCTBridgeModule.h>  // React Native 브리지 모듈 헤더

// MARK: - SecureStorageModule React Native 인터페이스 선언
@interface RCT_EXTERN_MODULE(SecureStorageModule, NSObject)
// RCT_EXTERN_MODULE(클래스명, 상속클래스)
// - 클래스명: Swift에서 @objc(SecureStorageModule)으로 선언한 이름
// - 상속클래스: NSObject

// MARK: - 일반 보안 저장소 메서드 노출
RCT_EXTERN_METHOD(secureStore:(NSString *)key
                  value:(NSString *)value
                  resolver:(RCTPromiseResolveBlock)resolve
                  rejecter:(RCTPromiseRejectBlock)reject)
// RCT_EXTERN_METHOD(메서드명:파라미터타입 파라미터명)
// - 메서드명: Swift에서 @objc func secureStore로 선언한 메서드명
// - 파라미터타입: NSString (키와 값)
// - 파라미터명: key, value
// - resolver: RCTPromiseResolveBlock (성공 콜백)
// - rejecter: RCTPromiseRejectBlock (실패 콜백)

RCT_EXTERN_METHOD(secureRetrieve:(NSString *)key
                  resolver:(RCTPromiseResolveBlock)resolve
                  rejecter:(RCTPromiseRejectBlock)reject)
// RCT_EXTERN_METHOD(메서드명:파라미터타입 파라미터명)
// - 메서드명: Swift에서 @objc func secureRetrieve로 선언한 메서드명
// - 파라미터타입: NSString (키)
// - 파라미터명: key
// - resolver: RCTPromiseResolveBlock (성공 콜백)
// - rejecter: RCTPromiseRejectBlock (실패 콜백)

RCT_EXTERN_METHOD(secureDelete:(NSString *)key
                  resolver:(RCTPromiseResolveBlock)resolve
                  rejecter:(RCTPromiseRejectBlock)reject)
// RCT_EXTERN_METHOD(메서드명:파라미터타입 파라미터명)
// - 메서드명: Swift에서 @objc func secureDelete로 선언한 메서드명
// - 파라미터타입: NSString (키)
// - 파라미터명: key
// - resolver: RCTPromiseResolveBlock (성공 콜백)
// - rejecter: RCTPromiseRejectBlock (실패 콜백)

// MARK: - OpenAI API 키 전용 메서드 노출
RCT_EXTERN_METHOD(storeOpenAIAPIKey:(NSString *)apiKey
                  resolver:(RCTPromiseResolveBlock)resolve
                  rejecter:(RCTPromiseRejectBlock)reject)
// RCT_EXTERN_METHOD(메서드명:파라미터타입 파라미터명)
// - 메서드명: Swift에서 @objc func storeOpenAIAPIKey로 선언한 메서드명
// - 파라미터타입: NSString (API 키)
// - 파라미터명: apiKey
// - resolver: RCTPromiseResolveBlock (성공 콜백)
// - rejecter: RCTPromiseRejectBlock (실패 콜백)

RCT_EXTERN_METHOD(retrieveOpenAIAPIKey:(RCTPromiseResolveBlock)resolve
                  rejecter:(RCTPromiseRejectBlock)reject)
// RCT_EXTERN_METHOD(메서드명:파라미터타입 파라미터명)
// - 메서드명: Swift에서 @objc func retrieveOpenAIAPIKey로 선언한 메서드명
// - 파라미터타입: RCTPromiseResolveBlock (성공 콜백)
// - 파라미터명: resolve
// - rejecter: RCTPromiseRejectBlock (실패 콜백)

RCT_EXTERN_METHOD(retrieveAllSecureData:(RCTPromiseResolveBlock)resolve
                  rejecter:(RCTPromiseRejectBlock)reject)
// RCT_EXTERN_METHOD(메서드명:파라미터타입 파라미터명)
// - 메서드명: Swift에서 @objc func retrieveAllSecureData로 선언한 메서드명
// - 파라미터타입: RCTPromiseResolveBlock (성공 콜백)
// - 파라미터명: resolve
// - rejecter: RCTPromiseRejectBlock (실패 콜백)

@end
