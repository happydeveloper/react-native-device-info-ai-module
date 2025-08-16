//
//  DeviceHealthModule.swift
//  RNNativeModDemo
//
//  Created by beaker on 8/16/25.
//
//  GPT API를 사용한 디바이스 점검 모듈
//

import Foundation
import React
import UIKit
import SystemConfiguration
import os.log

@objc(DeviceHealthModule)
class DeviceHealthModule: NSObject {
  
  // MARK: - Configuration
  private let openAIAPIKey = ""
  private let openAIEndpoint = "https://api.openai.com/v1/chat/completions"
  
  // MARK: - Debug Logger
  private let debugLogger = Logger(subsystem: "com.rnnativemoddemo", category: "DeviceHealthModule")
  
  // MARK: - Public Methods
  
  /// 디바이스 건강 상태 점검 (GPT API 사용)
  @objc
  func checkDeviceHealth(_ resolve: @escaping RCTPromiseResolveBlock, rejecter reject: @escaping RCTPromiseRejectBlock) {
    Task {
      do {
        let healthReport = try await performDeviceHealthCheck()
        DispatchQueue.main.async {
          resolve(healthReport)
        }
      } catch {
        DispatchQueue.main.async {
          reject("HEALTH_CHECK_ERROR", error.localizedDescription, error)
        }
      }
    }
  }
  
  /// 보안 점검 수행
  @objc
  func performSecurityCheck(_ resolve: @escaping RCTPromiseResolveBlock, rejecter reject: @escaping RCTPromiseRejectBlock) {
    Task {
      do {
        let securityReport = try await checkSecurityStatus()
        DispatchQueue.main.async {
          resolve(securityReport)
        }
      } catch {
        DispatchQueue.main.async {
          reject("SECURITY_CHECK_ERROR", error.localizedDescription, error)
        }
      }
    }
  }
  
  /// 업데이트 권장사항 조회
  @objc
  func getUpdateRecommendations(_ resolve: @escaping RCTPromiseResolveBlock, rejecter reject: @escaping RCTPromiseRejectBlock) {
    Task {
      do {
        let recommendations = try await fetchUpdateRecommendations()
        DispatchQueue.main.async {
          resolve(recommendations)
        }
      } catch {
        DispatchQueue.main.async {
          reject("UPDATE_CHECK_ERROR", error.localizedDescription, error)
        }
      }
    }
  }
  
  // MARK: - Private Methods
  
  private func performDeviceHealthCheck() async throws -> [String: Any] {
    let deviceInfo = collectDeviceInfo()
    let prompt = createHealthCheckPrompt(deviceInfo: deviceInfo)
    
    // 디버깅: 디바이스 정보 로깅
    debugLogger.info("🔍 디바이스 건강 점검 시작")
    debugLogger.info("📱 수집된 디바이스 정보: \(String(describing: deviceInfo))")
    debugLogger.info("💬 생성된 프롬프트: \(prompt)")
    
    let response = try await callGPTAPI(prompt: prompt)
    let healthReport = parseHealthReport(response)
    
    return [
      "timestamp": Date().timeIntervalSince1970,
      "deviceInfo": deviceInfo,
      "healthScore": healthReport["score"] ?? 0,
      "recommendations": healthReport["recommendations"] ?? [],
      "warnings": healthReport["warnings"] ?? [],
      "gptResponse": response
    ]
  }
  
  private func checkSecurityStatus() async throws -> [String: Any] {
    let deviceInfo = collectDeviceInfo()
    let prompt = createSecurityCheckPrompt(deviceInfo: deviceInfo)
    
    // 디버깅: 보안 점검 로깅
    debugLogger.info("🔒 보안 점검 시작")
    debugLogger.info("📱 수집된 디바이스 정보: \(String(describing: deviceInfo))")
    debugLogger.info("💬 생성된 프롬프트: \(prompt)")
    
    let response = try await callGPTAPI(prompt: prompt)
    let securityReport = parseSecurityReport(response)
    
    return [
      "timestamp": Date().timeIntervalSince1970,
      "securityScore": securityReport["score"] ?? 0,
      "threats": securityReport["threats"] ?? [],
      "recommendations": securityReport["recommendations"] ?? [],
      "gptResponse": response
    ]
  }
  
