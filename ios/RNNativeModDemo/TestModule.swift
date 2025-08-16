//
//  TestModule.swift
//  RNNativeModDemo
//
//  Created by beaker on 8/16/25.
//
//  간단한 테스트용 React Native 네이티브 모듈
//  이 모듈은 기본적인 네이티브 모듈 연결이 작동하는지 확인하기 위한 용도
//  실제 프로덕션에서는 제거하거나 더 유용한 기능으로 대체
//

import Foundation
import React  // React Native 타입들을 사용하기 위해 필요

// MARK: - 테스트용 React Native 네이티브 모듈
@objc(TestModule)  // Objective-C에서 "TestModule" 이름으로 접근 가능
class TestModule: NSObject {  // NSObject 상속이 필수
  
  // MARK: - Public Methods (React Native에서 호출)
  
  /// 간단한 테스트 메서드
  /// - Parameters:
  ///   - resolve: 성공 시 호출할 콜백 (Promise.resolve)
  ///   - reject: 실패 시 호출할 콜백 (Promise.reject)
  /// - Returns: "Test successful from Swift!" 문자열
  @objc
  func testMethod(_ resolve: @escaping RCTPromiseResolveBlock, rejecter reject: @escaping RCTPromiseRejectBlock) {
    // 간단한 성공 메시지 반환
    // 이 메서드가 호출되면 네이티브 모듈 연결이 정상적으로 작동함을 의미
    print("YourModuleName: 30")
    resolve("Test successful from Swift!")
  }
  
  // MARK: - React Native 모듈 설정
  
  /// 메인 스레드 사용 여부 결정
  /// - Returns: false (백그라운드 스레드에서 실행 가능)
  /// 
  /// 이 모듈은 단순한 문자열 반환만 하므로 백그라운드 스레드에서 실행 가능
  @objc
  static func requiresMainQueueSetup() -> Bool {
    return false
  }
}
