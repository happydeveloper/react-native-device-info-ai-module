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
    let thermalScore: Int            // 발열 점수 (0-100)
    let updateRecommendations: [String]  // 업데이트 권장사항
    let securityRecommendations: [String]  // 보안 권장사항
    let performanceRecommendations: [String]  // 성능 권장사항
    let thermalRecommendations: [String]  // 발열 관련 권장사항
    let overallHealth: String        // 전체 상태 ("excellent", "good", "fair", "poor")
    let riskLevel: String            // 위험도 ("low", "medium", "high")
    let thermalStatus: String        // 발열 상태 ("normal", "warning", "critical")
    let scoringDetails: ScoringDetails  // 점수 계산 상세 정보
}

// MARK: - 점수 계산 상세 정보 구조
struct ScoringDetails {
    let securityBreakdown: SecurityBreakdown      // 보안 점수 세부사항
    let performanceBreakdown: PerformanceBreakdown  // 성능 점수 세부사항
    let thermalBreakdown: ThermalBreakdown        // 발열 점수 세부사항
    let overallFormula: String                    // 전체 점수 계산식
    let gradeFormula: String                      // 등급 계산식
}

// MARK: - 보안 점수 세부사항
struct SecurityBreakdown {
    let baseScore: Int              // 기본 점수
    let iosVersionDeduction: Int    // iOS 버전 감점
    let deviceModelDeduction: Int   // 디바이스 모델 감점
    let finalScore: Int             // 최종 점수
    let formula: String             // 계산식
    let details: [String]           // 세부 설명
}

// MARK: - 성능 점수 세부사항
struct PerformanceBreakdown {
    let baseScore: Int              // 기본 점수
    let diskSpaceDeduction: Int     // 디스크 공간 감점
    let batteryDeduction: Int       // 배터리 상태 감점
    let finalScore: Int             // 최종 점수
    let formula: String             // 계산식
    let details: [String]           // 세부 설명
}

// MARK: - 발열 점수 세부사항
struct ThermalBreakdown {
    let baseScore: Int              // 기본 점수
    let chargingDeduction: Int      // 충전 상태 감점
    let batteryLevelDeduction: Int  // 배터리 레벨 감점
    let deviceModelDeduction: Int   // 디바이스 모델 감점
    let memoryDeduction: Int        // 메모리 사용량 감점
    let finalScore: Int             // 최종 점수
    let formula: String             // 계산식
    let details: [String]           // 세부 설명
}

// MARK: - 비교 분석 결과 데이터 구조
struct ComparativeAnalysisResult {
    let currentDevice: DeviceComparisonData      // 현재 디바이스 정보
    let comparisonTargets: [DeviceComparisonData]  // 비교 대상 디바이스들
    let performanceComparison: PerformanceComparison  // 성능 비교 결과
    let securityComparison: SecurityComparison      // 보안 비교 결과
    let overallRanking: OverallRanking            // 전체 순위
    let aiInsights: [String]                      // AI 인사이트
    let upgradeRecommendations: [String]          // 업그레이드 권장사항
}

// MARK: - 디바이스 비교 데이터
struct DeviceComparisonData {
    let name: String                // 디바이스 이름
    let model: String               // 모델명
    let releaseYear: Int            // 출시 연도
    let iosVersion: String          // iOS 버전
    let performanceScore: Int       // 성능 점수
    let securityScore: Int          // 보안 점수
    let thermalScore: Int           // 발열 점수
    let overallScore: Int           // 전체 점수
    let price: String               // 가격대
    let category: String            // 카테고리 (플래그십, 중급, 보급형)
}

// MARK: - 성능 비교 결과
struct PerformanceComparison {
    let currentRank: Int            // 현재 순위
    let totalDevices: Int           // 전체 디바이스 수
    let percentile: Int             // 백분위
    let performanceGap: [String: Int]  // 다른 디바이스와의 성능 차이
    let strengths: [String]         // 성능 강점
    let weaknesses: [String]        // 성능 약점
}

// MARK: - 보안 비교 결과
struct SecurityComparison {
    let currentRank: Int            // 현재 순위
    let totalDevices: Int           // 전체 디바이스 수
    let percentile: Int             // 백분위
    let securityGap: [String: Int]  // 다른 디바이스와의 보안 차이
    let securityFeatures: [String]  // 보안 기능
    let vulnerabilities: [String]   // 보안 취약점
}