  private func fetchUpdateRecommendations() async throws -> [String: Any] {
    let deviceInfo = collectDeviceInfo()
    let prompt = createUpdateCheckPrompt(deviceInfo: deviceInfo)
    
    // 디버깅: 업데이트 점검 로깅
    debugLogger.info("🔄 업데이트 권장사항 조회 시작")
    debugLogger.info("📱 수집된 디바이스 정보: \(String(describing: deviceInfo))")
    debugLogger.info("💬 생성된 프롬프트: \(prompt)")
    
    let response = try await callGPTAPI(prompt: prompt)
    let updateReport = parseUpdateReport(response)
    
    return [
      "timestamp": Date().timeIntervalSince1970,
      "currentVersion": deviceInfo["systemVersion"] ?? "unknown",
      "recommendations": updateReport["recommendations"] ?? [],
      "priority": updateReport["priority"] ?? "low",
      "gptResponse": response
    ]
  }
  
  private func collectDeviceInfo() -> [String: Any] {
    let device = UIDevice.current
    device.isBatteryMonitoringEnabled = true
    
    var systemInfo = utsname()
    uname(&systemInfo)
    let machineMirror = Mirror(reflecting: systemInfo.machine)
    let identifier = machineMirror.children.reduce("") { identifier, element in
      guard let value = element.value as? Int8, value != 0 else { return identifier }
      return identifier + String(UnicodeScalar(UInt8(value)))
    }
    
    let deviceInfo = [
      "deviceModel": identifier,
      "systemVersion": device.systemVersion,
      "systemName": device.systemName,
      "batteryLevel": device.batteryLevel >= 0 ? device.batteryLevel : -1,
      "batteryState": getBatteryStateString(device.batteryState),
      "language": Locale.current.languageCode ?? "unknown",
      "region": Locale.current.regionCode ?? "unknown",
      "timeZone": TimeZone.current.identifier,
      "availableStorage": getAvailableStorage(),
      "networkType": getNetworkType()
    ]
    
    // 디버깅: 수집된 디바이스 정보 로깅
    debugLogger.info("📱 디바이스 정보 수집 완료: \(String(describing: deviceInfo))")
    
    return deviceInfo
  }
  
  private func getBatteryStateString(_ state: UIDevice.BatteryState) -> String {
    switch state {
    case .unknown: return "unknown"
    case .unplugged: return "unplugged"
    case .charging: return "charging"
    case .full: return "full"
    @unknown default: return "unknown"
    }
  }
  
  private func getAvailableStorage() -> Int64 {
    let fileManager = FileManager.default
    guard let path = fileManager.urls(for: .documentDirectory, in: .userDomainMask).first else {
      return -1
    }
    
    do {
      let attributes = try fileManager.attributesOfFileSystem(forPath: path.path)
      if let freeSize = attributes[.systemFreeSize] as? Int64 {
        return freeSize
      }
    } catch {
      debugLogger.error("💾 저장공간 정보 조회 실패: \(error.localizedDescription)")
    }
    
    return -1
  }
  
  private func getNetworkType() -> String {
    let reachability = SCNetworkReachabilityCreateWithName(nil, "www.apple.com")
    var flags = SCNetworkReachabilityFlags()
    
    if SCNetworkReachabilityGetFlags(reachability!, &flags) {
      if flags.contains(.reachable) {
        if flags.contains(.isWWAN) {
          return "cellular"
        } else {
          return "wifi"
        }
      }
    }
    
    return "unknown"
  }
  
