import { NativeModules, Platform } from 'react-native';

const { DeviceInfoModule, TestModule, DeviceHealthModule } = NativeModules;

// 디버깅용 로깅 함수
const debugLog = (title, data) => {
  console.log(`🔍 [${title}]`, data);
};

// 디버깅용 페이로드 로깅 함수
const logGPTPayload = (functionName, params) => {
  console.log(`🚀 [${functionName}] GPT API 호출 시작`);
  console.log(`📱 호출 파라미터:`, params);
  console.log(`🤖 네이티브 모듈:`, DeviceHealthModule ? '사용 가능' : '사용 불가');
};

// 디버깅용 응답 로깅 함수
const logGPTResponse = (functionName, response) => {
  console.log(`✅ [${functionName}] GPT API 응답 수신`);
  console.log(`📥 응답 데이터:`, response);
  
  if (response && typeof response === 'object') {
    console.log(`📊 응답 타입:`, typeof response);
    console.log(`🔑 응답 키들:`, Object.keys(response));
    
    if (response.timestamp) {
      console.log(`⏰ 타임스탬프:`, new Date(response.timestamp * 1000).toLocaleString());
    }
    
    if (response.gptResponse) {
      console.log(`💭 GPT 원본 응답:`, response.gptResponse);
    }
  }
};

// 디버깅용 에러 로깅 함수
const logGPTError = (functionName, error) => {
  console.error(`❌ [${functionName}] GPT API 호출 실패`);
  console.error(`🚨 에러 메시지:`, error?.message || error);
  console.error(`📋 에러 상세:`, error);
};

// 기본 디바이스 정보 가져오기
export const getDeviceInfo = async () => {
  if (!DeviceInfoModule) {
    console.warn('⚠️ DeviceInfoModule이 iOS에서 사용할 수 없습니다.');
    return null;
  }
  
  try {
    debugLog('getDeviceInfo', '호출 시작');
    const result = await DeviceInfoModule.getDeviceInfo();
    debugLog('getDeviceInfo', '성공');
    debugLog('getDeviceInfo', '결과 데이터');
    console.log('📱 디바이스 정보:', result);
    return result;
  } catch (error) {
    console.error('❌ getDeviceInfo 실패:', error);
    return null;
  }
};

// 테스트 모듈 사용
export const testModule = async () => {
  if (!TestModule) {
    console.warn('⚠️ TestModule이 iOS에서 사용할 수 없습니다.');
    return null;
  }
  
  try {
    debugLog('testModule', '호출 시작');
    const result = await TestModule.testMethod();
    debugLog('testModule', '성공');
    debugLog('testModule', '결과 데이터');
    console.log('🧪 테스트 결과:', result);
    return result;
  } catch (error) {
    console.error('❌ testModule 실패:', error);
    return null;
  }
};

// GPT 기반 디바이스 건강 점검
export const checkDeviceHealth = async () => {
  if (!DeviceHealthModule) {
    console.warn('⚠️ DeviceHealthModule이 iOS에서 사용할 수 없습니다.');
    return null;
  }
  
  try {
    logGPTPayload('checkDeviceHealth', {});
    console.log('🔍 디바이스 건강 점검 시작...');
    
    const startTime = Date.now();
    const result = await DeviceHealthModule.checkDeviceHealth();
    const responseTime = Date.now() - startTime;
    
    console.log(`⏱️ 응답 시간: ${responseTime}ms`);
    logGPTResponse('checkDeviceHealth', result);
    
    return result;
  } catch (error) {
    logGPTError('checkDeviceHealth', error);
    return null;
  }
};

// GPT 기반 보안 점검
export const performSecurityCheck = async () => {
  if (!DeviceHealthModule) {
    console.warn('⚠️ DeviceHealthModule이 iOS에서 사용할 수 없습니다.');
    return null;
  }
  
  try {
    logGPTPayload('performSecurityCheck', {});
    console.log('🔒 보안 점검 시작...');
    
    const startTime = Date.now();
    const result = await DeviceHealthModule.performSecurityCheck();
    const responseTime = Date.now() - startTime;
    
    console.log(`⏱️ 응답 시간: ${responseTime}ms`);
    logGPTResponse('performSecurityCheck', result);
    
    return result;
  } catch (error) {
    logGPTError('performSecurityCheck', error);
    return null;
  }
};

// GPT 기반 업데이트 권장사항
export const getUpdateRecommendations = async () => {
  if (!DeviceHealthModule) {
    console.warn('⚠️ DeviceHealthModule이 iOS에서 사용할 수 없습니다.');
    return null;
  }
  
  try {
    logGPTPayload('getUpdateRecommendations', {});
    console.log('🔄 업데이트 권장사항 조회 시작...');
    
    const startTime = Date.now();
    const result = await DeviceHealthModule.getUpdateRecommendations();
    const responseTime = Date.now() - startTime;
    
    console.log(`⏱️ 응답 시간: ${responseTime}ms`);
    logGPTResponse('getUpdateRecommendations', result);
    
    return result;
  } catch (error) {
    logGPTError('getUpdateRecommendations', error);
    return null;
  }
};

// 네이티브 모듈들 직접 export
export { DeviceInfoModule, TestModule, DeviceHealthModule };

// 디버깅 정보 출력
if (__DEV__) {
  console.log('🔧 [DEV] GPT 디버깅 모드 활성화');
  console.log('📱 사용 가능한 네이티브 모듈들:');
  console.log('  - DeviceInfoModule:', !!DeviceInfoModule);
  console.log('  - TestModule:', !!TestModule);
  console.log('  - DeviceHealthModule:', !!DeviceHealthModule);
  
  if (Platform.OS === 'ios') {
    console.log('🍎 iOS 플랫폼에서 실행 중');
  } else {
    console.log('🤖 Android 플랫폼에서 실행 중');
  }
}
