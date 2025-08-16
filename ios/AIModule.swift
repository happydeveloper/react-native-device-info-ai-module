//
//  AIModule.swift
//  RNNativeModDemo
//
//  Created by beaker on 8/16/25.
//
//  AI 기반 디바이스 분석 및 권장사항 모듈
//  이 모듈은 디바이스 정보를 분석하여 AI 기반의 보안, 성능, 업데이트 권장사항을 제공합니다.
//

import Foundation
import React  // React Native 타입들을 사용하기 위해 필요
import UIKit  // UIDevice, UI 관련 기능 사용

// MARK: - AI 분석 결과 데이터 구조
struct AIAnalysisResult {
    let securityScore: Int           // 보안 점수 (0-100)
    let performanceScore: Int        // 성능 점수 (0-100)
    let updateRecommendations: [String]  // 업데이트 권장사항
    let securityRecommendations: [String]  // 보안 권장사항
    let performanceRecommendations: [String]  // 성능 권장사항
    let overallHealth: String        // 전체 상태 ("excellent", "good", "fair", "poor")
    let riskLevel: String            // 위험도 ("low", "medium", "high")
}

// MARK: - AI 기반 React Native 네이티브 모듈
@objc(AIModule)  // Objective-C에서 "AIModule" 이름으로 접근 가능
class AIModule: NSObject {  // NSObject 상속이 필수

    // MARK: - Public Methods (React Native에서 호출)

    /// 디바이스 정보를 AI로 분석하여 권장사항 제공
    /// - Parameters:
    ///   - resolve: 성공 시 호출할 콜백 (Promise.resolve)
    ///   - reject: 실패 시 호출할 콜백 (Promise.reject)
    @objc
    func analyzeDeviceWithAI(_ resolve: @escaping RCTPromiseResolveBlock, rejecter reject: @escaping RCTPromiseRejectBlock) {
        do {
            // 디바이스 정보 수집
            let deviceInfo = collectDeviceInfo()
            
            // AI 분석 수행
            let analysisResult = performAIAnalysis(deviceInfo: deviceInfo)
            
            // 결과를 Dictionary로 변환하여 반환
            let result: [String: Any] = [
                "securityScore": analysisResult.securityScore,
                "performanceScore": analysisResult.performanceScore,
                "updateRecommendations": analysisResult.updateRecommendations,
                "securityRecommendations": analysisResult.securityRecommendations,
                "performanceRecommendations": analysisResult.performanceRecommendations,
                "overallHealth": analysisResult.overallHealth,
                "riskLevel": analysisResult.riskLevel,
                "analysisTimestamp": Date().timeIntervalSince1970,
                "deviceInfo": deviceInfo
            ]
            
            // 성공적으로 분석 결과를 반환
            resolve(result)
        } catch {
            // 에러 발생 시 reject 호출
            reject("AI_ANALYSIS_ERROR", "AI 분석 중 오류가 발생했습니다: \(error.localizedDescription)", error)
        }
    }

    /// 보안 점수 계산
    /// - Parameters:
    ///   - resolve: 성공 시 호출할 콜백
    ///   - reject: 실패 시 호출할 콜백
    @objc
    func calculateSecurityScore(_ resolve: @escaping RCTPromiseResolveBlock, rejecter reject: @escaping RCTPromiseRejectBlock) {
        do {
            let deviceInfo = collectDeviceInfo()
            let securityScore = calculateSecurityScore(deviceInfo: deviceInfo)
            
            let result: [String: Any] = [
                "securityScore": securityScore,
                "details": [
                    "iosVersion": deviceInfo["systemVersion"] ?? "unknown",
                    "deviceModel": deviceInfo["deviceModel"] ?? "unknown",
                    "lastUpdateCheck": Date().timeIntervalSince1970
                ]
            ]
            
            resolve(result)
        } catch {
            reject("SECURITY_SCORE_ERROR", "보안 점수 계산 중 오류가 발생했습니다", error)
        }
    }