  private func createHealthCheckPrompt(deviceInfo: [String: Any]) -> String {
    return """
    당신은 iOS 디바이스 전문가입니다. 다음 디바이스 정보를 분석하여 건강 상태를 점검해주세요.
    
    디바이스 정보:
    - 모델: \(deviceInfo["deviceModel"] ?? "unknown")
    - iOS 버전: \(deviceInfo["systemVersion"] ?? "unknown")
    - 배터리 레벨: \(deviceInfo["batteryLevel"] ?? -1)
    - 배터리 상태: \(deviceInfo["batteryState"] ?? "unknown")
    - 언어: \(deviceInfo["language"] ?? "unknown")
    - 지역: \(deviceInfo["region"] ?? "unknown")
    - 네트워크: \(deviceInfo["networkType"] ?? "unknown")
    - 저장공간: \(deviceInfo["availableStorage"] ?? -1) bytes
    
    다음 형식으로 JSON 응답을 제공해주세요:
    {
      "score": 85,
      "recommendations": ["배터리 최적화 설정 확인", "저장공간 정리 권장"],
      "warnings": ["iOS 업데이트 필요"]
    }
    
    점수는 0-100 사이로, 80 이상이면 양호, 60-79는 주의, 60 미만은 위험으로 평가해주세요.
    """
  }
  
  private func createSecurityCheckPrompt(deviceInfo: [String: Any]) -> String {
    return """
    당신은 iOS 보안 전문가입니다. 다음 디바이스 정보를 분석하여 보안 상태를 점검해주세요.
    
    디바이스 정보:
    - 모델: \(deviceInfo["deviceModel"] ?? "unknown")
    - iOS 버전: \(deviceInfo["systemVersion"] ?? "unknown")
    - 언어: \(deviceInfo["language"] ?? "unknown")
    - 지역: \(deviceInfo["region"] ?? "unknown")
    
    다음 형식으로 JSON 응답을 제공해주세요:
    {
      "score": 90,
      "threats": ["낮은 보안 위험"],
      "recommendations": ["Face ID/Touch ID 활성화", "앱 권한 최소화"]
    }
    
    점수는 0-100 사이로, 90 이상이면 매우 안전, 70-89는 안전, 70 미만은 주의가 필요합니다.
    """
  }
  
  private func createUpdateCheckPrompt(deviceInfo: [String: Any]) -> String {
    return """
    당신은 iOS 업데이트 전문가입니다. 다음 디바이스 정보를 분석하여 업데이트 권장사항을 제공해주세요.
    
    디바이스 정보:
    - 모델: \(deviceInfo["deviceModel"] ?? "unknown")
    - 현재 iOS 버전: \(deviceInfo["systemVersion"] ?? "unknown")
    
    다음 형식으로 JSON 응답을 제공해주세요:
    {
      "recommendations": ["최신 iOS 버전으로 업데이트 권장"],
      "priority": "high"
    }
    
    우선순위는 "low", "medium", "high" 중 하나로 설정해주세요.
    """
  }
  
