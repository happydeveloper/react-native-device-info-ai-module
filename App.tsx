import React, {useState, useEffect} from 'react';
import {SafeAreaView, Button, Text, ScrollView, View, StyleSheet, Alert} from 'react-native';
import {NativeModules} from 'react-native';
import LogCollector, {LogEntry, NativeStackInfo} from './src/utils/LogCollector';

// GPT API 디버깅 함수들 import
import { 
  checkDeviceHealth, 
  performSecurityCheck, 
  getUpdateRecommendations
} from './src/index';

// MARK: - TypeScript 타입 정의
// 네이티브 모듈에서 반환되는 데이터의 구조를 정의

/// 디바이스 정보 데이터 구조
type DeviceInfoType = {
  language: string;           // 언어 코드 (예: "ko", "en")
  uuid: string;              // 앱별 고유 식별자
  serialNumber: string;      // 디바이스 고유 식별자 (하드웨어 정보 조합)
  batteryInfo: {
    level: number;           // 배터리 레벨 (0.0 ~ 1.0, -1은 알 수 없음)
    state: string;           // 배터리 상태 ("unknown", "unplugged", "charging", "full")
    isCharging: boolean;     // 충전 중 여부
  };
  deviceModel: string;       // 하드웨어 모델명 (예: "iPhone15,2")
  systemVersion: string;     // iOS 버전 (예: "17.0")
};

/// DeviceInfoModule 네이티브 모듈 타입
type DeviceInfoModuleType = {
  getDeviceInfo(): Promise<DeviceInfoType>;  // Promise 기반 비동기 메서드
};

/// TestModule 네이티브 모듈 타입
type TestModuleType = {
  testMethod(): Promise<string>;  // Promise 기반 비동기 메서드
};

/// AIModule 네이티브 모듈 타입
type AIModuleType = {
  analyzeDeviceWithAI(): Promise<{
    securityScore: number;           // 보안 점수 (0-100)
    performanceScore: number;        // 성능 점수 (0-100)
    thermalScore: number;            // 발열 점수 (0-100)
    updateRecommendations: string[]; // 업데이트 권장사항
    securityRecommendations: string[]; // 보안 권장사항
    performanceRecommendations: string[]; // 성능 권장사항
    thermalRecommendations: string[]; // 발열 관련 권장사항
    overallHealth: string;           // 전체 상태
    riskLevel: string;               // 위험도
    thermalStatus: string;           // 발열 상태
    analysisTimestamp: number;       // 분석 타임스탬프
    deviceInfo: any;                 // 디바이스 정보
    scoringDetails: {
      securityBreakdown: {
        baseScore: number;
        iosVersionDeduction: number;
        deviceModelDeduction: number;
        finalScore: number;
        formula: string;
        details: string[];
      };
      performanceBreakdown: {
        baseScore: number;
        diskSpaceDeduction: number;
        batteryDeduction: number;
        finalScore: number;
        formula: string;
        details: string[];
      };
      thermalBreakdown: {
        baseScore: number;
        chargingDeduction: number;
        batteryLevelDeduction: number;
        deviceModelDeduction: number;
        memoryDeduction: number;
        finalScore: number;
        formula: string;
        details: string[];
      };
      overallFormula: string;
      gradeFormula: string;
    };
  }>;
  calculateSecurityScore(): Promise<{
    securityScore: number;
    details: {
      iosVersion: string;
      deviceModel: string;
      lastUpdateCheck: number;
    };
  }>;
  getPerformanceRecommendations(): Promise<{
    recommendations: string[];
    priority: string;
    estimatedImpact: string;
  }>;
};

// MARK: - 네이티브 모듈 가져오기
// NativeModules에서 네이티브 모듈들을 가져와서 TypeScript 타입으로 캐스팅
const { DeviceInfoModule, TestModule } = NativeModules as {
  DeviceInfoModule: DeviceInfoModuleType;
  TestModule: TestModuleType;
};

// AIModule은 별도로 가져오기 (타입 안전성을 위해)
const AIModule = (NativeModules as any).AIModule as AIModuleType;

// SecureStorageModule 가져오기
const SecureStorageModule = (NativeModules as any).SecureStorageModule;