    /// 성능 최적화 권장사항 생성
    /// - Parameters:
    ///   - resolve: 성공 시 호출할 콜백
    ///   - reject: 실패 시 호출할 콜백
    @objc
    func getPerformanceRecommendations(_ resolve: @escaping RCTPromiseResolveBlock, rejecter reject: @escaping RCTPromiseRejectBlock) {
        do {
            let deviceInfo = collectDeviceInfo()
            let recommendations = generatePerformanceRecommendations(deviceInfo: deviceInfo)
            
            let result: [String: Any] = [
                "recommendations": recommendations,
                "priority": "high",
                "estimatedImpact": "medium"
            ]
            
            resolve(result)
        } catch {
            reject("PERFORMANCE_RECOMMENDATIONS_ERROR", "성능 권장사항 생성 중 오류가 발생했습니다", error)
        }
    }

    // MARK: - Private Helper Methods

    /// 디바이스 정보 수집
    /// - Returns: 디바이스 정보 Dictionary
    private func collectDeviceInfo() -> [String: Any] {
        let device = UIDevice.current
        
        // 배터리 모니터링 활성화
        device.isBatteryMonitoringEnabled = true
        
        // 시스템 정보
        var systemInfo = utsname()
        uname(&systemInfo)
        
        let machineMirror = Mirror(reflecting: systemInfo.machine)
        let identifier = machineMirror.children.reduce("") { identifier, element in
            guard let value = element.value as? Int8, value != 0 else { return identifier }
            return identifier + String(UnicodeScalar(UInt8(value)))
        }
        
        return [
            "systemVersion": device.systemVersion,
            "deviceModel": identifier,
            "deviceName": device.name,
            "batteryLevel": device.batteryLevel,
            "batteryState": getBatteryStateString(device.batteryState),
            "totalDiskSpace": getTotalDiskSpace(),
            "freeDiskSpace": getFreeDiskSpace(),
            "memoryInfo": getMemoryInfo()
        ]
    }

    /// AI 분석 수행
    /// - Parameter deviceInfo: 디바이스 정보
    /// - Returns: AI 분석 결과
    private func performAIAnalysis(deviceInfo: [String: Any]) -> AIAnalysisResult {
        // 보안 점수 계산
        let securityScore = calculateSecurityScore(deviceInfo: deviceInfo)
        
        // 성능 점수 계산
        let performanceScore = calculatePerformanceScore(deviceInfo: deviceInfo)
        
        // 업데이트 권장사항 생성
        let updateRecommendations = generateUpdateRecommendations(deviceInfo: deviceInfo)
        
        // 보안 권장사항 생성
        let securityRecommendations = generateSecurityRecommendations(deviceInfo: deviceInfo)
        
        // 성능 권장사항 생성
        let performanceRecommendations = generatePerformanceRecommendations(deviceInfo: deviceInfo)
        
        // 전체 상태 평가
        let overallHealth = evaluateOverallHealth(securityScore: securityScore, performanceScore: performanceScore)
        
        // 위험도 평가
        let riskLevel = evaluateRiskLevel(securityScore: securityScore, deviceInfo: deviceInfo)
        
        return AIAnalysisResult(
            securityScore: securityScore,
            performanceScore: performanceScore,
            updateRecommendations: updateRecommendations,
            securityRecommendations: securityRecommendations,
            performanceRecommendations: performanceRecommendations,
            overallHealth: overallHealth,
            riskLevel: riskLevel
        )
    }

    /// 보안 점수 계산
    /// - Parameter deviceInfo: 디바이스 정보
    /// - Returns: 보안 점수 (0-100)
    private func calculateSecurityScore(deviceInfo: [String: Any]) -> Int {
        var score = 100
        
        // iOS 버전 체크
        if let systemVersion = deviceInfo["systemVersion"] as? String {
            let version = systemVersion.split(separator: ".").compactMap { Int($0) }
            if version.count >= 2 {
                let major = version[0]
                let minor = version[1]
                
                // iOS 17 미만은 보안 점수 감점
                if major < 17 {
                    score -= 20
                } else if major == 17 && minor < 5 {
                    score -= 10
                }
            }
        }
        
        // 디바이스 모델 체크 (오래된 기기)
        if let deviceModel = deviceInfo["deviceModel"] as? String {
            if deviceModel.contains("iPhone8") || deviceModel.contains("iPhone9") || deviceModel.contains("iPhone10") {
                score -= 15  // 오래된 기기는 보안 업데이트 지원 제한
            }
        }
        
        return max(0, score)
    }

