# React Native 네이티브 모듈 작성 가이드

이 문서는 React Native에서 iOS 네이티브 모듈을 만드는 방법을 단계별로 설명합니다.

## 📋 목차

1. [개요](#개요)
2. [기본 구조](#기본-구조)
3. [Swift 모듈 작성](#swift-모듈-작성)
4. [Objective-C 브리지 작성](#objective-c-브리지-작성)
5. [Xcode 프로젝트 설정](#xcode-프로젝트-설정)
6. [JavaScript/TypeScript에서 사용](#javascripttypescript에서-사용)
7. [문제 해결](#문제-해결)
8. [모범 사례](#모범-사례)

## 🎯 개요

React Native 네이티브 모듈은 다음과 같은 경우에 사용됩니다:

- **하드웨어 접근**: 카메라, GPS, 센서 등
- **시스템 정보**: 디바이스 정보, 배터리 상태 등
- **네이티브 라이브러리**: 기존 iOS 라이브러리 통합
- **성능 최적화**: 복잡한 계산이나 처리

## 🏗️ 기본 구조

```
YourModule/
├── YourModule.swift          # Swift 구현
├── YourModuleBridge.m        # Objective-C 브리지
└── YourModule-Bridging-Header.h  # Swift-ObjC 브리지 헤더
```

## 📱 Swift 모듈 작성

### 1. 기본 클래스 구조

```swift
import Foundation
import React

@objc(YourModuleName)  // Objective-C에서 접근할 이름
class YourModuleName: NSObject {  // NSObject 상속 필수
  
  // MARK: - Public Methods
  
  /// React Native에서 호출되는 메서드
  @objc
  func yourMethod(_ resolve: @escaping RCTPromiseResolveBlock, 
                  rejecter reject: @escaping RCTPromiseRejectBlock) {
    // 구현 로직
    resolve("Success result")
  }
  
  // MARK: - React Native 설정
  
  /// 메인 스레드 사용 여부
  @objc
  static func requiresMainQueueSetup() -> Bool {
    return false  // 백그라운드 스레드에서 실행 가능
  }
}
```

### 2. Promise 기반 메서드

```swift
@objc
func getData(_ resolve: @escaping RCTPromiseResolveBlock, 
             rejecter reject: @escaping RCTPromiseRejectBlock) {
  
  // 비동기 작업 예시
  DispatchQueue.global(qos: .background).async {
    do {
      let result = try self.performHeavyTask()
      
      // 메인 스레드에서 resolve 호출
      DispatchQueue.main.async {
        resolve(result)
      }
    } catch {
      // 에러 발생 시 reject 호출
      DispatchQueue.main.async {
        reject("ERROR_CODE", error.localizedDescription, error)
      }
    }
  }
}
```

### 3. 콜백 기반 메서드

```swift
@objc
func startListening(_ resolve: @escaping RCTPromiseResolveBlock, 
                   rejecter reject: @escaping RCTPromiseRejectBlock) {
  
  // 이벤트 리스너 시작
  NotificationCenter.default.addObserver(
    self,
    selector: #selector(handleEvent),
    name: .yourEventName,
    object: nil
  )
  
  resolve(true)
}

@objc
private func handleEvent() {
  // 이벤트 발생 시 React Native로 전송
  sendEvent(withName: "YourEventName", body: ["data": "value"])
}
```

### 4. 이벤트 전송

```swift
@objc
func sendEvent(withName name: String, body: Any?) {
  // RCTEventEmitter를 상속받은 경우
  sendEvent(withName: name, body: body)
}
```

## 🔗 Objective-C 브리지 작성

### 1. 기본 브리지 구조

```objc
#import <React/RCTBridgeModule.h>

@interface RCT_EXTERN_MODULE(YourModuleName, NSObject)

// 메서드 노출
RCT_EXTERN_METHOD(yourMethod:(RCTPromiseResolveBlock)resolve
                  rejecter:(RCTPromiseRejectBlock)reject)

@end
```

### 2. 다양한 파라미터 타입

```objc
// 문자열 파라미터
RCT_EXTERN_METHOD(processString:(NSString *)input
                  resolver:(RCTPromiseResolveBlock)resolve
                  rejecter:(RCTPromiseRejectBlock)reject)

// 숫자 파라미터
RCT_EXTERN_METHOD(calculate:(double)value
                  resolver:(RCTPromiseResolveBlock)resolve
                  rejecter:(RCTPromiseRejectBlock)reject)

// 배열 파라미터
RCT_EXTERN_METHOD(processArray:(NSArray *)items
                  resolver:(RCTPromiseResolveBlock)resolve
                  rejecter:(RCTPromiseRejectBlock)reject)

// 딕셔너리 파라미터
RCT_EXTERN_METHOD(processDict:(NSDictionary *)data
                  resolver:(RCTPromiseResolveBlock)resolve
                  rejecter:(RCTPromiseRejectBlock)reject)
```

### 3. 콜백 기반 메서드

```objc
// 콜백 파라미터
RCT_EXTERN_METHOD(startProcess:(RCTResponseSenderBlock)callback)

// 이벤트 전송
RCT_EXTERN_METHOD(sendEvent:(NSString *)name body:(id)body)
```

## ⚙️ Xcode 프로젝트 설정

### 1. 파일 추가

1. Xcode에서 `.xcworkspace` 파일 열기
2. 프로젝트 네비게이터에서 우클릭
3. "Add Files to [ProjectName]" 선택
4. Swift, Objective-C 파일들 추가

### 2. 브리징 헤더 설정

```objc
// YourProject-Bridging-Header.h
#import <React/RCTBridgeModule.h>
#import <React/RCTEventEmitter.h>
```

### 3. Build Settings

- **Swift Language Version**: Swift 5.0
- **Objective-C Bridging Header**: `YourProject/YourProject-Bridging-Header.h`
- **Install Objective-C Compatibility Header**: Yes

## 📱 JavaScript/TypeScript에서 사용

### 1. 기본 사용법

```typescript
import { NativeModules } from 'react-native';

const { YourModuleName } = NativeModules;

// Promise 기반 호출
const callNativeModule = async () => {
  try {
    const result = await YourModuleName.yourMethod();
    console.log('Result:', result);
  } catch (error) {
    console.error('Error:', error);
  }
};
```

### 2. 타입 정의

```typescript
interface YourModuleType {
  yourMethod(): Promise<string>;
  processData(input: string): Promise<any>;
}

const { YourModuleName } = NativeModules as { 
  YourModuleName: YourModuleType 
};
```

### 3. 이벤트 리스닝

```typescript
import { NativeEventEmitter, NativeModules } from 'react-native';

const { YourModuleName } = NativeModules;
const eventEmitter = new NativeEventEmitter(YourModuleName);

// 이벤트 리스너 등록
const subscription = eventEmitter.addListener('YourEventName', (event) => {
  console.log('Event received:', event);
});

// 컴포넌트 언마운트 시 리스너 제거
useEffect(() => {
  return () => {
    subscription.remove();
  };
}, []);
```

## 🚨 문제 해결

### 1. "Module not found" 에러

**원인**: Xcode 프로젝트에 파일이 등록되지 않음

**해결방법**:
1. Xcode에서 파일들을 프로젝트에 추가
2. Build Phases → Compile Sources에 파일들이 포함되어 있는지 확인
3. 프로젝트 재빌드

### 2. "Method not found" 에러

**원인**: 브리지 파일에서 메서드가 제대로 노출되지 않음

**해결방법**:
1. Swift 메서드에 `@objc` 어노테이션 확인
2. 브리지 파일의 메서드명과 파라미터 타입 확인
3. 프로젝트 재빌드

### 3. "Thread" 관련 에러

**원인**: 메인 스레드에서 실행되어야 하는 코드를 백그라운드에서 실행

**해결방법**:
```swift
@objc
static func requiresMainQueueSetup() -> Bool {
  return true  // UI 업데이트가 필요한 경우
}
```

### 4. 타입 변환 에러

**원인**: Swift와 Objective-C 간의 타입 불일치

**해결방법**:
```swift
// Swift에서 사용할 수 있는 타입으로 변환
let stringValue = value as? String ?? ""
let numberValue = value as? NSNumber ?? 0
```

## ✅ 모범 사례

### 1. 에러 처리

```swift
@objc
func safeMethod(_ resolve: @escaping RCTPromiseResolveBlock, 
                rejecter reject: @escaping RCTPromiseRejectBlock) {
  
  guard let data = getData() else {
    reject("NO_DATA", "데이터를 가져올 수 없습니다", nil)
    return
  }
  
  do {
    let result = try processData(data)
    resolve(result)
  } catch {
    reject("PROCESSING_ERROR", error.localizedDescription, error)
  }
}
```

### 2. 메모리 관리

```swift
class YourModule: NSObject {
  private var observers: [NSObjectProtocol] = []
  
  deinit {
    // 등록된 옵저버들 제거
    observers.forEach { NotificationCenter.default.removeObserver($0) }
  }
  
  private func addObserver() {
    let observer = NotificationCenter.default.addObserver(
      forName: .yourEventName,
      object: nil,
      queue: .main
    ) { [weak self] _ in
      self?.handleEvent()
    }
    observers.append(observer)
  }
}
```

### 3. 성능 최적화

```swift
@objc
static func requiresMainQueueSetup() -> Bool {
  return false  // UI 업데이트가 없는 경우
}

// 백그라운드 스레드에서 무거운 작업 수행
@objc
func heavyTask(_ resolve: @escaping RCTPromiseResolveBlock, 
               rejecter reject: @escaping RCTPromiseRejectBlock) {
  
  DispatchQueue.global(qos: .userInitiated).async {
    let result = self.performHeavyCalculation()
    
    DispatchQueue.main.async {
      resolve(result)
    }
  }
}
```

### 4. 로깅 및 디버깅

```swift
@objc
func debugMethod(_ resolve: @escaping RCTPromiseResolveBlock, 
                 rejecter reject: @escaping RCTPromiseRejectBlock) {
  
  #if DEBUG
  print("Debug: 메서드 호출됨")
  #endif
  
  // 구현 로직...
  
  #if DEBUG
  print("Debug: 결과 반환:", result)
  #endif
  
  resolve(result)
}
```

## 🔄 테스트 방법

### 1. 단위 테스트

```swift
import XCTest
@testable import YourProject

class YourModuleTests: XCTestCase {
  var module: YourModule!
  
  override func setUp() {
    super.setUp()
    module = YourModule()
  }
  
  func testYourMethod() {
    let expectation = XCTestExpectation(description: "메서드 실행 완료")
    
    module.yourMethod({ result in
      XCTAssertNotNil(result)
      expectation.fulfill()
    }, rejecter: { _, _, _ in
      XCTFail("에러가 발생했습니다")
    })
    
    wait(for: [expectation], timeout: 5.0)
  }
}
```

### 2. 통합 테스트

```typescript
// App.tsx에서 테스트
const testModule = async () => {
  try {
    const result = await YourModule.yourMethod();
    console.log('Test passed:', result);
    setTestResult(`Success: ${result}`);
  } catch (error) {
    console.error('Test failed:', error);
    setTestResult(`Failed: ${error}`);
  }
};
```

## 📚 추가 리소스

- [React Native 공식 문서](https://reactnative.dev/docs/native-modules-ios)
- [iOS 개발자 문서](https://developer.apple.com/documentation/)
- [Swift 프로그래밍 언어 가이드](https://docs.swift.org/swift-book/)

## 🎉 결론

React Native 네이티브 모듈을 작성하는 것은 다음과 같은 단계로 구성됩니다:

1. **Swift로 모듈 구현** - `@objc` 어노테이션과 Promise 기반 메서드
2. **Objective-C 브리지 작성** - `RCT_EXTERN_MODULE`과 `RCT_EXTERN_METHOD`
3. **Xcode 프로젝트 설정** - 파일 추가 및 브리징 헤더 설정
4. **JavaScript/TypeScript에서 사용** - `NativeModules`와 타입 정의

이 가이드를 따라하면 iOS 네이티브 기능을 React Native 앱에 쉽게 통합할 수 있습니다.

---

**참고**: 이 프로젝트는 연습용으로 만들어졌으며, 실제 프로덕션 환경에서는 보안, 성능, 에러 처리 등을 더욱 신중하게 고려해야 합니다.

---

**프로젝트**: iOSDeviceInfoDemo - iOS 디바이스 정보 네이티브 모듈 데모  
**목적**: React Native 네이티브 모듈 개발 학습 및 실습  
**기술**: React Native, Swift, Objective-C, TypeScript