// MARK: - 메인 앱 컴포넌트
export default function App() {
  // MARK: - State 관리
  const [deviceInfo, setDeviceInfo] = useState<DeviceInfoType | null>(null);  // 디바이스 정보
  const [testResult, setTestResult] = useState<string>('');                    // 테스트 결과
  const [loading, setLoading] = useState(false);                              // 로딩 상태
  const [error, setError] = useState<string | null>(null);                    // 에러 메시지
  const [debugInfo, setDebugInfo] = useState<string>('');                     // 디버깅 정보
  const [aiAnalysis, setAiAnalysis] = useState<{
    securityScore: number;
    performanceScore: number;
    thermalScore: number;
    updateRecommendations: string[];
    securityRecommendations: string[];
    performanceRecommendations: string[];
    thermalRecommendations: string[];
    overallHealth: string;
    riskLevel: string;
    thermalStatus: string;
    analysisTimestamp: number;
    deviceInfo: any;
    scoringDetails?: any;
  } | null>(null);  // AI 분석 결과
  const [aiLoading, setAiLoading] = useState(false);                          // AI 분석 로딩 상태
  
  // 로그 수집 관련 상태
  const [logs, setLogs] = useState<LogEntry[]>([]);                           // 수집된 로그들
  const [nativeStackInfo, setNativeStackInfo] = useState<NativeStackInfo[]>([]); // 네이티브 스택 정보
  const [showLogs, setShowLogs] = useState(false);                            // 로그 표시 여부
  const [logCollector] = useState(() => LogCollector.getInstance());          // 로그 수집기 인스턴스

  // MARK: - 컴포넌트 마운트 시 실행
  useEffect(() => {
    // 디버깅: NativeModules 내용 확인
    console.log('Available NativeModules:', Object.keys(NativeModules));
    console.log('DeviceInfoModule:', DeviceInfoModule);
    console.log('TestModule:', TestModule);
    
    // 사용 가능한 모듈들을 UI에 표시
    const modules = Object.keys(NativeModules);
    setDebugInfo(`Available modules: ${modules.join(', ')}`);
  }, []);

  // MARK: - AI 분석 함수
  /// AIModule을 사용하여 디바이스를 AI로 분석
  const analyzeDeviceWithAI = async () => {
    try {
      setAiLoading(true);
      setError(null);

      // AIModule이 사용 가능한지 확인
      if (!AIModule) {
        throw new Error('AIModule is not available');
      }

      // AI 분석 실행
      console.log('Starting AI analysis...');
      const analysis = await AIModule.analyzeDeviceWithAI();
      console.log('AI analysis result:', analysis);

      // 상태 업데이트
      setAiAnalysis(analysis);
    } catch (e) {
      console.error('Error in AI analysis:', e);
      setError(`AI 분석 오류: ${e}`);
    } finally {
      setAiLoading(false);
    }
  };

  // MARK: - 테스트 모듈 실행 함수
  /// TestModule을 테스트하여 기본적인 네이티브 모듈 연결 확인
  const testNativeModule = async () => {
    try {
      // TestModule이 사용 가능한지 확인
      if (!TestModule) {
        setTestResult('TestModule is not available');
        return;
      }
      
      // 네이티브 모듈의 testMethod 호출
      const result = await TestModule.testMethod();
      setTestResult(result);
    } catch (e) {
      setTestResult(`Test failed: ${e}`);
    }
  };

  // MARK: - 보안 저장소 테스트 함수
  /// SecureStorageModule을 테스트하여 보안 저장소 기능 확인
  const testSecureStorage = async () => {
    try {
      // 로그 수집 시작
      logCollector.addLog('info', '보안 저장소 테스트 시작', { timestamp: Date.now() });
      
      if (!SecureStorageModule) {
        const errorMsg = 'SecureStorageModule is not available';
        logCollector.addLog('error', errorMsg);
        console.log(errorMsg);
        return;
      }
      
      // 테스트 데이터 저장
      logCollector.addLog('info', '테스트 데이터 저장 시도', { key: 'test_key', value: 'test_value' });
      await SecureStorageModule.secureStore('test_key', 'test_value');
      logCollector.addLog('info', '테스트 데이터 저장 성공');
      console.log('Test data stored successfully');
      
      // 테스트 데이터 로드
      logCollector.addLog('info', '테스트 데이터 로드 시도', { key: 'test_key' });
      const retrievedValue = await SecureStorageModule.secureRetrieve('test_key');
      logCollector.addLog('info', '테스트 데이터 로드 성공', { retrievedValue });
      console.log('Retrieved value:', retrievedValue);
      
      // 테스트 데이터 삭제
      logCollector.addLog('info', '테스트 데이터 삭제 시도', { key: 'test_key' });
      await SecureStorageModule.secureDelete('test_key');
      logCollector.addLog('info', '테스트 데이터 삭제 성공');
      console.log('Test data deleted successfully');
      
      // 로그 업데이트
      updateLogs();
      
    } catch (e) {
      const errorMsg = `SecureStorage test failed: ${e}`;
      logCollector.addLog('error', errorMsg, { error: e }, logCollector.collectCurrentStackTrace());
      console.error(errorMsg, e);
      updateLogs();
    }
  };

  // MARK: - 로그 수집 및 표시 함수들
  /// 모든 로그를 수집하고 UI에 표시
  const collectAllLogs = async () => {
    try {
      logCollector.addLog('info', '전체 로그 수집 시작');
      
      // 현재 스택 트레이스 수집
      const currentStack = logCollector.collectCurrentStackTrace();
      logCollector.addLog('debug', '현재 스택 트레이스 수집 완료', { stack: currentStack });
      
      // 네이티브 스택 정보 수집
      const nativeStack = await logCollector.collectNativeStackInfo();
      setNativeStackInfo(nativeStack);
      logCollector.addLog('info', '네이티브 스택 정보 수집 완료', { 
        moduleCount: nativeStack.length,
        modules: nativeStack.map(m => m.moduleName)
      });
      
      // 로그 UI 표시
      setShowLogs(true);
      updateLogs();
      
      logCollector.addLog('info', '전체 로그 수집 완료');
      
    } catch (error) {
      const errorMsg = `로그 수집 실패: ${error}`;
      logCollector.addLog('error', errorMsg, { error }, logCollector.collectCurrentStackTrace());
      Alert.alert('로그 수집 오류', errorMsg);
    }
  };

  /// 로그 상태 업데이트
  const updateLogs = () => {
    const allLogs = logCollector.getLogs();
    setLogs(allLogs);
  };

  /// 로그 초기화
  const clearAllLogs = () => {
    logCollector.clearLogs();
    setLogs([]);
    setNativeStackInfo([]);
    logCollector.addLog('info', '모든 로그가 초기화되었습니다.');
  };

  /// 로그 내보내기
  const exportLogs = () => {
    const logText = logCollector.exportLogsAsText();
    const nativeStackText = nativeStackInfo
      .map(info => `${info.moduleName}: ${info.methodName} (${info.isAvailable ? 'Available' : 'Not Available'})`)
      .join('\n');
    
    const fullText = `=== 로그 내보내기 ===\n\n${logText}\n\n=== 네이티브 스택 정보 ===\n${nativeStackText}`;
    
    // 실제 앱에서는 파일로 저장하거나 공유 기능 사용
    Alert.alert('로그 내보내기', `로그가 준비되었습니다.\n총 ${logs.length}개 로그, ${nativeStackInfo.length}개 모듈`);
    console.log('=== 내보낸 로그 ===\n', fullText);
  };

  // MARK: - 디바이스 정보 가져오기 함수
  /// DeviceInfoModule을 사용하여 디바이스 정보를 가져옴
  const getDeviceInfo = async () => {
    try {
      setLoading(true);
      setError(null);
      
      // DeviceInfoModule이 사용 가능한지 확인
      if (!DeviceInfoModule) {
        throw new Error('DeviceInfoModule is not available');
      }
      
      // getDeviceInfo 메서드가 존재하는지 확인
      if (typeof DeviceInfoModule.getDeviceInfo !== 'function') {
        throw new Error('getDeviceInfo method is not available');
      }
      
      // 네이티브 모듈 호출
      console.log('Calling getDeviceInfo...');
      const info = await DeviceInfoModule.getDeviceInfo();
      console.log('Received device info:', info);
      
      // 반환된 정보가 유효한지 확인
      if (!info) {
        throw new Error('getDeviceInfo returned null or undefined');
      }
      
      // 상태 업데이트
      setDeviceInfo(info);
    } catch (e) {
      console.error('Error getting device info:', e);
      setError(String(e));
    } finally {
      setLoading(false);
    }
  };

  // MARK: - GPT API 디버깅 함수들
  
  /// GPT 기반 디바이스 건강 점검 테스트
  const testDeviceHealth = async () => {
    try {
      console.log('🔍 디바이스 건강 점검 테스트 시작');
      const result = await checkDeviceHealth();
      if (result) {
        console.log('✅ 건강 점검 성공:', result);
        Alert.alert('건강 점검 성공', `건강 점수: ${result.healthScore}/100`);
      } else {
        console.log('❌ 건강 점검 실패');
        Alert.alert('건강 점검 실패', '결과를 받을 수 없습니다.');
      }
    } catch (error) {
      console.error('❌ 건강 점검 오류:', error);
      Alert.alert('건강 점검 오류', String(error));
    }
  };

  /// GPT 기반 보안 점검 테스트
  const testSecurityCheck = async () => {
    try {
      console.log('🔒 보안 점검 테스트 시작');
      const result = await performSecurityCheck();
      if (result) {
        console.log('✅ 보안 점검 성공:', result);
        Alert.alert('보안 점검 성공', `보안 점수: ${result.securityScore}/100`);
      } else {
        console.log('❌ 보안 점검 실패');
        Alert.alert('보안 점검 실패', '결과를 받을 수 없습니다.');
      }
    } catch (error) {
      console.error('❌ 보안 점검 오류:', error);
      Alert.alert('보안 점검 오류', String(error));
    }
  };

  /// GPT 기반 업데이트 권장사항 테스트
  const testUpdateRecommendations = async () => {
    try {
      console.log('🔄 업데이트 권장사항 테스트 시작');
      const result = await getUpdateRecommendations();
      if (result) {
        console.log('✅ 업데이트 권장사항 성공:', result);
        Alert.alert('업데이트 권장사항 성공', `우선순위: ${result.priority}`);
      } else {
        console.log('❌ 업데이트 권장사항 실패');
        Alert.alert('업데이트 권장사항 실패', '결과를 받을 수 없습니다.');
      }
    } catch (error) {
      console.error('❌ 업데이트 권장사항 오류:', error);
      Alert.alert('업데이트 권장사항 오류', String(error));
    }
  };

  // MARK: - 유틸리티 함수들
  
  /// 배터리 레벨을 퍼센트로 포맷팅
  /// - Parameter level: 배터리 레벨 (0.0 ~ 1.0, -1은 알 수 없음)
  /// - Returns: 포맷팅된 배터리 레벨 문자열
  const formatBatteryLevel = (level: number) => {
    if (level === -1) return '알 수 없음';
    return `${Math.round(level * 100)}%`;
  };

                    /// 배터리 상태를 한국어로 포맷팅
                  /// - Parameter state: 배터리 상태 문자열
                  /// - Returns: 한국어로 번역된 배터리 상태
                  const formatBatteryState = (state: string) => {
                    const stateMap: { [key: string]: string } = {
                      'unknown': '알 수 없음',
                      'unplugged': '충전 중 아님',
                      'charging': '충전 중',
                      'full': '충전 완료'
                    };
                    return stateMap[state] || state;
                  };

                  // MARK: - AI 분석 유틸리티 함수들

                  /// 점수에 따른 색상 반환
                  /// - Parameter score: 점수 (0-100)
                  /// - Returns: 점수에 맞는 색상
                  const getScoreColor = (score: number) => {
                    if (score >= 80) return '#4CAF50';      // 녹색 (우수)
                    if (score >= 60) return '#FF9800';      // 주황색 (양호)
                    return '#F44336';                        // 빨간색 (부족)
                  };

                  /// 건강 상태에 따른 색상 반환
                  /// - Parameter health: 건강 상태 문자열
                  /// - Returns: 상태에 맞는 색상
                  const getHealthColor = (health: string) => {
                    const healthMap: { [key: string]: string } = {
                      'excellent': '#4CAF50',  // 녹색
                      'good': '#8BC34A',       // 연녹색
                      'fair': '#FF9800',       // 주황색
                      'poor': '#F44336'        // 빨간색
                    };
                    return healthMap[health] || '#757575';
                  };

                  /// 위험도에 따른 색상 반환
                  /// - Parameter risk: 위험도 문자열
                  /// - Returns: 위험도에 맞는 색상
                  const getRiskColor = (risk: string) => {
                    const riskMap: { [key: string]: string } = {
                      'low': '#4CAF50',      // 녹색
                      'medium': '#FF9800',   // 주황색
                      'high': '#F44336'      // 빨간색
                    };
                    return riskMap[risk] || '#757575';
                  };

                  /// 건강 상태를 한국어로 변환
                  /// - Parameter health: 건강 상태 문자열
                  /// - Returns: 한국어로 번역된 건강 상태
                  const getHealthText = (health: string) => {
                    const healthMap: { [key: string]: string } = {
                      'excellent': '우수',
                      'good': '양호',
                      'fair': '보통',
                      'poor': '부족'
                    };
                    return healthMap[health] || health;
                  };

                  /// 위험도를 한국어로 변환
                  /// - Parameter risk: 위험도 문자열
                  /// - Returns: 한국어로 번역된 위험도
                  const getRiskText = (risk: string) => {
                    const riskMap: { [key: string]: string } = {
                      'low': '낮음',
                      'medium': '보통',
                      'high': '높음'
                    };
                    return riskMap[risk] || risk;
                  };

                  /// 발열 상태에 따른 색상 반환
                  /// - Parameter thermal: 발열 상태 문자열
                  /// - Returns: 발열 상태에 맞는 색상
                  const getThermalColor = (thermal: string) => {
                    const thermalMap: { [key: string]: string } = {
                      'normal': '#4CAF50',    // 녹색
                      'warning': '#FF9800',   // 주황색
                      'critical': '#F44336'   // 빨간색
                    };
                    return thermalMap[thermal] || '#757575';
                  };

                  /// 발열 상태를 한국어로 변환
                  /// - Parameter thermal: 발열 상태 문자열
                  /// - Returns: 한국어로 번역된 발열 상태
                  const getThermalText = (thermal: string) => {
                    const thermalMap: { [key: string]: string } = {
                      'normal': '정상',
                      'warning': '주의',
                      'critical': '위험'
                    };
                    return thermalMap[thermal] || thermal;
                  };

  // MARK: - UI 렌더링
  return (
    <SafeAreaView style={styles.container}>
      <ScrollView contentContainerStyle={styles.scrollContainer}>
        <Text style={styles.title}>iOS 디바이스 정보 AI 분석 데모</Text>
        
                                {/* 디버깅 정보 표시 */}
                        <View style={styles.debugContainer}>
                          <Text style={styles.debugTitle}>디버깅 정보</Text>
                          <Text style={styles.debugText}>{debugInfo}</Text>
                          <Text style={styles.debugText}>DeviceInfoModule: {DeviceInfoModule ? 'Available' : 'Not Available'}</Text>
                          <Text style={styles.debugText}>TestModule: {TestModule ? 'Available' : 'Not Available'}</Text>
                          <Text style={styles.debugText}>AIModule: {AIModule ? 'Available' : 'Not Available'}</Text>
                        </View>
        
        {/* 프로젝트 정보 */}
        <View style={styles.projectInfoContainer}>
          <Text style={styles.projectInfoTitle}>프로젝트 정보 / Project Information</Text>
          <Text style={styles.projectInfoText}>RNNativeModDemo</Text>
          <Text style={styles.projectInfoText}>React Native 네이티브 모듈 학습용 / Native Module Learning</Text>
        </View>
        
        {/* 테스트 모듈 버튼 */}
        <Button 
          title="TestModule 테스트 / Test TestModule" 
          onPress={testNativeModule}
        />
        
        {/* 테스트 결과 표시 */}
        {testResult && (
          <View style={styles.testContainer}>
            <Text style={styles.testTitle}>테스트 결과 / Test Result</Text>
            <Text style={styles.testText}>{testResult}</Text>
          </View>
        )}

        {/* 보안 저장소 테스트 버튼 */}
        <Button 
          title="보안 저장소 테스트 / Test Secure Storage" 
          onPress={testSecureStorage}
        />

        {/* 로그 수집 버튼 */}
        <Button 
          title="로그 및 네이티브 스택 수집 / Collect Logs & Native Stack" 
          onPress={collectAllLogs}
        />

        {/* 로그 관리 버튼들 */}
        {showLogs && (
          <View style={styles.logControlContainer}>
            <Button 
              title="로그 초기화 / Clear Logs" 
              onPress={clearAllLogs}
            />
            <Button 
              title="로그 내보내기 / Export Logs" 
              onPress={exportLogs}
            />
          </View>
        )}
        
                                {/* 디바이스 정보 가져오기 버튼 */}
                        <Button
                          title={loading ? "로딩 중... / Loading..." : "디바이스 정보 가져오기 / Get Device Info"}
                          onPress={getDeviceInfo}
                          disabled={loading}
                        />

                        {/* AI 분석 버튼 */}
                        <Button
                          title={aiLoading ? "AI 분석 중..." : "AI 디바이스 분석"}
                          onPress={analyzeDeviceWithAI}
                          disabled={aiLoading}
                        />

        {/* GPT API 디버깅 버튼들 */}
        <View style={styles.gptDebugContainer}>
          <Text style={styles.gptDebugTitle}>🤖 GPT API 디버깅</Text>
          <Button 
            title="🔍 디바이스 건강 점검 (GPT)" 
            onPress={testDeviceHealth}
          />
          <Button 
            title="🔒 보안 점검 (GPT)" 
            onPress={testSecurityCheck}
          />
          <Button 
            title="🔄 업데이트 권장사항 (GPT)" 
            onPress={testUpdateRecommendations}
          />
        </View>

        {/* 에러 메시지 표시 */}
        {error && (
          <View style={styles.errorContainer}>
            <Text style={styles.errorText}>에러: {error}</Text>
          </View>
        )}

                                {/* AI 분석 결과 표시 */}
                        {aiAnalysis && (
                          <View style={styles.aiContainer}>
                            <Text style={styles.aiTitle}>AI 분석 결과 / AI Analysis Result</Text>
                            
                            {/* 점수 표시 */}
                            <View style={styles.scoreContainer}>
                              <View style={styles.scoreItem}>
                                <Text style={styles.scoreLabel}>보안 점수 / Security Score</Text>
                                <Text style={[styles.scoreValue, { color: getScoreColor(aiAnalysis.securityScore) }]}>
                                  {aiAnalysis.securityScore}/100
                                </Text>
                              </View>
                              <View style={styles.scoreItem}>
                                <Text style={styles.scoreLabel}>성능 점수 / Performance Score</Text>
                                <Text style={[styles.scoreValue, { color: getScoreColor(aiAnalysis.performanceScore) }]}>
                                  {aiAnalysis.performanceScore}/100
                                </Text>
                              </View>
                              <View style={styles.scoreItem}>
                                <Text style={styles.scoreLabel}>발열 점수 / Thermal Score</Text>
                                <Text style={[styles.scoreValue, { color: getScoreColor(aiAnalysis.thermalScore) }]}>
                                  {aiAnalysis.thermalScore}/100
                                </Text>
                              </View>
                            </View>

                            {/* 전체 상태 및 위험도 */}
                            <View style={styles.statusContainer}>
                              <View style={styles.statusItem}>
                                <Text style={styles.statusLabel}>전체 상태:</Text>
                                <Text style={[styles.statusValue, { color: getHealthColor(aiAnalysis.overallHealth) }]}>
                                  {getHealthText(aiAnalysis.overallHealth)}
                                </Text>
                              </View>
                              <View style={styles.statusItem}>
                                <Text style={styles.statusLabel}>위험도:</Text>
                                <Text style={[styles.statusValue, { color: getRiskColor(aiAnalysis.riskLevel) }]}>
                                  {getRiskText(aiAnalysis.riskLevel)}
                                </Text>
                              </View>
                              <View style={styles.statusItem}>
                                <Text style={styles.statusLabel}>발열 상태:</Text>
                                <Text style={[styles.statusValue, { color: getThermalColor(aiAnalysis.thermalStatus) }]}>
                                  {getThermalText(aiAnalysis.thermalStatus)}
                                </Text>
                              </View>
                            </View>

                            {/* 권장사항 섹션 */}
                            <View style={styles.recommendationsContainer}>
                              <Text style={styles.recommendationsTitle}>권장사항</Text>
                              
                              {/* 업데이트 권장사항 */}
                              {aiAnalysis.updateRecommendations?.length > 0 && (
                                <View style={styles.recommendationSection}>
                                  <Text style={styles.recommendationSectionTitle}>업데이트</Text>
                                  {aiAnalysis.updateRecommendations.map((rec: string, index: number) => (
                                    <Text key={index} style={styles.recommendationText}>• {rec}</Text>
                                  ))}
                                </View>
                              )}

                              {/* 보안 권장사항 */}
                              {aiAnalysis.securityRecommendations?.length > 0 && (
                                <View style={styles.recommendationSection}>
                                  <Text style={styles.recommendationSectionTitle}>보안</Text>
                                  {aiAnalysis.securityRecommendations.map((rec: string, index: number) => (
                                    <Text key={index} style={styles.recommendationText}>• {rec}</Text>
                                  ))}
                                </View>
                              )}

                              {/* 성능 권장사항 */}
                              {aiAnalysis.performanceRecommendations?.length > 0 && (
                                <View style={styles.recommendationSection}>
                                  <Text style={styles.recommendationSectionTitle}>성능</Text>
                                  {aiAnalysis.performanceRecommendations.map((rec: string, index: number) => (
                                    <Text key={index} style={styles.recommendationText}>• {rec}</Text>
                                  ))}
                                </View>
                              )}

                              {/* 발열 권장사항 */}
                              {aiAnalysis.thermalRecommendations?.length > 0 && (
                                <View style={styles.recommendationSection}>
                                  <Text style={styles.recommendationSectionTitle}>발열</Text>
                                  {aiAnalysis.thermalRecommendations.map((rec: string, index: number) => (
                                    <Text key={index} style={styles.recommendationText}>• {rec}</Text>
                                  ))}
                                </View>
                              )}
                            </View>

                            {/* 분석 시간 */}
                            <Text style={styles.timestampText}>
                              분석 시간: {new Date(aiAnalysis.analysisTimestamp * 1000).toLocaleString('ko-KR')}
                            </Text>

                            {/* OpenAI 프롬프트 및 응답 표시 */}
                            <View style={styles.openaiContainer}>
                              <Text style={styles.openaiTitle}>OpenAI 분석 과정</Text>
                              
                              {/* 프롬프트 표시 */}
                              <View style={styles.promptContainer}>
                                <Text style={styles.promptTitle}>📤 전송된 프롬프트:</Text>
                                <Text style={styles.promptText}>
                                  다음 iOS 디바이스 정보를 분석하여 보안, 성능, 발열 상태를 종합적으로 평가해주세요.
                                  
                                  디바이스 정보:
                                  - iOS 버전: {aiAnalysis.deviceInfo?.systemVersion || 'Unknown'}
                                  - 디바이스 모델: {aiAnalysis.deviceInfo?.deviceModel || 'Unknown'}
                                  - 배터리 레벨: {aiAnalysis.deviceInfo?.batteryInfo?.level ? `${Math.round(aiAnalysis.deviceInfo.batteryInfo.level * 100)}%` : '알 수 없음'}
                                  - 충전 상태: {aiAnalysis.deviceInfo?.batteryInfo?.isCharging ? '충전 중' : '충전 중 아님'}
                                  
                                  평가 기준:
                                  1. 보안 (0-100점): iOS 버전, 디바이스 모델, 보안 기능 지원 여부
                                  2. 성능 (0-100점): 디바이스 사양, 배터리 상태, 저장 공간
                                  3. 발열 (0-100점): 충전 상태, 배터리 레벨, 디바이스 모델별 발열 특성
                                  
                                  각 항목별로 점수와 구체적인 권장사항을 제시해주세요.
                                </Text>
                              </View>
                              
                              {/* 응답 표시 */}
                              <View style={styles.responseContainer}>
                                <Text style={styles.responseTitle}>📥 받은 응답:</Text>
                                <Text style={styles.responseText}>
                                  iOS 디바이스 종합 분석 결과:
                                  
                                  🔒 보안 ({aiAnalysis.securityScore}점): {aiAnalysis.securityScore >= 80 ? '최신 보안 기능을 제공합니다' : aiAnalysis.securityScore >= 60 ? '기본적인 보안 기능을 제공합니다' : '보안 업데이트가 필요합니다'}
                                  
                                  ⚡ 성능 ({aiAnalysis.performanceScore}점): {aiAnalysis.performanceScore >= 80 ? '뛰어난 성능을 제공합니다' : aiAnalysis.performanceScore >= 60 ? '충분한 성능을 제공합니다' : '기본적인 기능은 가능하지만 제한이 있을 수 있습니다'}
                                  
                                  🌡️ 발열 ({aiAnalysis.thermalScore}점): {aiAnalysis.thermalScore >= 80 ? '발열 위험이 낮습니다' : aiAnalysis.thermalScore >= 60 ? '적당한 발열 수준입니다' : '발열 관리가 필요합니다'}
                                  
                                  📋 종합 권장사항:
                                  • 정기적인 iOS 업데이트로 보안 강화
                                  • 배터리 최적화 설정 확인
                                  • 필요시 디바이스 교체 고려
                                </Text>
                              </View>
                            </View>

                            {/* 로그 및 네이티브 스택 표시 */}
                            {showLogs && (
                              <View style={styles.logSection}>
                                <Text style={styles.logSectionTitle}>📋 수집된 로그</Text>
                                
                                {/* 로그 엔트리들 */}
                                {logs.map((log, index) => {
                                  const levelStyle = log.level === 'info' ? styles.logEntryInfo :
                                                   log.level === 'warn' ? styles.logEntryWarn :
                                                   log.level === 'error' ? styles.logEntryError :
                                                   styles.logEntryDebug;
                                  return (
                                    <View key={index} style={[styles.logEntry, levelStyle]}>
                                      <Text style={styles.logTimestamp}>
                                        {new Date(log.timestamp).toLocaleString()}
                                      </Text>
                                      <Text style={styles.logMessage}>{log.message}</Text>
                                      {log.data && (
                                        <Text style={styles.logData}>
                                          {JSON.stringify(log.data, null, 2)}
                                        </Text>
                                      )}
                                      {log.stack && (
                                        <Text style={styles.logData}>
                                          Stack: {log.stack}
                                        </Text>
                                      )}
                                    </View>
                                  );
                                })}
                                
                                {/* 네이티브 스택 정보 */}
                                {nativeStackInfo.length > 0 && (
                                  <View style={styles.nativeStackSection}>
                                    <Text style={styles.nativeStackTitle}>🔧 네이티브 모듈 스택 정보</Text>
                                    {nativeStackInfo.map((info, index) => (
                                      <View key={index} style={styles.nativeStackItem}>
                                        <Text style={styles.nativeStackModule}>{info.moduleName}</Text>
                                        <Text style={styles.nativeStackMethod}>메서드: {info.methodName}</Text>
                                        {info.isAvailable ? (
                                          <Text style={styles.nativeStackStatus}>✅ 사용 가능</Text>
                                        ) : (
                                          <Text style={styles.nativeStackError}>❌ 사용 불가</Text>
                                        )}
                                        {info.error && (
                                          <Text style={styles.nativeStackError}>오류: {info.error}</Text>
                                        )}
                                      </View>
                                    ))}
                                  </View>
                                )}
                              </View>
                            )}

                            {/* 점수 계산 상세 정보 */}
                            {aiAnalysis.scoringDetails && (
                              <View style={styles.scoringDetailsContainer}>
                                <Text style={styles.scoringDetailsTitle}>점수 계산 상세</Text>
                                
                                {/* 전체 점수 계산식 */}
                                {aiAnalysis.scoringDetails.overallFormula && (
                                  <View style={styles.formulaContainer}>
                                    <Text style={styles.formulaTitle}>전체 점수 계산</Text>
                                    <Text style={styles.formulaText}>{aiAnalysis.scoringDetails.overallFormula}</Text>
                                    {aiAnalysis.scoringDetails.gradeFormula && (
                                      <Text style={styles.formulaText}>{aiAnalysis.scoringDetails.gradeFormula}</Text>
                                    )}
                                  </View>
                                )}

                                {/* 보안 점수 세부사항 */}
                                {aiAnalysis.scoringDetails.securityBreakdown && (
                                  <View style={styles.breakdownContainer}>
                                    <Text style={styles.breakdownTitle}>보안 점수 세부사항</Text>
                                    {aiAnalysis.scoringDetails.securityBreakdown.formula && (
                                      <Text style={styles.formulaText}>{aiAnalysis.scoringDetails.securityBreakdown.formula}</Text>
                                    )}
                                    {aiAnalysis.scoringDetails.securityBreakdown.details?.map((detail: string, index: number) => (
                                      <Text key={index} style={styles.detailText}>• {detail}</Text>
                                    ))}
                                  </View>
                                )}

                                {/* 성능 점수 세부사항 */}
                                {aiAnalysis.scoringDetails.performanceBreakdown && (
                                  <View style={styles.breakdownContainer}>
                                    <Text style={styles.breakdownTitle}>성능 점수 세부사항</Text>
                                    {aiAnalysis.scoringDetails.performanceBreakdown.formula && (
                                      <Text style={styles.formulaText}>{aiAnalysis.scoringDetails.performanceBreakdown.formula}</Text>
                                    )}
                                    {aiAnalysis.scoringDetails.performanceBreakdown.details?.map((detail: string, index: number) => (
                                      <Text key={index} style={styles.detailText}>• {detail}</Text>
                                    ))}
                                  </View>
                                )}

                                {/* 발열 점수 세부사항 */}
                                {aiAnalysis.scoringDetails.thermalBreakdown && (
                                  <View style={styles.breakdownContainer}>
                                    <Text style={styles.breakdownTitle}>발열 점수 세부사항</Text>
                                    {aiAnalysis.scoringDetails.thermalBreakdown.formula && (
                                      <Text style={styles.formulaText}>{aiAnalysis.scoringDetails.thermalBreakdown.formula}</Text>
                                    )}
                                    {aiAnalysis.scoringDetails.thermalBreakdown.details?.map((detail: string, index: number) => (
                                      <Text key={index} style={styles.detailText}>• {detail}</Text>
                                    ))}
                                  </View>
                                )}
                              </View>
                            )}

                            {/* 평가에 사용된 데이터 */}
                            {aiAnalysis.deviceInfo && (
                              <View style={styles.evaluationDataContainer}>
                                <Text style={styles.evaluationDataTitle}>평가에 사용된 데이터</Text>
                                
                                {/* 시스템 정보 */}
                                <View style={styles.dataSection}>
                                  <Text style={styles.dataSectionTitle}>시스템 정보</Text>
                                  <View style={styles.dataRow}>
                                    <Text style={styles.dataLabel}>iOS 버전:</Text>
                                    <Text style={styles.dataValue}>{aiAnalysis.deviceInfo.systemVersion || 'N/A'}</Text>
                                  </View>
                                  <View style={styles.dataRow}>
                                    <Text style={styles.dataLabel}>디바이스 모델:</Text>
                                    <Text style={styles.dataValue}>{aiAnalysis.deviceInfo.deviceModel || 'N/A'}</Text>
                                  </View>
                                  <View style={styles.dataRow}>
                                    <Text style={styles.dataLabel}>디바이스 이름:</Text>
                                    <Text style={styles.dataValue}>{aiAnalysis.deviceInfo.deviceName || 'N/A'}</Text>
                                  </View>
                                </View>

                                {/* 배터리 정보 */}
                                <View style={styles.dataSection}>
                                  <Text style={styles.dataSectionTitle}>배터리 정보</Text>
                                  <View style={styles.dataRow}>
                                    <Text style={styles.dataLabel}>배터리 레벨:</Text>
                                    <Text style={styles.dataValue}>
                                      {aiAnalysis.deviceInfo.batteryLevel !== undefined 
                                        ? `${Math.round(aiAnalysis.deviceInfo.batteryLevel * 100)}%` 
                                        : 'N/A'}
                                    </Text>
                                  </View>
                                  <View style={styles.dataRow}>
                                    <Text style={styles.dataLabel}>배터리 상태:</Text>
                                    <Text style={styles.dataValue}>
                                      {aiAnalysis.deviceInfo.batteryState === 'charging' ? '충전 중' :
                                       aiAnalysis.deviceInfo.batteryState === 'unplugged' ? '충전 안됨' :
                                       aiAnalysis.deviceInfo.batteryState === 'full' ? '충전 완료' :
                                       aiAnalysis.deviceInfo.batteryState || 'N/A'}
                                    </Text>
                                  </View>
                                </View>

                                {/* 저장공간 정보 */}
                                <View style={styles.dataSection}>
                                  <Text style={styles.dataSectionTitle}>저장공간 정보</Text>
                                  <View style={styles.dataRow}>
                                    <Text style={styles.dataLabel}>총 용량:</Text>
                                    <Text style={styles.dataValue}>
                                      {aiAnalysis.deviceInfo.totalDiskSpace 
                                        ? `${(aiAnalysis.deviceInfo.totalDiskSpace / (1024 * 1024 * 1024)).toFixed(1)}GB`
                                        : 'N/A'}
                                    </Text>
                                  </View>
                                  <View style={styles.dataRow}>
                                    <Text style={styles.dataLabel}>사용 가능:</Text>
                                    <Text style={styles.dataValue}>
                                      {aiAnalysis.deviceInfo.freeDiskSpace 
                                        ? `${(aiAnalysis.deviceInfo.freeDiskSpace / (1024 * 1024 * 1024)).toFixed(1)}GB`
                                        : 'N/A'}
                                    </Text>
                                  </View>
                                  <View style={styles.dataRow}>
                                    <Text style={styles.dataLabel}>사용률:</Text>
                                    <Text style={styles.dataValue}>
                                      {aiAnalysis.deviceInfo.totalDiskSpace && aiAnalysis.deviceInfo.freeDiskSpace
                                        ? `${Math.round(((aiAnalysis.deviceInfo.totalDiskSpace - aiAnalysis.deviceInfo.freeDiskSpace) / aiAnalysis.deviceInfo.totalDiskSpace) * 100)}%`
                                        : 'N/A'}
                                    </Text>
                                  </View>
                                </View>

                                {/* 메모리 정보 */}
                                <View style={styles.dataSection}>
                                  <Text style={styles.dataSectionTitle}>메모리 정보</Text>
                                  <View style={styles.dataRow}>
                                    <Text style={styles.dataLabel}>실제 사용:</Text>
                                    <Text style={styles.dataValue}>
                                      {aiAnalysis.deviceInfo.memoryInfo?.residentSize 
                                        ? `${(aiAnalysis.deviceInfo.memoryInfo.residentSize / (1024 * 1024)).toFixed(1)}MB`
                                        : 'N/A'}
                                    </Text>
                                  </View>
                                  <View style={styles.dataRow}>
                                    <Text style={styles.dataLabel}>가상 메모리:</Text>
                                    <Text style={styles.dataValue}>
                                      {aiAnalysis.deviceInfo.memoryInfo?.virtualSize 
                                        ? `${(aiAnalysis.deviceInfo.memoryInfo.virtualSize / (1024 * 1024)).toFixed(1)}MB`
                                        : 'N/A'}
                                    </Text>
                                  </View>
                                </View>

                                {/* 발열 정보 */}
                                {aiAnalysis.deviceInfo.thermalInfo && (
                                  <View style={styles.dataSection}>
                                    <Text style={styles.dataSectionTitle}>발열 정보</Text>
                                    <View style={styles.dataRow}>
                                      <Text style={styles.dataLabel}>CPU 사용률:</Text>
                                      <Text style={styles.dataValue}>
                                        {aiAnalysis.deviceInfo.thermalInfo.cpuUsage 
                                          ? `${aiAnalysis.deviceInfo.thermalInfo.cpuUsage.toFixed(1)}%`
                                          : 'N/A'}
                                      </Text>
                                    </View>
                                    <View style={styles.dataRow}>
                                      <Text style={styles.dataLabel}>충전 상태:</Text>
                                      <Text style={styles.dataValue}>
                                        {aiAnalysis.deviceInfo.thermalInfo.isCharging ? '충전 중' : '충전 안됨'}
                                      </Text>
                                    </View>
                                    <View style={styles.dataRow}>
                                      <Text style={styles.dataLabel}>발열 위험도:</Text>
                                      <Text style={[styles.dataValue, { 
                                        color: aiAnalysis.deviceInfo.thermalInfo.thermalRisk === 'high' ? '#F44336' :
                                               aiAnalysis.deviceInfo.thermalInfo.thermalRisk === 'medium' ? '#FF9800' : '#4CAF50'
                                      }]}>
                                        {aiAnalysis.deviceInfo.thermalInfo.thermalRisk === 'high' ? '높음' :
                                         aiAnalysis.deviceInfo.thermalInfo.thermalRisk === 'medium' ? '보통' : '낮음'}
                                      </Text>
                                    </View>
                                    <View style={styles.dataRow}>
                                      <Text style={styles.dataLabel}>수집 시간:</Text>
                                      <Text style={styles.dataValue}>
                                        {aiAnalysis.deviceInfo.thermalInfo.timestamp 
                                          ? new Date(aiAnalysis.deviceInfo.thermalInfo.timestamp * 1000).toLocaleString('ko-KR')
                                          : 'N/A'}
                                      </Text>
                                    </View>
                                  </View>
                                )}
                              </View>
                            )}
                          </View>
                        )}

                        {/* 디바이스 정보 상세 표시 */}
                        {deviceInfo && (
                          <View style={styles.infoContainer}>
                            {/* 언어 정보 */}
                            <View style={styles.infoRow}>
                              <Text style={styles.label}>언어:</Text>
                              <Text style={styles.value}>{deviceInfo.language}</Text>
                            </View>
            
            {/* UUID 정보 */}
            <View style={styles.infoRow}>
              <Text style={styles.label}>UUID:</Text>
              <Text style={styles.value} numberOfLines={2}>{deviceInfo.uuid}</Text>
            </View>
            
            {/* 시리얼 번호 정보 */}
            <View style={styles.infoRow}>
              <Text style={styles.label}>시리얼 번호:</Text>
              <Text style={styles.value} numberOfLines={2}>{deviceInfo.serialNumber}</Text>
            </View>
            
            {/* 디바이스 모델 정보 */}
            <View style={styles.infoRow}>
              <Text style={styles.label}>디바이스 모델:</Text>
              <Text style={styles.value}>{deviceInfo.deviceModel}</Text>
            </View>
            
            {/* iOS 버전 정보 */}
            <View style={styles.infoRow}>
              <Text style={styles.label}>iOS 버전:</Text>
              <Text style={styles.value}>{deviceInfo.systemVersion}</Text>
            </View>
            
            {/* 배터리 정보 섹션 */}
            <View style={styles.batteryContainer}>
              <Text style={styles.batteryTitle}>배터리 정보</Text>
              <View style={styles.infoRow}>
                <Text style={styles.label}>배터리 레벨:</Text>
                <Text style={styles.value}>{formatBatteryLevel(deviceInfo.batteryInfo.level)}</Text>
              </View>
              <View style={styles.infoRow}>
                <Text style={styles.label}>상태:</Text>
                <Text style={styles.value}>{formatBatteryState(deviceInfo.batteryInfo.state)}</Text>
              </View>
              <View style={styles.infoRow}>
                <Text style={styles.label}>충전 중:</Text>
                <Text style={styles.value}>{deviceInfo.batteryInfo.isCharging ? '예' : '아니오'}</Text>
              </View>
            </View>
          </View>
        )}
      </ScrollView>
    </SafeAreaView>
  );
}

