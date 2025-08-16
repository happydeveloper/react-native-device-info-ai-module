import { NativeModule } from 'react-native';

export interface BatteryInfo {
  level: number;
  state: string;
  isCharging: boolean;
}

export interface DeviceInfo {
  language: string;
  uuid: string;
  serialNumber: string;
  batteryInfo: BatteryInfo;
  deviceModel: string;
  systemVersion: string;
}

export interface DeviceHealthInfo {
  deviceModel: string;
  systemVersion: string;
  systemName: string;
  batteryLevel: number;
  batteryState: string;
  language: string;
  region: string;
  timeZone: string;
  availableStorage: number;
  networkType: string;
}

export interface HealthReport {
  timestamp: number;
  deviceInfo: DeviceHealthInfo;
  healthScore: number;
  recommendations: string[];
  warnings: string[];
  gptResponse: string;
}

export interface SecurityReport {
  timestamp: number;
  securityScore: number;
  threats: string[];
  recommendations: string[];
  gptResponse: string;
}

export interface UpdateReport {
  timestamp: number;
  currentVersion: string;
  recommendations: string[];
  priority: 'low' | 'medium' | 'high';
  gptResponse: string;
}

export interface DeviceInfoModuleInterface extends NativeModule {
  getDeviceInfo(): Promise<DeviceInfo>;
}

export interface TestModuleInterface extends NativeModule {
  testMethod(): Promise<string>;
}

export interface DeviceHealthModuleInterface extends NativeModule {
  checkDeviceHealth(): Promise<HealthReport>;
  performSecurityCheck(): Promise<SecurityReport>;
  getUpdateRecommendations(): Promise<UpdateReport>;
}

export interface AIModuleInterface extends NativeModule {
  analyzeDeviceWithAI(): Promise<{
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
  performComparativeAnalysis(): Promise<{
    currentDevice: any;
    comparisonTargets: any[];
    performanceComparison: any;
    securityComparison: any;
    overallRanking: any;
    aiInsights: string[];
    upgradeRecommendations: string[];
  }>;
}

export interface SecureStorageModuleInterface extends NativeModule {
  secureStore(key: string, value: string): Promise<boolean>;
  secureRetrieve(key: string): Promise<string>;
  secureDelete(key: string): Promise<boolean>;
  storeOpenAIAPIKey(apiKey: string): Promise<boolean>;
  retrieveOpenAIAPIKey(): Promise<string>;
  retrieveAllSecureData(): Promise<{
    openaiApiKey: string;
    openaiModel: string;
    openaiOrganization: string;
  }>;
}

declare module 'react-native' {
  interface NativeModulesStatic {
    DeviceInfoModule: DeviceInfoModuleInterface;
    TestModule: TestModuleInterface;
    DeviceHealthModule: DeviceHealthModuleInterface;
    AIModule: AIModuleInterface;
    SecureStorageModule: SecureStorageModuleInterface;
  }
}

export const DeviceInfoModule: DeviceInfoModuleInterface;
export const TestModule: TestModuleInterface;
export const DeviceHealthModule: DeviceHealthModuleInterface;

export function getDeviceInfo(): Promise<DeviceInfo>;
export function testModule(): Promise<string>;
export function checkDeviceHealth(): Promise<HealthReport>;
export function performSecurityCheck(): Promise<SecurityReport>;
export function getUpdateRecommendations(): Promise<UpdateReport>;

declare const _default: {
  DeviceInfoModule: DeviceInfoModuleInterface;
  TestModule: TestModuleInterface;
  DeviceHealthModule: DeviceHealthModuleInterface;
  getDeviceInfo: () => Promise<DeviceInfo>;
  testModule: () => Promise<string>;
  checkDeviceHealth: () => Promise<HealthReport>;
  performSecurityCheck: () => Promise<SecurityReport>;
  getUpdateRecommendations: () => Promise<UpdateReport>;
};

export default _default;