// MARK: - 전체 순위
struct OverallRanking {
    let currentRank: Int            // 현재 순위
    let totalDevices: Int           // 전체 디바이스 수
    let percentile: Int             // 백분위
    let category: String            // 등급 (S, A, B, C, D)
    let marketPosition: String      // 시장 포지션
    let competitiveAdvantage: [String]  // 경쟁 우위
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
                "thermalScore": analysisResult.thermalScore,
                "updateRecommendations": analysisResult.updateRecommendations,
                "securityRecommendations": analysisResult.securityRecommendations,
                "performanceRecommendations": analysisResult.performanceRecommendations,
                "thermalRecommendations": analysisResult.thermalRecommendations,
                "overallHealth": analysisResult.overallHealth,
                "riskLevel": analysisResult.riskLevel,
                "thermalStatus": analysisResult.thermalStatus,
                "analysisTimestamp": Date().timeIntervalSince1970,
                "deviceInfo": deviceInfo,
                "scoringDetails": [
                    "securityBreakdown": [
                        "baseScore": analysisResult.scoringDetails.securityBreakdown.baseScore,
                        "iosVersionDeduction": analysisResult.scoringDetails.securityBreakdown.iosVersionDeduction,
                        "deviceModelDeduction": analysisResult.scoringDetails.securityBreakdown.deviceModelDeduction,
                        "finalScore": analysisResult.scoringDetails.securityBreakdown.finalScore,
                        "formula": analysisResult.scoringDetails.securityBreakdown.formula,
                        "details": analysisResult.scoringDetails.securityBreakdown.details
                    ],
                    "performanceBreakdown": [
                        "baseScore": analysisResult.scoringDetails.performanceBreakdown.baseScore,
                        "diskSpaceDeduction": analysisResult.scoringDetails.performanceBreakdown.diskSpaceDeduction,
                        "batteryDeduction": analysisResult.scoringDetails.performanceBreakdown.batteryDeduction,
                        "finalScore": analysisResult.scoringDetails.performanceBreakdown.finalScore,
                        "formula": analysisResult.scoringDetails.performanceBreakdown.formula,
                        "details": analysisResult.scoringDetails.performanceBreakdown.details
                    ],
                    "thermalBreakdown": [
                        "baseScore": analysisResult.scoringDetails.thermalBreakdown.baseScore,
                        "chargingDeduction": analysisResult.scoringDetails.thermalBreakdown.chargingDeduction,
                        "batteryLevelDeduction": analysisResult.scoringDetails.thermalBreakdown.batteryLevelDeduction,
                        "deviceModelDeduction": analysisResult.scoringDetails.thermalBreakdown.deviceModelDeduction,
                        "memoryDeduction": analysisResult.scoringDetails.thermalBreakdown.memoryDeduction,
                        "finalScore": analysisResult.scoringDetails.thermalBreakdown.finalScore,
                        "formula": analysisResult.scoringDetails.thermalBreakdown.formula,
                        "details": analysisResult.scoringDetails.thermalBreakdown.details
                    ],
                    "overallFormula": analysisResult.scoringDetails.overallFormula,
                    "gradeFormula": analysisResult.scoringDetails.gradeFormula
                ]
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

                /// AI 비교 분석 수행 (다른 디바이스들과 비교)
                /// - Parameters:
                ///   - resolve: 성공 시 호출할 콜백
                ///   - reject: 실패 시 호출할 콜백
                @objc
                func performComparativeAnalysis(_ resolve: @escaping RCTPromiseResolveBlock, rejecter reject: @escaping RCTPromiseRejectBlock) {
                    do {
                        let deviceInfo = collectDeviceInfo()
                        let comparativeResult = performComparativeAnalysis(deviceInfo: deviceInfo)

                        let result: [String: Any] = [
                            "currentDevice": comparativeResult.currentDevice,
                            "comparisonTargets": comparativeResult.comparisonTargets,
                            "performanceComparison": comparativeResult.performanceComparison,
                            "securityComparison": comparativeResult.securityComparison,
                            "overallRanking": comparativeResult.overallRanking,
                            "aiInsights": comparativeResult.aiInsights,
                            "upgradeRecommendations": comparativeResult.upgradeRecommendations
                        ]

                        resolve(result)
                    } catch {
                        reject("COMPARATIVE_ANALYSIS_ERROR", "비교 분석 중 오류가 발생했습니다", error)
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
            "memoryInfo": getMemoryInfo(),
            "thermalInfo": getThermalInfo()
        ]
    }

    /// AI 분석 수행
    /// - Parameter deviceInfo: 디바이스 정보
    /// - Returns: AI 분석 결과
    private func performAIAnalysis(deviceInfo: [String: Any]) -> AIAnalysisResult {
        // OpenAI 프롬프트 생성 및 로깅
        let openAIPrompt = generateOpenAIPrompt(deviceInfo: deviceInfo)
        print("🤖 OpenAI 프롬프트 전송:")
        print(openAIPrompt)
        
        // OpenAI 응답 시뮬레이션 및 로깅
        let openAIResponse = simulateOpenAIResponse(deviceInfo: deviceInfo)
        print("🤖 OpenAI 응답 수신:")
        print(openAIResponse)
        // 보안 점수 계산
        let securityBreakdown = calculateSecurityScore(deviceInfo: deviceInfo)
        
        // 성능 점수 계산
        let performanceBreakdown = calculatePerformanceScore(deviceInfo: deviceInfo)
        
        // 발열 점수 계산
        let thermalBreakdown = calculateThermalScore(deviceInfo: deviceInfo)
        
        // 업데이트 권장사항 생성
        let updateRecommendations = generateUpdateRecommendations(deviceInfo: deviceInfo)
        
        // 보안 권장사항 생성
        let securityRecommendations = generateSecurityRecommendations(deviceInfo: deviceInfo)
        
        // 성능 권장사항 생성
        let performanceRecommendations = generatePerformanceRecommendations(deviceInfo: deviceInfo)
        
        // 발열 권장사항 생성
        let thermalRecommendations = generateThermalRecommendations(deviceInfo: deviceInfo)
        
        // 전체 상태 평가
        let overallHealth = evaluateOverallHealth(securityScore: securityBreakdown.finalScore, performanceScore: performanceBreakdown.finalScore, thermalScore: thermalBreakdown.finalScore)
        
        // 위험도 평가
        let riskLevel = evaluateRiskLevel(securityScore: securityBreakdown.finalScore, deviceInfo: deviceInfo)
        
        // 발열 상태 평가
        let thermalStatus = evaluateThermalStatus(thermalScore: thermalBreakdown.finalScore, deviceInfo: deviceInfo)
        
        // 점수 계산 상세 정보 생성
        let overallFormula = "전체 점수 = (보안\(securityBreakdown.finalScore) + 성능\(performanceBreakdown.finalScore) + 발열\(thermalBreakdown.finalScore)) ÷ 3 = \(overallHealth) 등급"
        let gradeFormula = "등급 기준: 90-100=excellent, 75-89=good, 60-74=fair, 0-59=poor"
        
        let scoringDetails = ScoringDetails(
            securityBreakdown: securityBreakdown,
            performanceBreakdown: performanceBreakdown,
            thermalBreakdown: thermalBreakdown,
            overallFormula: overallFormula,
            gradeFormula: gradeFormula
        )
        
        return AIAnalysisResult(
            securityScore: securityBreakdown.finalScore,
            performanceScore: performanceBreakdown.finalScore,
            thermalScore: thermalBreakdown.finalScore,
            updateRecommendations: updateRecommendations,
            securityRecommendations: securityRecommendations,
            performanceRecommendations: performanceRecommendations,
            thermalRecommendations: thermalRecommendations,
            overallHealth: overallHealth,
            riskLevel: riskLevel,
            thermalStatus: thermalStatus,
            scoringDetails: scoringDetails
        )
    }

