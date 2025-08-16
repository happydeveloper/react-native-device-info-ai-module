//
//  DeviceInfoModule.swift
//  RNNativeModDemo
//
//  Created by beaker on 8/16/25.
//
//  React Native 네이티브 모듈 작성 방법:
//  1. @objc(클래스명)으로 Objective-C에서 접근 가능하게 만듦
//  2. NSObject를 상속받아야 함
//  3. @objc func로 메서드를 Objective-C에서 호출 가능하게 만듦
//  4. RCTPromiseResolveBlock, RCTPromiseRejectBlock으로 Promise 기반 통신
//  5. requiresMainQueueSetup()으로 메인 스레드 사용 여부 결정
//

import Foundation
import React  // React Native 타입들을 사용하기 위해 필요
import UIKit  // UIDevice, UI 관련 기능 사용
import SystemConfiguration.CaptiveNetwork  // 네트워크 정보 (현재는 사용하지 않음)

// MARK: - React Native 네이티브 모듈 클래스
@objc(DeviceInfoModule)  // Objective-C에서 이 이름으로 접근 가능
class DeviceInfoModule: NSObject {  // NSObject 상속이 필수
  
  // MARK: - Public Methods (React Native에서 호출)
  
  /// React Native에서 호출되는 메인 메서드
  /// - Parameters:
  ///   - resolve: 성공 시 호출할 콜백 (Promise.resolve)
  ///   - reject: 실패 시 호출할 콜백 (Promise.reject)
  @objc
  func getDeviceInfo(_ resolve: @escaping RCTPromiseResolveBlock, rejecter reject: @escaping RCTPromiseRejectBlock) {
    // 디바이스 정보를 Dictionary로 구성
    let deviceInfo: [String: Any] = [
      "language": getLanguage(),
      "uuid": getDeviceUUID(),
      "serialNumber": getSerialNumber(),
      "batteryInfo": getBatteryInfo(),
      "deviceModel": getDeviceModel(),
      "systemVersion": getSystemVersion()
    ]
    
    // 성공적으로 정보를 반환 (React Native의 Promise.resolve)
    resolve(deviceInfo)
  }
  
  // MARK: - Private Helper Methods
  
  /// 현재 시스템 언어 설정 가져오기
  /// - Returns: 언어 코드 (예: "ko", "en", "ja")
  private func getLanguage() -> String {
    // Locale.current.languageCode로 현재 언어 코드 가져오기
    // nil인 경우 "unknown" 반환
    return Locale.current.languageCode ?? "unknown"
  }
  
  /// 디바이스 UUID 가져오기
  /// - Returns: 앱별 고유 식별자 (앱 재설치 시 변경됨)
  private func getDeviceUUID() -> String {
    // UIDevice.current.identifierForVendor로 앱별 고유 식별자 가져오기
    // 이 값은 앱을 삭제하고 재설치하면 변경됩니다
    if let uuid = UIDevice.current.identifierForVendor?.uuidString {
      return uuid
    }
    return "unknown"
  }
  
  /// 제조번호/시리얼 번호 (iOS 보안 제한으로 인한 대안)
  /// - Returns: 디바이스 정보를 조합한 고유 식별자
  /// 
  /// ⚠️ iOS 보안 정책:
  /// - 실제 하드웨어 시리얼 번호는 접근할 수 없음
  /// - 개인정보 보호를 위해 Apple에서 차단
  /// - 대안: 디바이스 이름 + 시스템 정보 + 모델 조합
  private func getSerialNumber() -> String {
    // UIDevice에서 사용 가능한 정보들을 가져와서 조합
    let deviceName = UIDevice.current.name        // 사용자가 설정한 디바이스 이름
    let systemName = UIDevice.current.systemName  // "iOS"
    let systemVersion = UIDevice.current.systemVersion  // "17.0"
    let model = UIDevice.current.model            // "iPhone"
    
    // 정보들을 언더스코어로 연결하여 고유한 문자열 생성
    let combined = "\(deviceName)_\(systemName)_\(systemVersion)_\(model)"
    return combined
  }
  
  /// 배터리 정보 가져오기
  /// - Returns: 배터리 레벨, 상태, 충전 여부를 포함한 Dictionary
  private func getBatteryInfo() -> [String: Any] {
    // 배터리 모니터링 활성화 (필수)
    UIDevice.current.isBatteryMonitoringEnabled = true
    
    // 배터리 레벨 (0.0 ~ 1.0, -1은 알 수 없음)
    let batteryLevel = UIDevice.current.batteryLevel
    // 배터리 상태
    let batteryState = UIDevice.current.batteryState
    
    // 배터리 상태를 문자열로 변환
    var batteryStateString = "unknown"
    switch batteryState {
    case .unknown:
      batteryStateString = "unknown"
    case .unplugged:
      batteryStateString = "unplugged"      // 충전 중 아님
    case .charging:
      batteryStateString = "charging"       // 충전 중
    case .full:
      batteryStateString = "full"           // 충전 완료
    @unknown default:
      batteryStateString = "unknown"        // 미래 iOS 버전 대응
    }
    
    // 배터리 정보를 Dictionary로 구성하여 반환
    return [
      "level": batteryLevel >= 0 ? batteryLevel : -1,  // -1은 알 수 없음을 의미
      "state": batteryStateString,
      "isCharging": batteryState == .charging || batteryState == .full
    ]
  }
  
  /// 디바이스 하드웨어 모델 가져오기
  /// - Returns: 하드웨어 식별자 (예: "iPhone15,2", "iPad13,1")
  private func getDeviceModel() -> String {
    // utsname 구조체를 사용하여 시스템 정보 가져오기
    var systemInfo = utsname()
    uname(&systemInfo)
    
    // machine 필드를 문자열로 변환
    let machineMirror = Mirror(reflecting: systemInfo.machine)
    let identifier = machineMirror.children.reduce("") { identifier, element in
      // Int8 값을 UInt8로 변환하여 문자열로 만들기
      guard let value = element.value as? Int8, value != 0 else { return identifier }
      return identifier + String(UnicodeScalar(UInt8(value)))
    }
    return identifier
  }
  
  /// iOS 시스템 버전 가져오기
  /// - Returns: iOS 버전 문자열 (예: "17.0", "18.0")
  private func getSystemVersion() -> String {
    return UIDevice.current.systemVersion
  }
  
  // MARK: - React Native 모듈 설정
  
  /// 메인 스레드 사용 여부 결정
  /// - Returns: false (백그라운드 스레드에서 실행 가능)
  /// 
  /// ⚠️ 주의사항:
  /// - true: 메인 스레드에서만 실행 (UI 업데이트 시 필요)
  /// - false: 백그라운드 스레드에서 실행 가능 (성능상 유리)
  /// - 이 모듈은 UI 업데이트가 없으므로 false
  @objc
  static func requiresMainQueueSetup() -> Bool {
    return false
  }
}