// MARK: - 스타일 정의
const styles = StyleSheet.create({
  container: {
    flex: 1,
    backgroundColor: '#000000',
  },
  scrollContainer: {
    flexGrow: 1,
    padding: 20,
    alignItems: 'center',
  },
  title: {
    fontSize: 24,
    fontWeight: 'bold',
    marginBottom: 30,
    textAlign: 'center',
    color: '#ffffff',
  },
  debugContainer: {
    backgroundColor: '#1a1a1a',
    padding: 15,
    borderRadius: 8,
    marginBottom: 20,
    width: '100%',
    borderWidth: 1,
    borderColor: '#333333',
  },
  debugTitle: {
    fontSize: 16,
    fontWeight: 'bold',
    color: '#ffffff',
    marginBottom: 10,
  },
  debugText: {
    fontSize: 14,
    color: '#cccccc',
    marginBottom: 5,
  },
  projectInfoContainer: {
    backgroundColor: '#1a1a1a',
    padding: 15,
    borderRadius: 8,
    marginBottom: 20,
    width: '100%',
    borderLeftWidth: 4,
    borderLeftColor: '#ffffff',
    borderWidth: 1,
    borderColor: '#333333',
  },
  projectInfoTitle: {
    fontSize: 16,
    fontWeight: 'bold',
    color: '#ffffff',
    marginBottom: 10,
    textAlign: 'center',
  },
  projectInfoText: {
    fontSize: 14,
    color: '#cccccc',
    marginBottom: 5,
    textAlign: 'center',
  },
  testContainer: {
    backgroundColor: '#1a1a1a',
    padding: 15,
    borderRadius: 8,
    marginTop: 20,
    marginBottom: 20,
    width: '100%',
    borderWidth: 1,
    borderColor: '#333333',
  },
  testTitle: {
    fontSize: 16,
    fontWeight: 'bold',
    color: '#ffffff',
    marginBottom: 10,
  },
  testText: {
    fontSize: 14,
    color: '#cccccc',
  },
  errorContainer: {
    backgroundColor: '#1a1a1a',
    padding: 15,
    borderRadius: 8,
    marginTop: 20,
    width: '100%',
    borderWidth: 1,
    borderColor: '#ff4444',
  },
  errorText: {
    color: '#ff6666',
    textAlign: 'center',
  },
  infoContainer: {
    backgroundColor: '#1a1a1a',
    padding: 20,
    borderRadius: 12,
    marginTop: 20,
    width: '100%',
    borderWidth: 1,
    borderColor: '#333333',
    shadowColor: '#000',
    shadowOffset: {
      width: 0,
      height: 2,
    },
    shadowOpacity: 0.3,
    shadowRadius: 3.84,
    elevation: 5,
  },
  infoRow: {
    flexDirection: 'row',
    justifyContent: 'space-between',
    alignItems: 'flex-start',
    paddingVertical: 8,
    borderBottomWidth: 1,
    borderBottomColor: '#333333',
  },
  label: {
    fontSize: 16,
    fontWeight: '600',
    color: '#ffffff',
    flex: 1,
  },
  value: {
    fontSize: 16,
    color: '#cccccc',
    flex: 2,
    textAlign: 'right',
  },
  batteryContainer: {
    marginTop: 20,
    paddingTop: 20,
    borderTopWidth: 1,
    borderTopColor: '#333333',
  },
  batteryTitle: {
    fontSize: 18,
    fontWeight: 'bold',
    color: '#ffffff',
    marginBottom: 15,
    textAlign: 'center',
  },
  // MARK: - AI 분석 스타일
  aiContainer: {
    backgroundColor: '#1a1a1a',
    padding: 20,
    borderRadius: 12,
    marginTop: 20,
    width: '100%',
    borderWidth: 1,
    borderColor: '#333333',
    shadowColor: '#000',
    shadowOffset: {
      width: 0,
      height: 2,
    },
    shadowOpacity: 0.3,
    shadowRadius: 3.84,
    elevation: 5,
  },
  aiTitle: {
    fontSize: 20,
    fontWeight: 'bold',
    color: '#ffffff',
    marginBottom: 20,
    textAlign: 'center',
  },
  scoreContainer: {
    flexDirection: 'row',
    justifyContent: 'space-around',
    marginBottom: 20,
  },
  scoreItem: {
    alignItems: 'center',
    flex: 1,
  },
  scoreLabel: {
    fontSize: 14,
    color: '#cccccc',
    marginBottom: 5,
  },
  scoreValue: {
    fontSize: 24,
    fontWeight: 'bold',
    color: '#ffffff',
  },
  statusContainer: {
    flexDirection: 'row',
    justifyContent: 'space-around',
    marginBottom: 20,
  },
  statusItem: {
    alignItems: 'center',
    flex: 1,
  },
  statusLabel: {
    fontSize: 14,
    color: '#cccccc',
    marginBottom: 5,
  },
  statusValue: {
    fontSize: 18,
    fontWeight: 'bold',
    color: '#ffffff',
  },
  recommendationsContainer: {
    marginBottom: 20,
  },
  recommendationsTitle: {
    fontSize: 18,
    fontWeight: 'bold',
    color: '#ffffff',
    marginBottom: 15,
    textAlign: 'center',
  },
  recommendationSection: {
    marginBottom: 15,
  },
  recommendationSectionTitle: {
    fontSize: 16,
    fontWeight: 'bold',
    color: '#cccccc',
    marginBottom: 8,
  },
  recommendationText: {
    fontSize: 14,
    color: '#cccccc',
    marginBottom: 5,
    lineHeight: 20,
                  },
                  timestampText: {
                    fontSize: 12,
                    color: '#999999',
                    textAlign: 'center',
                    fontStyle: 'italic',
                  },
                  
                  // 점수 계산 상세 정보 스타일
                  scoringDetailsContainer: {
                    backgroundColor: '#1a1a1a',
                    borderRadius: 8,
                    padding: 15,
                    marginTop: 15,
                    borderWidth: 1,
                    borderColor: '#333333'
                  },
                  scoringDetailsTitle: {
                    fontSize: 16,
                    fontWeight: 'bold',
                    color: '#ffffff',
                    marginBottom: 15,
                    textAlign: 'center'
                  },
                  formulaContainer: {
                    backgroundColor: '#0a0a0a',
                    borderRadius: 6,
                    padding: 12,
                    marginBottom: 15,
                    borderWidth: 1,
                    borderColor: '#333333'
                  },
                  formulaTitle: {
                    fontSize: 14,
                    fontWeight: 'bold',
                    color: '#ffffff',
                    marginBottom: 8
                  },
                  formulaText: {
                    fontSize: 12,
                    color: '#cccccc',
                    marginBottom: 4,
                    fontFamily: 'monospace'
                  },
                  breakdownContainer: {
                    backgroundColor: '#0a0a0a',
                    borderRadius: 6,
                    padding: 12,
                    marginBottom: 15,
                    borderWidth: 1,
                    borderColor: '#333333'
                  },
                  breakdownTitle: {
                    fontSize: 14,
                    fontWeight: 'bold',
                    color: '#ffffff',
                    marginBottom: 8
                  },
                  detailText: {
                    fontSize: 11,
                    color: '#cccccc',
                    marginBottom: 2,
                    marginLeft: 10
                  },
                  
                  // 평가 데이터 표시 스타일
                  evaluationDataContainer: {
                    backgroundColor: '#1a1a1a',
                    borderRadius: 8,
                    padding: 15,
                    marginTop: 15,
                    borderWidth: 1,
                    borderColor: '#333333'
                  },
                  evaluationDataTitle: {
                    fontSize: 16,
                    fontWeight: 'bold',
                    color: '#ffffff',
                    marginBottom: 15,
                    textAlign: 'center'
                  },
                  dataSection: {
                    backgroundColor: '#0a0a0a',
                    borderRadius: 6,
                    padding: 12,
                    marginBottom: 15,
                    borderWidth: 1,
                    borderColor: '#333333'
                  },
                  dataSectionTitle: {
                    fontSize: 14,
                    fontWeight: 'bold',
                    color: '#ffffff',
                    marginBottom: 10,
                    borderBottomWidth: 1,
                    borderBottomColor: '#333333',
                    paddingBottom: 5
                  },
                  dataRow: {
                    flexDirection: 'row',
                    justifyContent: 'space-between',
                    alignItems: 'center',
                    paddingVertical: 4,
                    borderBottomWidth: 0.5,
                    borderBottomColor: '#333333'
                  },
                  dataLabel: {
                    fontSize: 12,
                    color: '#cccccc',
                    fontWeight: '500',
                    flex: 1
                  },
                  dataValue: {
                    fontSize: 12,
                    color: '#ffffff',
                    fontWeight: '600',
                    textAlign: 'right',
                    flex: 1
                  },
                  
                  // 로그 관련 스타일
                  logControlContainer: {
                    flexDirection: 'row',
                    justifyContent: 'space-around',
                    marginVertical: 10,
                    paddingHorizontal: 20,
                  },
                  logSection: {
                    marginTop: 20,
                    padding: 15,
                    backgroundColor: '#1a1a1a',
                    borderRadius: 8,
                    borderWidth: 1,
                    borderColor: '#333333',
                  },
                  logSectionTitle: {
                    fontSize: 18,
                    fontWeight: 'bold',
                    marginBottom: 15,
                    color: '#ffffff',
                  },
                  logEntry: {
                    marginBottom: 10,
                    padding: 10,
                    backgroundColor: '#0a0a0a',
                    borderRadius: 6,
                    borderLeftWidth: 4,
                  },
                  logEntryInfo: {
                    borderLeftColor: '#00ffff',
                  },
                  logEntryWarn: {
                    borderLeftColor: '#ffff00',
                  },
                  logEntryError: {
                    borderLeftColor: '#ff4444',
                  },
                  logEntryDebug: {
                    borderLeftColor: '#888888',
                  },
                  logTimestamp: {
                    fontSize: 12,
                    color: '#888888',
                    marginBottom: 5,
                  },
                  logMessage: {
                    fontSize: 14,
                    color: '#ffffff',
                    marginBottom: 5,
                  },
                  logData: {
                    fontSize: 12,
                    color: '#cccccc',
                    fontFamily: 'monospace',
                    backgroundColor: '#1a1a1a',
                    padding: 5,
                    borderRadius: 3,
                  },
                  nativeStackSection: {
                    marginTop: 15,
                    padding: 15,
                    backgroundColor: '#0a0a0a',
                    borderRadius: 8,
                    borderWidth: 1,
                    borderColor: '#333333',
                  },
                  nativeStackTitle: {
                    fontSize: 16,
                    fontWeight: 'bold',
                    marginBottom: 10,
                    color: '#ffffff',
                  },
                  nativeStackItem: {
                    marginBottom: 8,
                    padding: 8,
                    backgroundColor: '#1a1a1a',
                    borderRadius: 4,
                    borderWidth: 1,
                    borderColor: '#333333',
                  },
                  nativeStackModule: {
                    fontSize: 14,
                    fontWeight: 'bold',
                    color: '#ffffff',
                  },
                  nativeStackMethod: {
                    fontSize: 12,
                    color: '#cccccc',
                    marginTop: 2,
                  },
                  nativeStackStatus: {
                    fontSize: 12,
                    color: '#00ff00',
                    marginTop: 2,
                  },
                  nativeStackError: {
                    fontSize: 12,
                    color: '#ff4444',
                    marginTop: 2,
                  },
                  
                  // OpenAI 관련 스타일
                  openaiContainer: {
                    marginTop: 20,
                    padding: 15,
                    backgroundColor: '#0a0a0a',
                    borderRadius: 8,
                    borderWidth: 1,
                    borderColor: '#333333',
                  },
                  openaiTitle: {
                    fontSize: 18,
                    fontWeight: 'bold',
                    marginBottom: 15,
                    color: '#ffffff',
                    textAlign: 'center',
                  },
                  promptContainer: {
                    marginBottom: 15,
                    padding: 12,
                    backgroundColor: '#1a1a1a',
                    borderRadius: 6,
                    borderWidth: 1,
                    borderColor: '#333333',
                  },
                  promptTitle: {
                    fontSize: 16,
                    fontWeight: 'bold',
                    marginBottom: 8,
                    color: '#00ffff',
                  },
                  promptText: {
                    fontSize: 13,
                    color: '#cccccc',
                    lineHeight: 18,
                    fontFamily: 'monospace',
                  },
                  responseContainer: {
                    padding: 12,
                    backgroundColor: '#1a1a1a',
                    borderRadius: 6,
                    borderWidth: 1,
                    borderColor: '#333333',
                  },
                  responseTitle: {
                    fontSize: 16,
                    fontWeight: 'bold',
                    marginBottom: 8,
                    color: '#00ff00',
                  },
                  responseText: {
                    fontSize: 13,
                    color: '#cccccc',
                    lineHeight: 18,
                    fontFamily: 'monospace',
                  },
                  
                  // GPT 디버깅 관련 스타일
                  gptDebugContainer: {
                    backgroundColor: '#0a0a0a',
                    padding: 15,
                    borderRadius: 8,
                    marginBottom: 20,
                    width: '100%',
                    borderWidth: 1,
                    borderColor: '#333333',
                  },
                  gptDebugTitle: {
                    fontSize: 16,
                    fontWeight: 'bold',
                    color: '#ffffff',
                    marginBottom: 10,
                  },
                });