    /// 보안 점수 계산
    /// - Parameter deviceInfo: 디바이스 정보
    /// - Returns: 보안 점수 세부사항
    private func calculateSecurityScore(deviceInfo: [String: Any]) -> SecurityBreakdown {
        let baseScore = 100
        var iosVersionDeduction = 0
        var deviceModelDeduction = 0
        var details: [String] = []
        
        // iOS 버전 체크
        if let systemVersion = deviceInfo["systemVersion"] as? String {
            let version = systemVersion.split(separator: ".").compactMap { Int($0) }
            if version.count >= 2 {
                let major = version[0]
                let minor = version[1]
                
                // iOS 17 미만은 보안 점수 감점
                if major < 17 {
                    iosVersionDeduction = 20
                    details.append("iOS \(major).\(minor): 최신 보안 기능 부족 (-20점)")
                } else if major == 17 && minor < 5 {
                    iosVersionDeduction = 10
                    details.append("iOS \(major).\(minor): 보안 패치 업데이트 필요 (-10점)")
                } else {
                    details.append("iOS \(major).\(minor): 최신 보안 버전 사용 중")
                }
            }
        }
        
        // 디바이스 모델 체크 (오래된 기기)
        if let deviceModel = deviceInfo["deviceModel"] as? String {
            if deviceModel.contains("iPhone8") || deviceModel.contains("iPhone9") || deviceModel.contains("iPhone10") {
                deviceModelDeduction = 15
                details.append("\(deviceModel): 오래된 기기로 보안 업데이트 지원 제한 (-15점)")
            } else {
                details.append("\(deviceModel): 최신 기기로 보안 업데이트 지원")
            }
        }
        
        let finalScore = max(0, baseScore - iosVersionDeduction - deviceModelDeduction)
        let formula = "보안 점수 = \(baseScore) - iOS버전감점(\(iosVersionDeduction)) - 기기모델감점(\(deviceModelDeduction)) = \(finalScore)점"
        
        return SecurityBreakdown(
            baseScore: baseScore,
            iosVersionDeduction: iosVersionDeduction,
            deviceModelDeduction: deviceModelDeduction,
            finalScore: finalScore,
            formula: formula,
            details: details
        )
    }

    /// 성능 점수 계산
    /// - Parameter deviceInfo: 디바이스 정보
    /// - Returns: 성능 점수 세부사항
    private func calculatePerformanceScore(deviceInfo: [String: Any]) -> PerformanceBreakdown {
        let baseScore = 100
        var diskSpaceDeduction = 0
        var batteryDeduction = 0
        var details: [String] = []
        
        // 디스크 공간 체크
        if let freeSpace = deviceInfo["freeDiskSpace"] as? Int64,
           let totalSpace = deviceInfo["totalDiskSpace"] as? Int64 {
            let freeSpaceGB = Double(freeSpace) / (1024 * 1024 * 1024)
            let totalSpaceGB = Double(totalSpace) / (1024 * 1024 * 1024)
            let usagePercentage = (totalSpaceGB - freeSpaceGB) / totalSpaceGB
            
            if usagePercentage > 0.9 {
                diskSpaceDeduction = 30
                details.append("디스크 사용률 \(Int(usagePercentage * 100))%: 공간 부족으로 성능 저하 (-30점)")
            } else if usagePercentage > 0.8 {
                diskSpaceDeduction = 20
                details.append("디스크 사용률 \(Int(usagePercentage * 100))%: 공간 부족 주의 (-20점)")
            } else if usagePercentage > 0.7 {
                diskSpaceDeduction = 10
                details.append("디스크 사용률 \(Int(usagePercentage * 100))%: 공간 부족 경고 (-10점)")
            } else {
                details.append("디스크 사용률 \(Int(usagePercentage * 100))%: 충분한 공간 확보")
            }
        }
        
        // 배터리 상태 체크
        if let batteryLevel = deviceInfo["batteryLevel"] as? Float {
            if batteryLevel < 0.2 {
                batteryDeduction = 15
                details.append("배터리 \(Int(batteryLevel * 100))%: 부족으로 인한 성능 저하 (-15점)")
            } else {
                details.append("배터리 \(Int(batteryLevel * 100))%: 충분한 배터리 확보")
            }
        }
        
        let finalScore = max(0, baseScore - diskSpaceDeduction - batteryDeduction)
        let formula = "성능 점수 = \(baseScore) - 디스크공간감점(\(diskSpaceDeduction)) - 배터리감점(\(batteryDeduction)) = \(finalScore)점"
        
        return PerformanceBreakdown(
            baseScore: baseScore,
            diskSpaceDeduction: diskSpaceDeduction,
            batteryDeduction: batteryDeduction,
            finalScore: finalScore,
            formula: formula,
            details: details
        )
    }