  private func callGPTAPI(prompt: String) async throws -> String {
    let startTime = Date()
    
    guard let url = URL(string: openAIEndpoint) else {
      throw NSError(domain: "Invalid URL", code: -1, userInfo: nil)
    }
    
    var request = URLRequest(url: url)
    request.httpMethod = "POST"
    request.setValue("Bearer \(openAIAPIKey)", forHTTPHeaderField: "Authorization")
    request.setValue("application/json", forHTTPHeaderField: "Content-Type")
    
    let requestBody: [String: Any] = [
      "model": "gpt-5",
      "messages": [
        ["role": "system", "content": "당신은 iOS 디바이스 전문가입니다."],
        ["role": "user", "content": prompt]
      ],
      "max_tokens": 500,
      "temperature": 0.7
    ]
    
    // 디버깅: 요청 페이로드 로깅
    debugLogger.info("🚀 GPT API 요청 시작")
    debugLogger.info("📡 URL: \(openAIEndpoint)")
    debugLogger.info("🔑 API Key: ***\(String(openAIAPIKey.suffix(4)))")
    debugLogger.info("🤖 Model: \(requestBody["model"] ?? "unknown")")
    debugLogger.info("💬 Messages: \(String(describing: requestBody["messages"]))")
    debugLogger.info("📊 Max Tokens: \(requestBody["max_tokens"] ?? "unknown")")
    debugLogger.info("🌡️ Temperature: \(requestBody["temperature"] ?? "unknown")")
    debugLogger.info("📦 전체 요청 페이로드: \(String(describing: requestBody))")
    
    request.httpBody = try JSONSerialization.data(withJSONObject: requestBody)
    
    let (data, response) = try await URLSession.shared.data(for: request)
    let responseTime = Int(Date().timeIntervalSince(startTime) * 1000)
    
    guard let httpResponse = response as? HTTPURLResponse else {
      throw NSError(domain: "Invalid Response", code: -1, userInfo: nil)
    }
    
    // 디버깅: HTTP 응답 로깅
    debugLogger.info("📥 HTTP 응답 수신")
    debugLogger.info("📊 Status Code: \(httpResponse.statusCode)")
    debugLogger.info("⏱️ 응답 시간: \(responseTime)ms")
    debugLogger.info("📦 응답 데이터 크기: \(data.count) bytes")
    
    if httpResponse.statusCode != 200 {
      let errorResponse = String(data: data, encoding: .utf8) ?? "Unknown error"
      debugLogger.error("❌ API 오류 응답: \(errorResponse)")
      throw NSError(domain: "API Error", code: httpResponse.statusCode, userInfo: [NSLocalizedDescriptionKey: errorResponse])
    }
    
    let jsonResponse = try JSONSerialization.jsonObject(with: data) as? [String: Any]
    let choices = jsonResponse?["choices"] as? [[String: Any]]
    let firstChoice = choices?.first
    let message = firstChoice?["message"] as? [String: Any]
    let content = message?["content"] as? String
    
    // 디버깅: GPT 응답 로깅
    debugLogger.info("✅ GPT API 응답 파싱 완료")
    debugLogger.info("📥 원본 응답: \(String(describing: jsonResponse))")
    
    if let content = content {
      debugLogger.info("💭 AI 응답 내용: \(content)")
    }
    
    if let usage = jsonResponse?["usage"] as? [String: Any] {
      debugLogger.info("📊 토큰 사용량: \(String(describing: usage))")
    }
    
    return content ?? "응답을 파싱할 수 없습니다."
  }
  
  private func parseHealthReport(_ response: String) -> [String: Any] {
    // JSON 응답을 파싱하여 구조화된 데이터로 변환
    if let data = response.data(using: .utf8),
       let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any] {
      debugLogger.info("✅ 건강 점검 응답 파싱 성공: \(String(describing: json))")
      return json
    }
    
    debugLogger.warning("⚠️ 건강 점검 응답 파싱 실패, 기본값 반환")
    // JSON 파싱 실패 시 기본값 반환
    return [
      "score": 75,
      "recommendations": ["GPT 응답을 파싱할 수 없습니다."],
      "warnings": ["응답 형식 오류"]
    ]
  }
  
  private func parseSecurityReport(_ response: String) -> [String: Any] {
    if let data = response.data(using: .utf8),
       let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any] {
      debugLogger.info("✅ 보안 점검 응답 파싱 성공: \(String(describing: json))")
      return json
    }
    
    debugLogger.warning("⚠️ 보안 점검 응답 파싱 실패, 기본값 반환")
    return [
      "score": 80,
      "threats": ["응답 파싱 오류"],
      "recommendations": ["GPT 응답 확인 필요"]
    ]
  }
  
  private func parseUpdateReport(_ response: String) -> [String: Any] {
    if let data = response.data(using: .utf8),
       let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any] {
      debugLogger.info("✅ 업데이트 권장사항 응답 파싱 성공: \(String(describing: json))")
      return json
    }
    
    debugLogger.warning("⚠️ 업데이트 권장사항 응답 파싱 실패, 기본값 반환")
    return [
      "recommendations": ["응답 파싱 오류"],
      "priority": "low"
    ]
  }
  
  @objc
  static func requiresMainQueueSetup() -> Bool {
    return false
  }
}
