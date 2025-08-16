//
//  SecureStorageModule.swift
//  RNNativeModDemo
//
//  Created by beaker on 8/16/25.
//
//  보안 저장소 모듈
//  iOS Keychain을 사용하여 API 키 등 민감한 정보를 안전하게 관리
//

import Foundation
import React
import Security

// MARK: - 보안 저장소 React Native 네이티브 모듈
@objc(SecureStorageModule)
class SecureStorageModule: NSObject {
    
    // MARK: - Keychain 서비스 식별자
    private let serviceIdentifier = "com.rnnativemoddemo.securestorage"
    private let openaiApiKeyKey = "openai_api_key"
    private let openaiModelKey = "openai_model"
    private let openaiOrgKey = "openai_organization"
    
    // MARK: - Public Methods (React Native에서 호출)
    
    /// 민감한 데이터를 Keychain에 저장
    /// - Parameters:
    ///   - key: 저장할 키
    ///   - value: 저장할 값
    ///   - resolve: 성공 시 호출할 콜백
    ///   - reject: 실패 시 호출할 콜백
    @objc
    func secureStore(_ key: String, value: String, resolver resolve: @escaping RCTPromiseResolveBlock, rejecter reject: @escaping RCTPromiseRejectBlock) {
        do {
            try storeInKeychain(key: key, value: value)
            resolve(true)
        } catch {
            reject("SECURE_STORE_ERROR", "Keychain 저장 실패: \(error.localizedDescription)", error)
        }
    }
    
    /// Keychain에서 민감한 데이터 로드
    /// - Parameters:
    ///   - key: 로드할 키
    ///   - resolve: 성공 시 호출할 콜백
    ///   - reject: 실패 시 호출할 콜백
    @objc
    func secureRetrieve(_ key: String, resolver resolve: @escaping RCTPromiseResolveBlock, rejecter reject: @escaping RCTPromiseRejectBlock) {
        do {
            let value = try retrieveFromKeychain(key: key)
            resolve(value)
        } catch {
            reject("SECURE_RETRIEVE_ERROR", "Keychain 로드 실패: \(error.localizedDescription)", error)
        }
    }
    
    /// Keychain에서 데이터 삭제
    /// - Parameters:
    ///   - key: 삭제할 키
    ///   - resolve: 성공 시 호출할 콜백
    ///   - reject: 실패 시 호출할 콜백
    @objc
    func secureDelete(_ key: String, resolver resolve: @escaping RCTPromiseResolveBlock, rejecter reject: @escaping RCTPromiseRejectBlock) {
        do {
            try deleteFromKeychain(key: key)
            resolve(true)
        } catch {
            reject("SECURE_DELETE_ERROR", "Keychain 삭제 실패: \(error.localizedDescription)", error)
        }
    }
    
    /// OpenAI API 키를 Keychain에 저장
    /// - Parameters:
    ///   - apiKey: OpenAI API 키
    ///   - resolve: 성공 시 호출할 콜백
    ///   - reject: 실패 시 호출할 콜백
    @objc
    func storeOpenAIAPIKey(_ apiKey: String, resolver resolve: @escaping RCTPromiseResolveBlock, rejecter reject: @escaping RCTPromiseRejectBlock) {
        do {
            try storeInKeychain(key: openaiApiKeyKey, value: apiKey)
            resolve(true)
        } catch {
            reject("OPENAI_KEY_STORE_ERROR", "OpenAI API 키 저장 실패: \(error.localizedDescription)", error)
        }
    }
    
    /// Keychain에서 OpenAI API 키 로드
    /// - Parameters:
    ///   - resolve: 성공 시 호출할 콜백
    ///   - reject: 실패 시 호출할 콜백
    @objc
    func retrieveOpenAIAPIKey(_ resolve: @escaping RCTPromiseResolveBlock, rejecter reject: @escaping RCTPromiseRejectBlock) {
        do {
            let apiKey = try retrieveFromKeychain(key: openaiApiKeyKey)
            resolve(apiKey)
        } catch {
            reject("OPENAI_KEY_RETRIEVE_ERROR", "OpenAI API 키 로드 실패: \(error.localizedDescription)", error)
        }
    }
    
    /// 모든 보안 데이터 로드
    /// - Parameters:
    ///   - resolve: 성공 시 호출할 콜백
    ///   - reject: 실패 시 호출할 콜백
    @objc
    func retrieveAllSecureData(_ resolve: @escaping RCTPromiseResolveBlock, rejecter reject: @escaping RCTPromiseRejectBlock) {
        do {
            let apiKey = try retrieveFromKeychain(key: openaiApiKeyKey)
            let model = try retrieveFromKeychain(key: openaiModelKey)
            let organization = try? retrieveFromKeychain(key: openaiOrgKey)
            
            let result: [String: Any] = [
                "openaiApiKey": apiKey,
                "openaiModel": model,
                "openaiOrganization": organization ?? "N/A"
            ]
            
            resolve(result)
        } catch {
            reject("SECURE_DATA_RETRIEVE_ERROR", "보안 데이터 로드 실패: \(error.localizedDescription)", error)
        }
    }
    
    // MARK: - Private Keychain Methods
    
    /// Keychain에 데이터 저장
    /// - Parameters:
    ///   - key: 저장할 키
    ///   - value: 저장할 값
    /// - Throws: Keychain 저장 실패 시 에러
    private func storeInKeychain(key: String, value: String) throws {
        let data = value.data(using: .utf8)!
        
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: "\(serviceIdentifier).\(key)",
            kSecValueData as String: data,
            kSecAttrAccessible as String: kSecAttrAccessibleWhenUnlockedThisDeviceOnly
        ]
        
        // 기존 데이터가 있으면 삭제
        SecItemDelete(query as CFDictionary)
        
        // 새 데이터 저장
        let status = SecItemAdd(query as CFDictionary, nil)
        
        guard status == errSecSuccess else {
            throw SecureStorageError.keychainError(status: status)
        }
    }
    
    /// Keychain에서 데이터 로드
    /// - Parameter key: 로드할 키
    /// - Returns: 저장된 값
    /// - Throws: Keychain 로드 실패 시 에러
    private func retrieveFromKeychain(key: String) throws -> String {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: "\(serviceIdentifier).\(key)",
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]
        
        var result: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &result)
        
        guard status == errSecSuccess else {
            if status == errSecItemNotFound {
                throw SecureStorageError.itemNotFound
            }
            throw SecureStorageError.keychainError(status: status)
        }
        
        guard let data = result as? Data,
              let string = String(data: data, encoding: .utf8) else {
            throw SecureStorageError.invalidData
        }
        
        return string
    }
    
    /// Keychain에서 데이터 삭제
    /// - Parameter key: 삭제할 키
    /// - Throws: Keychain 삭제 실패 시 에러
    private func deleteFromKeychain(key: String) throws {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: "\(serviceIdentifier).\(key)"
        ]
        
        let status = SecItemDelete(query as CFDictionary)
        
        guard status == errSecSuccess || status == errSecItemNotFound else {
            throw SecureStorageError.keychainError(status: status)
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

// MARK: - 보안 저장소 에러 타입
enum SecureStorageError: Error, LocalizedError {
    case keychainError(status: OSStatus)
    case itemNotFound
    case invalidData
    
    var errorDescription: String? {
        switch self {
        case .keychainError(let status):
            return "Keychain 에러 (상태: \(status))"
        case .itemNotFound:
            return "저장된 데이터를 찾을 수 없습니다"
        case .invalidData:
            return "저장된 데이터가 유효하지 않습니다"
        }
    }
}