    /// 성능 점수 계산
    /// - Parameter deviceInfo: 디바이스 정보
    /// - Returns: 성능 점수 (0-100)
    private func calculatePerformanceScore(deviceInfo: [String: Any]) -> Int {
        var score = 100
        
        // 디스크 공간 체크
        if let freeSpace = deviceInfo["freeDiskSpace"] as? Int64,
           let totalSpace = deviceInfo["totalDiskSpace"] as? Int64 {
            let freeSpaceGB = Double(freeSpace) / (1024 * 1024 * 1024)
            let totalSpaceGB = Double(totalSpace) / (1024 * 1024 * 1024)
            let usagePercentage = (totalSpaceGB - freeSpaceGB) / totalSpaceGB
            
            if usagePercentage > 0.9 {
                score -= 30  // 디스크 공간 부족
            } else if usagePercentage > 0.8 {
                score -= 20
            } else if usagePercentage > 0.7 {
                score -= 10
            }
        }
        
        // 배터리 상태 체크
        if let batteryLevel = deviceInfo["batteryLevel"] as? Float {
            if batteryLevel < 0.2 {
                score -= 15  // 배터리 부족으로 인한 성능 저하
            }
        }
        
        return max(0, score)
    }

    /// 업데이트 권장사항 생성
    /// - Parameter deviceInfo: 디바이스 정보
    /// - Returns: 업데이트 권장사항 배열
    private func generateUpdateRecommendations(deviceInfo: [String: Any]) -> [String] {
        var recommendations: [String] = []
        
        if let systemVersion = deviceInfo["systemVersion"] as? String {
            let version = systemVersion.split(separator: ".").compactMap { Int($0) }
            if version.count >= 2 {
                let major = version[0]
                let minor = version[1]
                
                if major < 17 {
                    recommendations.append("iOS 17 이상으로 업데이트하여 최신 보안 기능을 활용하세요")
                } else if major == 17 && minor < 5 {
                    recommendations.append("iOS 17.5 이상으로 업데이트하여 최신 보안 패치를 적용하세요")
                }
            }
        }
        
        if recommendations.isEmpty {
            recommendations.append("현재 최신 iOS 버전을 사용 중입니다")
        }
        
        return recommendations
    }

    /// 보안 권장사항 생성
    /// - Parameter deviceInfo: 디바이스 정보
    /// - Returns: 보안 권장사항 배열
    private func  generateSecurityRecommendations(deviceInfo: [String: Any]) -> [String] {
        var recommendations: [String] = []
        
        // 기본 보안 권장사항
        recommendations.append("Face ID 또는 Touch ID를 활성화하여 생체 인증을 사용하세요")
        recommendations.append("앱 스토어에서만 앱을 다운로드하여 악성 앱을 방지하세요")
        recommendations.append("정기적으로 앱을 업데이트하여 보안 취약점을 수정하세요")
        
        // 디바이스별 권장사항
        if let deviceModel = deviceInfo["deviceModel"] as? String {
            if deviceModel.contains("iPhone8") || deviceModel.contains("iPhone9") {
                recommendations.append("오래된 기기이므로 보안 업데이트 지원이 제한될 수 있습니다")
            }
        }
        
        return recommendations
    }

