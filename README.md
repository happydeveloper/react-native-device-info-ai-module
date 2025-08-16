# react-native-device-info-module

React Native iOS 디바이스 정보 네이티브 모듈입니다.

## 설치

```bash
npm install react-native-device-info-module
# 또는
yarn add react-native-device-info-module
```

## 주요 기능

- **언어 설정** - 시스템 언어 정보
- **UUID** - 앱별 고유 식별자  
- **디바이스 모델** - 하드웨어 모델명
- **배터리 정보** - 레벨, 상태, 충전 여부
- **iOS 버전** - 시스템 버전 정보
- **GPT 기반 디바이스 점검** - AI가 분석하는 기기 건강 상태
- **보안 점검** - 보안 위험 요소 분석 및 권장사항
- **업데이트 권장사항** - iOS 업데이트 필요성 및 우선순위

## 사용법

### 기본 사용법

```typescript
import { 
  getDeviceInfo, 
  testModule,
  checkDeviceHealth,
  performSecurityCheck,
  getUpdateRecommendations
} from 'react-native-device-info-module';

// 디바이스 정보 가져오기
const deviceInfo = await getDeviceInfo();
console.log(deviceInfo);

// 테스트 모듈 사용
const result = await testModule();
console.log(result);

// GPT 기반 디바이스 건강 점검
const healthReport = await checkDeviceHealth();
console.log('건강 점수:', healthReport.healthScore);
console.log('권장사항:', healthReport.recommendations);
console.log('경고사항:', healthReport.warnings);

// 보안 점검
const securityReport = await performSecurityCheck();
console.log('보안 점수:', securityReport.securityScore);
console.log('위협 요소:', securityReport.threats);
console.log('보안 권장사항:', securityReport.recommendations);

// 업데이트 권장사항
const updateReport = await getUpdateRecommendations();
console.log('현재 버전:', updateReport.currentVersion);
console.log('권장사항:', updateReport.recommendations);
console.log('우선순위:', updateReport.priority);
```

### 직접 모듈 사용

```typescript
import { DeviceInfoModule, TestModule, DeviceHealthModule } from 'react-native-device-info-module';

// 디바이스 정보 가져오기
const info = await DeviceInfoModule.getDeviceInfo();
console.log(info);

// 테스트 모듈 사용
const testResult = await TestModule.testMethod();
console.log(testResult);

// 디바이스 건강 점검
const health = await DeviceHealthModule.checkDeviceHealth();
console.log(health);

// 보안 점검
const security = await DeviceHealthModule.performSecurityCheck();
console.log(security);

// 업데이트 권장사항
const updates = await DeviceHealthModule.getUpdateRecommendations();
console.log(updates);
```

### 반환되는 데이터 구조

```typescript
interface DeviceInfo {
  language: string;           // "ko", "en" 등
  uuid: string;              // 앱별 고유 식별자
  serialNumber: string;      // 디바이스 고유 식별자
  batteryInfo: {
    level: number;           // 0.0 ~ 1.0 (-1은 알 수 없음)
    state: string;           // "unknown", "unplugged", "charging", "full"
    isCharging: boolean;     // 충전 중 여부
  };
  deviceModel: string;       // "iPhone15,2" 등
  systemVersion: string;     // "17.0" 등
}

interface HealthReport {
  timestamp: number;         // 점검 시간
  deviceInfo: DeviceHealthInfo; // 상세 디바이스 정보
  healthScore: number;       // 건강 점수 (0-100)
  recommendations: string[]; // 권장사항 목록
  warnings: string[];        // 경고사항 목록
  gptResponse: string;       // GPT 원본 응답
}

interface SecurityReport {
  timestamp: number;         // 점검 시간
  securityScore: number;     // 보안 점수 (0-100)
  threats: string[];         // 위협 요소 목록
  recommendations: string[]; // 보안 권장사항
  gptResponse: string;       // GPT 원본 응답
}

interface UpdateReport {
  timestamp: number;         // 점검 시간
  currentVersion: string;    // 현재 iOS 버전
  recommendations: string[]; // 업데이트 권장사항
  priority: 'low' | 'medium' | 'high'; // 우선순위
  gptResponse: string;       // GPT 원본 응답
}
```

## OpenAI API 설정

GPT 기반 디바이스 점검 기능을 사용하려면 OpenAI API 키가 필요합니다.

### 1. API 키 발급
1. [OpenAI Platform](https://platform.openai.com/api-keys)에 접속
2. 계정 생성 또는 로그인
3. API 키 생성

### 2. 설정 파일 수정
`config/openai.js` 파일에서 API 키를 설정하세요:

```javascript
export const OPENAI_CONFIG = {
  API_KEY: 'sk-your-actual-api-key-here',
  // ... 기타 설정
};
```

### 3. 보안 주의사항
- API 키를 소스코드에 직접 하드코딩하지 마세요
- 프로덕션 환경에서는 서버를 통해 API 키를 관리하세요
- API 사용량과 비용을 모니터링하세요

## iOS 설정

### 1. Pod 설치

```bash
cd ios && pod install && cd ..
```

### 2. 프로젝트에 파일 추가

Xcode에서 다음 파일들이 프로젝트에 포함되었는지 확인하세요:

- `DeviceInfoModule.swift`
- `TestModule.swift` 
- `DeviceInfoModuleBridge.m`
- `TestModuleBridge.m`
- `DeviceHealthModule.swift` (새로 추가)
- `DeviceHealthModuleBridge.m` (새로 추가)

## 주의사항

- iOS 보안 정책상 일부 하드웨어 정보는 제한됩니다
- 배터리 모니터링 권한이 필요합니다
- iOS 전용 모듈입니다 (Android 지원 예정)
- GPT API 사용 시 인터넷 연결이 필요합니다
- OpenAI API 사용량에 따른 비용이 발생할 수 있습니다

## 문제 해결

**"getDeviceInfo null" 에러** 발생 시:

1. Xcode에서 파일들이 프로젝트에 포함되었는지 확인
2. `pod install` 재실행
3. 프로젝트 재빌드

**GPT API 관련 문제**:

1. API 키가 올바르게 설정되었는지 확인
2. 인터넷 연결 상태 확인
3. API 사용량 한도 확인
4. `config/openai.js` 파일의 설정 확인

## 라이선스

MIT License

---

**개발자**: beaker  
**최종 업데이트**: 2025년 8월 16일
