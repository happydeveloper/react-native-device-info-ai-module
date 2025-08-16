# 🔒 보안 설정 가이드

## 개요
이 프로젝트는 API 키와 민감한 정보를 안전하게 관리하기 위한 보안 시스템을 구축했습니다.

## 🚨 보안 주의사항

### ❌ 절대 하지 말아야 할 것들
- **소스 코드에 API 키를 직접 작성하지 마세요**
- **Git에 .env 파일을 커밋하지 마세요**
- **API 키를 공개 저장소에 업로드하지 마세요**
- **클라이언트 사이드에서 API 키를 노출하지 마세요**

### ✅ 안전한 방법들
- **환경 변수 사용**
- **iOS Keychain 활용**
- **Android Keystore 활용**
- **보안 저장소 모듈 사용**

## 🛠️ 개발 환경 설정

### 1. 환경 변수 파일 생성
프로젝트 루트에 `.env` 파일을 생성하세요:

```bash
# .env 파일 생성
touch .env
```

### 2. 환경 변수 설정
`.env` 파일에 다음 내용을 추가하세요:

```env
# OpenAI API 설정
OPENAI_API_KEY=your_actual_api_key_here
OPENAI_MODEL=gpt-5
OPENAI_ORGANIZATION=your_organization_id_here

# 앱 보안 설정
APP_ENV=development
DEBUG_MODE=true
API_TIMEOUT=30000

# 로깅 설정
LOG_LEVEL=info
ENABLE_ANALYTICS=false
```

### 3. .gitignore 확인
`.env` 파일이 `.gitignore`에 포함되어 있는지 확인하세요:

```gitignore
# 보안 관련 파일들
.env
.env.local
.env.development
.env.production
.env.staging
config/openai.js
```

## 🔐 iOS 보안 설정

### 1. Keychain 사용
iOS에서는 `SecureStorageModule`을 통해 Keychain에 민감한 정보를 저장합니다:

```swift
// API 키를 Keychain에 저장
secureStorage.storeOpenAIAPIKey(apiKey: "your_api_key")

// Keychain에서 API 키 로드
let apiKey = secureStorage.retrieveOpenAIAPIKey()
```

### 2. 보안 모듈 추가
Xcode 프로젝트에 다음 파일들을 추가하세요:
- `SecureStorageModule.swift`
- `SecureStorageModuleBridge.m`

## 🛡️ Android 보안 설정

### 1. Keystore 사용
Android에서는 `Keystore`를 통해 민감한 정보를 저장합니다:

```kotlin
// API 키를 Keystore에 저장
secureStorage.storeOpenAIAPIKey("your_api_key")

// Keystore에서 API 키 로드
val apiKey = secureStorage.retrieveOpenAIAPIKey()
```

## 📱 React Native에서 사용

### 1. 보안 설정 관리자 사용

```typescript
import SecurityConfigManager from './src/config/SecurityConfig';

// 보안 설정 초기화
const securityConfig = SecurityConfigManager.getInstance();
await securityConfig.initialize();

// OpenAI 설정 가져오기
const openaiConfig = securityConfig.getOpenAIConfig();
console.log('Model:', openaiConfig.model);
```

### 2. 네이티브 보안 저장소 사용

```typescript
import { NativeModules } from 'react-native';

const { SecureStorageModule } = NativeModules;

// API 키 저장
await SecureStorageModule.storeOpenAIAPIKey('your_api_key');

// API 키 로드
const apiKey = await SecureStorageModule.retrieveOpenAIAPIKey();
```

## 🚀 프로덕션 배포 시 주의사항

### 1. 환경 변수 설정
프로덕션 환경에서는 환경 변수를 통해 설정하세요:

```bash
# 서버 환경 변수 설정
export OPENAI_API_KEY="your_production_api_key"
export APP_ENV="production"
export DEBUG_MODE="false"
```

### 2. 보안 저장소 확인
- iOS: Keychain이 올바르게 설정되었는지 확인
- Android: Keystore가 올바르게 설정되었는지 확인

### 3. API 키 순환
정기적으로 API 키를 변경하고, 오래된 키는 즉시 폐기하세요.

## 🔍 보안 검증

### 1. 코드 스캔
정기적으로 코드를 스캔하여 API 키가 노출되지 않았는지 확인하세요:

```bash
# Git 히스토리에서 API 키 검색
git log -p | grep -i "api_key\|openai\|sk-"

# 현재 코드에서 API 키 검색
grep -r "sk-" src/
grep -r "api_key" src/
```

### 2. 의존성 검사
`npm audit`을 통해 보안 취약점을 정기적으로 점검하세요:

```bash
npm audit
npm audit fix
```

## 📚 추가 보안 리소스

- [React Native 보안 가이드](https://reactnative.dev/docs/security)
- [iOS Keychain 가이드](https://developer.apple.com/documentation/security/keychain_services)
- [Android Keystore 가이드](https://developer.android.com/training/articles/keystore)
- [OpenAI API 보안 가이드](https://platform.openai.com/docs/guides/security)

## 🆘 문제 해결

### API 키가 로드되지 않는 경우
1. `.env` 파일이 올바르게 생성되었는지 확인
2. 환경 변수가 올바르게 설정되었는지 확인
3. 보안 모듈이 Xcode 프로젝트에 추가되었는지 확인
4. 앱을 완전히 재시작

### Keychain 에러가 발생하는 경우
1. iOS 시뮬레이터에서 Keychain이 활성화되었는지 확인
2. 앱 권한 설정 확인
3. 프로비저닝 프로파일 확인

## 📞 지원

보안 관련 문제가 발생하면 즉시 팀 리더에게 연락하세요.
API 키가 노출되었다고 의심되는 경우 즉시 키를 폐기하고 새로운 키를 발급받으세요.