    /// 성능 권장사항 생성
    /// - Parameter deviceInfo: 디바이스 정보
    /// - Returns: 성능 권장사항 배열
    private func generatePerformanceRecommendations(deviceInfo: [String: Any]) -> [String] {
        var recommendations: [String] = []
        
        // 디스크 공간 관련
        if let freeSpace = deviceInfo["freeDiskSpace"] as? Int64 {
            let freeSpaceGB = Double(freeSpace) / (1024 * 1024 * 1024)
            if freeSpaceGB < 5.0 {
                recommendations.append("디스크 공간이 부족합니다. 불필요한 앱과 파일을 정리하세요")
            }
        }
        
        // 배터리 관련
        if let batteryLevel = deviceInfo["batteryLevel"] as? Float {
            if batteryLevel < 0.2 {
                recommendations.append("배터리가 부족합니다. 충전하거나 저전력 모드를 활성화하세요")
            }
        }
        
        // 일반적인 성능 권장사항
        recommendations.append("사용하지 않는 앱을 백그라운드에서 종료하세요")
        recommendations.append("정기적으로 디바이스를 재시작하여 메모리를 정리하세요")
        
        return recommendations
    }

    /// 전체 상태 평가
    /// - Parameters:
    ///   - securityScore: 보안 점수
    ///   - performanceScore: 성능 점수
    /// - Returns: 전체 상태 문자열
    private func evaluateOverallHealth(securityScore: Int, performanceScore: Int) -> String {
        let averageScore = (securityScore + performanceScore) / 2
        
        switch averageScore {
        case 90...100:
            return "excellent"
        case 75...89:
            return "good"
        case 60...74:
            return "fair"
        default:
            return "poor"
        }
    }

    /// 위험도 평가
    /// - Parameters:
    ///   - securityScore: 보안 점수
    ///   - deviceInfo: 디바이스 정보
    /// - Returns: 위험도 문자열
    private func evaluateRiskLevel(securityScore: Int, deviceInfo: [String: Any]) -> String {
        if securityScore < 50 {
            return "high"
        } else if securityScore < 75 {
            return "medium"
        } else {
            return "low"
        }
    }

    // MARK: - Utility Methods

    /// 배터리 상태를 문자열로 변환
    /// - Parameter state: 배터리 상태
    /// - Returns: 배터리 상태 문자열
    private func getBatteryStateString(_ state: UIDevice.BatteryState) -> String {
        switch state {
        case .unknown:
            return "unknown"
        case .unplugged:
            return "unplugged"
        case .charging:
            return "charging"
        case .full:
            return "full"
        @unknown default:
            return "unknown"
        }
    }

    /// 총 디스크 공간 가져오기
    /// - Returns: 총 디스크 공간 (바이트)
    private func getTotalDiskSpace() -> Int64 {
        do {
            let attributes = try FileManager.default.attributesOfFileSystem(forPath: NSHomeDirectory())
            return attributes[.systemSize] as? Int64 ?? 0
        } catch {
            return 0
        }
    }

    /// 사용 가능한 디스크 공간 가져오기
    /// - Returns: 사용 가능한 디스크 공간 (바이트)
    private func getFreeDiskSpace() -> Int64 {
        do {
            let attributes = try FileManager.default.attributesOfFileSystem(forPath: NSHomeDirectory())
            return attributes[.systemFreeSize] as? Int64 ?? 0
        } catch {
            return 0
        }
    }

    /// 메모리 정보 가져오기
    /// - Returns: 메모리 정보 Dictionary
    private func getMemoryInfo() -> [String: Any] {
        var info = mach_task_basic_info()
        var count = mach_msg_type_number_t(MemoryLayout<mach_task_basic_info>.size)/4
        
        let kerr: kern_return_t = withUnsafeMutablePointer(to: &info) {
            $0.withMemoryRebound(to: integer_t.self, capacity: 1) {
                task_info(mach_task_self_,
                         task_flavor_t(MACH_TASK_BASIC_INFO),
                         $0,
                         &count)
            }
        }
        
        if kerr == KERN_SUCCESS {
            return [
                "residentSize": info.resident_size,
                "virtualSize": info.virtual_size
            ]
        } else {
            return [
                "residentSize": 0,
                "virtualSize": 0
            ]
        }
    }

    // MARK: - React Native 모듈 설정

    /// 메인 스레드 사용 여부 결정
    /// - Returns: false (백그라운드 스레드에서 실행 가능)
    @objc
    static func requiresMainQueueSetup() -> Bool {
        return false
    }
}