    /// 발열 점수 계산
    /// - Parameter deviceInfo: 디바이스 정보
    /// - Returns: 발열 점수 세부사항
    private func calculateThermalScore(deviceInfo: [String: Any]) -> ThermalBreakdown {
        let baseScore = 100
        var chargingDeduction = 0
        var batteryLevelDeduction = 0
        var deviceModelDeduction = 0
        var memoryDeduction = 0
        var details: [String] = []
        
        // 배터리 상태 체크 (충전 중일 때 발열 증가)
        if let batteryState = deviceInfo["batteryState"] as? String {
            if batteryState == "charging" {
                chargingDeduction = 10
                details.append("충전 중: 발열 증가로 인한 감점 (-10점)")
            } else {
                details.append("충전 중 아님: 발열 위험 낮음")
            }
        }
        
        // 배터리 레벨 체크 (낮은 배터리에서 고부하 사용 시 발열)
        if let batteryLevel = deviceInfo["batteryLevel"] as? Float {
            if batteryLevel < 0.2 {
                batteryLevelDeduction = 15
                details.append("배터리 \(Int(batteryLevel * 100))%: 부족으로 인한 발열 위험 (-15점)")
            } else {
                details.append("배터리 \(Int(batteryLevel * 100))%: 충분한 배터리로 발열 위험 낮음")
            }
        }
        
        // 디바이스 모델 체크 (오래된 기기는 발열 관리가 어려움)
        if let deviceModel = deviceInfo["deviceModel"] as? String {
            if deviceModel.contains("iPhone8") || deviceModel.contains("iPhone9") || deviceModel.contains("iPhone10") {
                deviceModelDeduction = 20
                details.append("\(deviceModel): 오래된 기기로 발열 관리 제한 (-20점)")
            } else {
                details.append("\(deviceModel): 최신 기기로 발열 관리 우수")
            }
        }
        
        // 메모리 사용량 체크 (높은 메모리 사용 시 발열)
        if let memoryInfo = deviceInfo["memoryInfo"] as? [String: Any],
           let residentSize = memoryInfo["residentSize"] as? UInt64 {
            let residentSizeGB = Double(residentSize) / (1024 * 1024 * 1024)
            if residentSizeGB > 2.0 {
                memoryDeduction = 15
                details.append("메모리 사용량 \(String(format: "%.1f", residentSizeGB))GB: 높은 사용량으로 발열 증가 (-15점)")
            } else {
                details.append("메모리 사용량 \(String(format: "%.1f", residentSizeGB))GB: 적정 수준으로 발열 위험 낮음")
            }
        }
        
        let finalScore = max(0, baseScore - chargingDeduction - batteryLevelDeduction - deviceModelDeduction - memoryDeduction)
        let formula = "발열 점수 = \(baseScore) - 충전감점(\(chargingDeduction)) - 배터리레벨감점(\(batteryLevelDeduction)) - 기기모델감점(\(deviceModelDeduction)) - 메모리감점(\(memoryDeduction)) = \(finalScore)점"
        
        return ThermalBreakdown(
            baseScore: baseScore,
            chargingDeduction: chargingDeduction,
            batteryLevelDeduction: batteryLevelDeduction,
            deviceModelDeduction: deviceModelDeduction,
            memoryDeduction: memoryDeduction,
            finalScore: finalScore,
            formula: formula,
            details: details
        )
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
    private func generateSecurityRecommendations(deviceInfo: [String: Any]) -> [String] {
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

    /// 발열 권장사항 생성
    /// - Parameter deviceInfo: 디바이스 정보
    /// - Returns: 발열 관련 권장사항 배열
    private func generateThermalRecommendations(deviceInfo: [String: Any]) -> [String] {
        var recommendations: [String] = []
        
        // 기본 발열 관리 권장사항
        recommendations.append("디바이스를 통풍이 잘 되는 곳에 두고 사용하세요")
        recommendations.append("직사광선이나 뜨거운 곳에 디바이스를 두지 마세요")
        
        // 배터리 상태별 권장사항
        if let batteryState = deviceInfo["batteryState"] as? String {
            if batteryState == "charging" {
                recommendations.append("충전 중일 때는 고부하 앱 사용을 자제하세요")
                recommendations.append("충전 중 발열이 심하면 충전을 일시 중단하세요")
            }
        }
        
        // 배터리 레벨별 권장사항
        if let batteryLevel = deviceInfo["batteryLevel"] as? Float {
            if batteryLevel < 0.2 {
                recommendations.append("배터리가 부족할 때는 고성능 앱 사용을 줄이세요")
                recommendations.append("저전력 모드를 활성화하여 발열을 줄이세요")
            }
        }
        
        // 디바이스 모델별 권장사항
        if let deviceModel = deviceInfo["deviceModel"] as? String {
            if deviceModel.contains("iPhone8") || deviceModel.contains("iPhone9") || deviceModel.contains("iPhone10") {
                recommendations.append("오래된 기기는 발열 관리가 어려우니 주의하세요")
                recommendations.append("장시간 고부하 사용을 피하고 적절한 휴식을 주세요")
            }
        }
        
        // 메모리 사용량별 권장사항
        if let memoryInfo = deviceInfo["memoryInfo"] as? [String: Any],
           let residentSize = memoryInfo["residentSize"] as? UInt64 {
            let residentSizeGB = Double(residentSize) / (1024 * 1024 * 1024)
            if residentSizeGB > 2.0 {
                recommendations.append("메모리 사용량이 높습니다. 불필요한 앱을 종료하세요")
                recommendations.append("디바이스를 재시작하여 메모리를 정리하세요")
            }
        }
        
        return recommendations
    }

    /// 전체 상태 평가
    /// - Parameters:
    ///   - securityScore: 보안 점수
    ///   - performanceScore: 성능 점수
    ///   - thermalScore: 발열 점수
    /// - Returns: 전체 상태 문자열
    private func evaluateOverallHealth(securityScore: Int, performanceScore: Int, thermalScore: Int) -> String {
        let averageScore = (securityScore + performanceScore + thermalScore) / 3
        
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

    /// 발열 상태 평가
    /// - Parameters:
    ///   - thermalScore: 발열 점수
    ///   - deviceInfo: 디바이스 정보
    /// - Returns: 발열 상태 문자열
    private func evaluateThermalStatus(thermalScore: Int, deviceInfo: [String: Any]) -> String {
        if thermalScore >= 80 {
            return "normal"
        } else if thermalScore >= 60 {
            return "warning"
        } else {
            return "critical"
        }
    }

    /// 비교 분석 수행
    /// - Parameter deviceInfo: 디바이스 정보
    /// - Returns: 비교 분석 결과
    private func performComparativeAnalysis(deviceInfo: [String: Any]) -> ComparativeAnalysisResult {
        // 현재 디바이스 정보 생성
        let currentDevice = createCurrentDeviceData(deviceInfo: deviceInfo)
        
        // 비교 대상 디바이스들 생성
        let comparisonTargets = createComparisonTargets()
        
        // 성능 비교 분석
        let performanceComparison = analyzePerformanceComparison(currentDevice: currentDevice, targets: comparisonTargets)
        
        // 보안 비교 분석
        let securityComparison = analyzeSecurityComparison(currentDevice: currentDevice, targets: comparisonTargets)
        
        // 전체 순위 분석
        let overallRanking = analyzeOverallRanking(currentDevice: currentDevice, targets: comparisonTargets)
        
        // AI 인사이트 생성
        let aiInsights = generateAIInsights(currentDevice: currentDevice, performance: performanceComparison, security: securityComparison)
        
        // 업그레이드 권장사항 생성
        let upgradeRecommendations = generateUpgradeRecommendations(currentDevice: currentDevice, ranking: overallRanking)
        
        return ComparativeAnalysisResult(
            currentDevice: currentDevice,
            comparisonTargets: comparisonTargets,
            performanceComparison: performanceComparison,
            securityComparison: securityComparison,
            overallRanking: overallRanking,
            aiInsights: aiInsights,
            upgradeRecommendations: upgradeRecommendations
        )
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

    /// 발열 정보 가져오기
    /// - Returns: 발열 관련 정보 Dictionary
    private func getThermalInfo() -> [String: Any] {
        // iOS에서는 직접적인 온도 센서 접근이 제한적이므로
        // 간접적인 발열 지표들을 수집
        
        let device = UIDevice.current
        
        // CPU 사용률 추정 (간접적 지표)
        var cpuInfo = processor_info_array_t.allocate(capacity: Int(HOST_CPU_LOAD_INFO_COUNT))
        var numCpuInfo: mach_msg_type_number_t = 0
        var numCpus: natural_t = 0
        
        let result = host_processor_info(mach_host_self(), PROCESSOR_CPU_LOAD_INFO, &numCpus, &cpuInfo, &numCpuInfo)
        
        var cpuUsage: Double = 0.0
        if result == KERN_SUCCESS {
            // CPU 사용률 계산 (간단한 추정)
            let user = Double(cpuInfo[Int(CPU_STATE_USER)])
            let system = Double(cpuInfo[Int(CPU_STATE_SYSTEM)])
            let idle = Double(cpuInfo[Int(CPU_STATE_IDLE)])
            let total = user + system + idle
            
            if total > 0 {
                cpuUsage = ((user + system) / total) * 100.0
            }
        }
        
        cpuInfo.deallocate()
        
        // 배터리 온도 상태 (간접적 지표)
        let batteryLevel = device.batteryLevel
        let isCharging = device.batteryState == .charging
        
        // 발열 위험도 계산
        var thermalRisk = "low"
        if isCharging && cpuUsage > 70 {
            thermalRisk = "high"
        } else if isCharging || cpuUsage > 80 {
            thermalRisk = "medium"
        }
        
        return [
            "cpuUsage": cpuUsage,
            "isCharging": isCharging,
            "batteryLevel": batteryLevel,
            "thermalRisk": thermalRisk,
            "timestamp": Date().timeIntervalSince1970
        ]
    }

    // MARK: - 비교 분석 관련 함수들

    /// 현재 디바이스 데이터 생성
    /// - Parameter deviceInfo: 디바이스 정보
    /// - Returns: 현재 디바이스 비교 데이터
    private func createCurrentDeviceData(deviceInfo: [String: Any]) -> DeviceComparisonData {
        let deviceModel = deviceInfo["deviceModel"] as? String ?? "unknown"
        let systemVersion = deviceInfo["systemVersion"] as? String ?? "unknown"
        
        // 디바이스 모델별 정보 추출
        let (name, releaseYear, price, category) = getDeviceInfoFromModel(deviceModel)
        
        // 점수 계산
        let securityBreakdown = calculateSecurityScore(deviceInfo: deviceInfo)
        let performanceBreakdown = calculatePerformanceScore(deviceInfo: deviceInfo)
        let thermalBreakdown = calculateThermalScore(deviceInfo: deviceInfo)
        
        let overallScore = (securityBreakdown.finalScore + performanceBreakdown.finalScore + thermalBreakdown.finalScore) / 3
        
        return DeviceComparisonData(
            name: name,
            model: deviceModel,
            releaseYear: releaseYear,
            iosVersion: systemVersion,
            performanceScore: performanceBreakdown.finalScore,
            securityScore: securityBreakdown.finalScore,
            thermalScore: thermalBreakdown.finalScore,
            overallScore: overallScore,
            price: price,
            category: category
        )
    }

    /// 디바이스 모델에서 정보 추출
    /// - Parameter model: 디바이스 모델
    /// - Returns: (이름, 출시연도, 가격대, 카테고리)
    private func getDeviceInfoFromModel(_ model: String) -> (String, Int, String, String) {
        if model.contains("iPhone16") {
            return ("iPhone 15 Pro", 2023, "130만원대", "플래그십")
        } else if model.contains("iPhone15") {
            return ("iPhone 15", 2023, "100만원대", "중급")
        } else if model.contains("iPhone14") {
            return ("iPhone 14", 2022, "90만원대", "중급")
        } else if model.contains("iPhone13") {
            return ("iPhone 13", 2021, "80만원대", "보급형")
        } else if model.contains("iPhone12") {
            return ("iPhone 12", 2020, "70만원대", "보급형")
        } else if model.contains("iPhone11") {
            return ("iPhone 11", 2019, "60만원대", "보급형")
        } else if model.contains("iPhone10") || model.contains("iPhone9") || model.contains("iPhone8") {
            return ("iPhone X/8", 2017, "50만원대", "보급형")
        } else {
            return ("Unknown iPhone", 2020, "N/A", "Unknown")
        }
    }

    /// 비교 대상 디바이스들 생성
    /// - Returns: 비교 대상 디바이스 배열
    private func createComparisonTargets() -> [DeviceComparisonData] {
        return [
            // 플래그십 디바이스들
            DeviceComparisonData(
                name: "iPhone 15 Pro Max",
                model: "iPhone16,2",
                releaseYear: 2023,
                iosVersion: "17.5",
                performanceScore: 95,
                securityScore: 98,
                thermalScore: 92,
                overallScore: 95,
                price: "150만원대",
                category: "플래그십"
            ),
            DeviceComparisonData(
                name: "iPhone 15 Pro",
                model: "iPhone16,1",
                releaseYear: 2023,
                iosVersion: "17.5",
                performanceScore: 93,
                securityScore: 98,
                thermalScore: 90,
                overallScore: 94,
                price: "130만원대",
                category: "플래그십"
            ),
            
            // 중급 디바이스들
            DeviceComparisonData(
                name: "iPhone 15",
                model: "iPhone15,4",
                releaseYear: 2023,
                iosVersion: "17.5",
                performanceScore: 88,
                securityScore: 95,
                thermalScore: 85,
                overallScore: 89,
                price: "100만원대",
                category: "중급"
            ),
            DeviceComparisonData(
                name: "iPhone 14",
                model: "iPhone14,7",
                releaseYear: 2022,
                iosVersion: "17.5",
                performanceScore: 85,
                securityScore: 92,
                thermalScore: 82,
                overallScore: 86,
                price: "90만원대",
                category: "중급"
            ),
            
            // 보급형 디바이스들
            DeviceComparisonData(
                name: "iPhone 13",
                model: "iPhone13,2",
                releaseYear: 2021,
                iosVersion: "17.5",
                performanceScore: 80,
                securityScore: 88,
                thermalScore: 78,
                overallScore: 82,
                price: "80만원대",
                category: "보급형"
            ),
            DeviceComparisonData(
                name: "iPhone 12",
                model: "iPhone12,1",
                releaseYear: 2020,
                iosVersion: "17.5",
                performanceScore: 75,
                securityScore: 85,
                thermalScore: 72,
                overallScore: 77,
                price: "70만원대",
                category: "보급형"
            ),
            
            // 오래된 디바이스들
            DeviceComparisonData(
                name: "iPhone 11",
                model: "iPhone11,8",
                releaseYear: 2019,
                iosVersion: "17.5",
                performanceScore: 70,
                securityScore: 80,
                thermalScore: 68,
                overallScore: 73,
                price: "60만원대",
                category: "보급형"
            ),
            DeviceComparisonData(
                name: "iPhone XR",
                model: "iPhone10,3",
                releaseYear: 2018,
                iosVersion: "17.5",
                performanceScore: 65,
                securityScore: 75,
                thermalScore: 62,
                overallScore: 67,
                price: "50만원대",
                category: "보급형"
            )
        ]
    }

    /// 성능 비교 분석
    /// - Parameters:
    ///   - currentDevice: 현재 디바이스
    ///   - targets: 비교 대상들
    /// - Returns: 성능 비교 결과
    private func analyzePerformanceComparison(currentDevice: DeviceComparisonData, targets: [DeviceComparisonData]) -> PerformanceComparison {
        // 전체 디바이스에 현재 디바이스 포함하여 정렬
        var allDevices = targets + [currentDevice]
        allDevices.sort { $0.performanceScore > $1.performanceScore }
        
        // 현재 디바이스 순위 찾기
        let currentRank = allDevices.firstIndex { $0.model == currentDevice.model } ?? 0
        let totalDevices = allDevices.count
        let percentile = Int((Double(totalDevices - currentRank) / Double(totalDevices)) * 100)
        
        // 성능 차이 계산
        var performanceGap: [String: Int] = [:]
        for target in targets {
            let gap = currentDevice.performanceScore - target.performanceScore
            performanceGap[target.name] = gap
        }
        
        // 강점과 약점 분석
        var strengths: [String] = []
        var weaknesses: [String] = []
        
        if currentDevice.performanceScore >= 90 {
            strengths.append("최고 수준의 성능")
        } else if currentDevice.performanceScore >= 80 {
            strengths.append("양호한 성능")
        }
        
        if currentDevice.performanceScore < 70 {
            weaknesses.append("성능 개선 필요")
        }
        
        // 디스크 공간 관련
        if currentDevice.overallScore >= 85 {
            strengths.append("충분한 저장 공간")
        } else {
            weaknesses.append("저장 공간 부족")
        }
        
        return PerformanceComparison(
            currentRank: currentRank + 1,
            totalDevices: totalDevices,
            percentile: percentile,
            performanceGap: performanceGap,
            strengths: strengths,
            weaknesses: weaknesses
        )
    }

    /// 보안 비교 분석
    /// - Parameters:
    ///   - currentDevice: 현재 디바이스
    ///   - targets: 비교 대상들
    /// - Returns: 보안 비교 결과
    private func analyzeSecurityComparison(currentDevice: DeviceComparisonData, targets: [DeviceComparisonData]) -> SecurityComparison {
        // 전체 디바이스에 현재 디바이스 포함하여 정렬
        var allDevices = targets + [currentDevice]
        allDevices.sort { $0.securityScore > $1.securityScore }
        
        // 현재 디바이스 순위 찾기
        let currentRank = allDevices.firstIndex { $0.model == currentDevice.model } ?? 0
        let totalDevices = allDevices.count
        let percentile = Int((Double(totalDevices - currentRank) / Double(totalDevices)) * 100)
        
        // 보안 차이 계산
        var securityGap: [String: Int] = [:]
        for target in targets {
            let gap = currentDevice.securityScore - target.securityScore
            securityGap[target.name] = gap
        }
        
        // 보안 기능과 취약점 분석
        var securityFeatures: [String] = []
        var vulnerabilities: [String] = []
        
        if currentDevice.securityScore >= 95 {
            securityFeatures.append("최신 보안 기능")
            securityFeatures.append("정기 보안 업데이트")
        } else if currentDevice.securityScore >= 85 {
            securityFeatures.append("기본 보안 기능")
        }
        
        if currentDevice.securityScore < 80 {
            vulnerabilities.append("보안 업데이트 필요")
        }
        
        if currentDevice.releaseYear < 2020 {
            vulnerabilities.append("오래된 기기로 보안 제한")
        }
        
        return SecurityComparison(
            currentRank: currentRank + 1,
            totalDevices: totalDevices,
            percentile: percentile,
            securityGap: securityGap,
            securityFeatures: securityFeatures,
            vulnerabilities: vulnerabilities
        )
    }

    /// 전체 순위 분석
    /// - Parameters:
    ///   - currentDevice: 현재 디바이스
    ///   - targets: 비교 대상들
    /// - Returns: 전체 순위 결과
    private func analyzeOverallRanking(currentDevice: DeviceComparisonData, targets: [DeviceComparisonData]) -> OverallRanking {
        // 전체 디바이스에 현재 디바이스 포함하여 정렬
        var allDevices = targets + [currentDevice]
        allDevices.sort { $0.overallScore > $1.overallScore }
        
        // 현재 디바이스 순위 찾기
        let currentRank = allDevices.firstIndex { $0.model == currentDevice.model } ?? 0
        let totalDevices = allDevices.count
        let percentile = Int((Double(totalDevices - currentRank) / Double(totalDevices)) * 100)
        
        // 등급 결정
        let category: String
        if currentDevice.overallScore >= 90 {
            category = "S"
        } else if currentDevice.overallScore >= 80 {
            category = "A"
        } else if currentDevice.overallScore >= 70 {
            category = "B"
        } else if currentDevice.overallScore >= 60 {
            category = "C"
        } else {
            category = "D"
        }
        
        // 시장 포지션 결정
        let marketPosition: String
        if currentDevice.overallScore >= 90 {
            marketPosition = "프리미엄"
        } else if currentDevice.overallScore >= 80 {
            marketPosition = "고급"
        } else if currentDevice.overallScore >= 70 {
            marketPosition = "중급"
        } else {
            marketPosition = "보급형"
        }
        
        // 경쟁 우위 분석
        var competitiveAdvantage: [String] = []
        if currentDevice.overallScore >= 85 {
            competitiveAdvantage.append("전체적으로 우수한 성능")
        }
        if currentDevice.securityScore >= 90 {
            competitiveAdvantage.append("높은 보안 수준")
        }
        if currentDevice.thermalScore >= 85 {
            competitiveAdvantage.append("효율적인 발열 관리")
        }
        
        return OverallRanking(
            currentRank: currentRank + 1,
            totalDevices: totalDevices,
            percentile: percentile,
            category: category,
            marketPosition: marketPosition,
            competitiveAdvantage: competitiveAdvantage
        )
    }

    /// AI 인사이트 생성
    /// - Parameters:
    ///   - currentDevice: 현재 디바이스
    ///   - performance: 성능 비교 결과
    ///   - security: 보안 비교 결과
    /// - Returns: AI 인사이트 배열
    private func generateAIInsights(currentDevice: DeviceComparisonData, performance: PerformanceComparison, security: SecurityComparison) -> [String] {
        var insights: [String] = []
        
        // 성능 관련 인사이트
        if performance.percentile >= 80 {
            insights.append("현재 디바이스는 상위 20%에 속하는 우수한 성능을 보여줍니다")
        } else if performance.percentile >= 60 {
            insights.append("성능은 중상위권으로, 대부분의 사용자에게 충분합니다")
        } else {
            insights.append("성능 개선이 필요하지만, 기본적인 사용에는 문제가 없습니다")
        }
        
        // 보안 관련 인사이트
        if security.percentile >= 80 {
            insights.append("보안 수준이 매우 높아 안전한 사용이 가능합니다")
        } else if security.percentile >= 60 {
            insights.append("보안은 적정 수준이지만, 정기적인 업데이트가 필요합니다")
        } else {
            insights.append("보안 강화가 권장되며, 민감한 정보 처리 시 주의가 필요합니다")
        }
        
        // 카테고리별 인사이트
        if currentDevice.category == "플래그십" {
            insights.append("플래그십 기기로서 최신 기술과 최고 성능을 제공합니다")
        } else if currentDevice.category == "중급" {
            insights.append("가성비가 좋은 중급 기기로, 대부분의 사용자에게 적합합니다")
        } else {
            insights.append("보급형 기기로 기본적인 기능은 충분하지만, 고성능이 필요한 작업에는 제한이 있을 수 있습니다")
        }
        
        return insights
    }

    // MARK: - OpenAI 프롬프트 및 응답 로깅

    /// OpenAI 프롬프트 생성
    /// - Parameter deviceInfo: 디바이스 정보
    /// - Returns: 생성된 프롬프트
    private func generateOpenAIPrompt(deviceInfo: [String: Any]) -> String {
        let systemVersion = deviceInfo["systemVersion"] as? String ?? "Unknown"
        let deviceModel = deviceInfo["deviceModel"] as? String ?? "Unknown"
        let batteryLevel = deviceInfo["batteryInfo"] as? [String: Any] ?? [:]
        let batteryLevelValue = batteryLevel["level"] as? Double ?? -1
        let isCharging = batteryLevel["isCharging"] as? Bool ?? false
        
        let prompt = """
        다음 iOS 디바이스 정보를 분석하여 보안, 성능, 발열 상태를 종합적으로 평가해주세요.
        
        디바이스 정보:
        - iOS 버전: \(systemVersion)
        - 디바이스 모델: \(deviceModel)
        - 배터리 레벨: \(batteryLevelValue >= 0 ? "\(Int(batteryLevelValue * 100))%" : "알 수 없음")
        - 충전 상태: \(isCharging ? "충전 중" : "충전 중 아님")
        
        평가 기준:
        1. 보안 (0-100점): iOS 버전, 디바이스 모델, 보안 기능 지원 여부
        2. 성능 (0-100점): 디바이스 사양, 배터리 상태, 저장 공간
        3. 발열 (0-100점): 충전 상태, 배터리 레벨, 디바이스 모델별 발열 특성
        
        각 항목별로 점수와 구체적인 권장사항을 제시해주세요.
        """
        
        return prompt
    }

    /// OpenAI 응답 시뮬레이션
    /// - Parameter deviceInfo: 디바이스 정보
    /// - Returns: 시뮬레이션된 AI 응답
    private func simulateOpenAIResponse(deviceInfo: [String: Any]) -> String {
        let systemVersion = deviceInfo["systemVersion"] as? String ?? "Unknown"
        let deviceModel = deviceInfo["deviceModel"] as? String ?? "Unknown"
        
        // iOS 버전별 응답
        var response = "iOS 디바이스 종합 분석 결과:\n\n"
        
        // 보안 평가
        if systemVersion.starts(with: "17") {
            response += "🔒 보안 (85점): iOS 17은 최신 보안 기능을 제공합니다. Face ID, 앱 개인정보 보호, Safari 개인정보 보호 등이 활성화되어 있습니다.\n\n"
        } else if systemVersion.starts(with: "16") {
            response += "🔒 보안 (75점): iOS 16은 기본적인 보안 기능을 제공하지만, iOS 17의 최신 보안 기능이 필요합니다.\n\n"
        } else {
            response += "🔒 보안 (60점): 오래된 iOS 버전으로 보안 업데이트가 필요합니다. 최신 버전으로 업데이트를 권장합니다.\n\n"
        }
        
        // 성능 평가
        if deviceModel.contains("iPhone15") || deviceModel.contains("iPhone14") {
            response += "⚡ 성능 (90점): 최신 A16/A17 칩셋으로 뛰어난 성능을 제공합니다. 멀티태스킹과 고사양 앱 실행에 최적화되어 있습니다.\n\n"
        } else if deviceModel.contains("iPhone13") || deviceModel.contains("iPhone12") {
            response += "⚡ 성능 (80점): A14/A15 칩셋으로 충분한 성능을 제공합니다. 대부분의 사용 사례에 적합합니다.\n\n"
        } else {
            response += "⚡ 성능 (65점): 오래된 칩셋으로 기본적인 기능은 가능하지만, 고사양 작업에는 제한이 있을 수 있습니다.\n\n"
        }
        
        // 발열 평가
        let batteryInfo = deviceInfo["batteryInfo"] as? [String: Any] ?? [:]
        let isCharging = batteryInfo["isCharging"] as? Bool ?? false
        let batteryLevel = batteryInfo["level"] as? Double ?? -1
        
        if isCharging {
            response += "🌡️ 발열 (70점): 충전 중으로 인한 발열이 예상됩니다. 무선 충전 시 더 많은 발열이 발생할 수 있습니다.\n\n"
        } else if batteryLevel < 0.2 {
            response += "🌡️ 발열 (85점): 배터리 레벨이 낮아 발열 위험이 낮습니다. 적절한 충전이 필요합니다.\n\n"
        } else {
            response += "🌡️ 발열 (90점): 정상적인 배터리 상태로 발열 위험이 낮습니다.\n\n"
        }
        
        response += "📋 종합 권장사항:\n"
        response += "• 정기적인 iOS 업데이트로 보안 강화\n"
        response += "• 배터리 최적화 설정 확인\n"
        response += "• 필요시 디바이스 교체 고려\n"
        
        return response
    }

    /// 업그레이드 권장사항 생성
    /// - Parameters:
    ///   - currentDevice: 현재 디바이스
    ///   - ranking: 전체 순위 결과
    /// - Returns: 업그레이드 권장사항 배열
    private func generateUpgradeRecommendations(currentDevice: DeviceComparisonData, ranking: OverallRanking) -> [String] {
        var recommendations: [String] = []
        
        // 등급별 권장사항
        if ranking.category == "D" {
            recommendations.append("전체적인 성능이 낮아 업그레이드를 강력히 권장합니다")
        } else if ranking.category == "C" {
            recommendations.append("성능 개선을 위해 업그레이드를 고려해보세요")
        } else if ranking.category == "B" {
            recommendations.append("현재 성능은 양호하지만, 필요에 따라 업그레이드를 고려할 수 있습니다")
        } else {
            recommendations.append("현재 기기로도 충분한 성능을 제공하므로 업그레이드가 급하지 않습니다")
        }
        
        // 연도별 권장사항
        let currentYear = Calendar.current.component(.year, from: Date())
        let deviceAge = currentYear - currentDevice.releaseYear
        
        if deviceAge >= 4 {
            recommendations.append("4년 이상 사용된 기기로, 새로운 기능과 보안을 위해 업그레이드를 권장합니다")
        } else if deviceAge >= 2 {
            recommendations.append("2년 이상 사용된 기기로, 향후 1-2년 내 업그레이드를 고려해보세요")
        } else {
            recommendations.append("최신 기기로, 당분간 업그레이드가 필요하지 않습니다")
        }
        
        // 카테고리별 권장사항
        if currentDevice.category == "보급형" && ranking.percentile < 50 {
            recommendations.append("보급형 기기에서 중급 이상으로의 업그레이드를 통해 사용자 경험을 크게 개선할 수 있습니다")
        }
        
        return recommendations
    }

    // MARK: - React Native 모듈 설정

    /// 메인 스레드 사용 여부 결정
    /// - Returns: false (백그라운드 스레드에서 실행 가능)
    @objc
    static func requiresMainQueueSetup() -> Bool {
        return false
    }
}
