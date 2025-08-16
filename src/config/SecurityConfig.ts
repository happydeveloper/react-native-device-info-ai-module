/**
 * 보안 설정 관리자
 * API 키와 민감한 정보를 안전하게 관리합니다.
 */

export interface SecurityConfig {
  openai: {
    apiKey: string;
    model: string;
    organization?: string;
    timeout: number;
  };
  app: {
    environment: string;
    debugMode: boolean;
    enableAnalytics: boolean;
  };
  logging: {
    level: string;
    enableDebugLogs: boolean;
  };
}

class SecurityConfigManager {
  private static instance: SecurityConfigManager;
  private config: SecurityConfig | null = null;
  private isInitialized = false;

  private constructor() {}

  public static getInstance(): SecurityConfigManager {
    if (!SecurityConfigManager.instance) {
      SecurityConfigManager.instance = new SecurityConfigManager();
    }
    return SecurityConfigManager.instance;
  }

  /**
   * 환경 변수에서 설정을 로드합니다.
   * 프로덕션에서는 환경 변수나 보안 저장소에서 로드해야 합니다.
   */
  public async initialize(): Promise<void> {
    if (this.isInitialized) {
      return;
    }

    try {
      // 개발 환경에서는 .env 파일에서 로드
      // 프로덕션에서는 환경 변수나 보안 저장소에서 로드
      const config = await this.loadConfigFromEnvironment();
      
      // API 키 유효성 검사
      this.validateConfig(config);
      
      this.config = config;
      this.isInitialized = true;
      
      console.log('보안 설정이 성공적으로 초기화되었습니다.');
    } catch (error) {
      console.error('보안 설정 초기화 실패:', error);
      throw new Error('보안 설정을 초기화할 수 없습니다.');
    }
  }

  /**
   * 환경 변수에서 설정을 로드합니다.
   */
  private async loadConfigFromEnvironment(): Promise<SecurityConfig> {
    // React Native에서는 환경 변수 접근이 제한적이므로
    // 개발 환경에서는 하드코딩된 값 사용 (실제로는 보안 저장소 사용)
    // 프로덕션에서는 네이티브 모듈을 통해 보안 저장소에서 로드
    
    const isDevelopment = __DEV__;
    
    if (isDevelopment) {
      // 개발 환경: 환경 변수나 .env 파일에서 로드
      return this.loadDevelopmentConfig();
    } else {
      // 프로덕션 환경: 보안 저장소에서 로드
      return this.loadProductionConfig();
    }
  }

  /**
   * 개발 환경 설정 로드
   */
  private async loadDevelopmentConfig(): Promise<SecurityConfig> {
    // 실제 개발 환경에서는 react-native-dotenv 등을 사용하여 .env 파일 로드
    // 여기서는 예시로 하드코딩 (실제로는 환경 변수에서 로드)
    
    const apiKey = process.env.OPENAI_API_KEY || 'development_key_placeholder';
    const model = process.env.OPENAI_MODEL || 'gpt-5';
    
    if (apiKey === 'development_key_placeholder') {
      console.warn('⚠️ 개발 환경에서 OpenAI API 키가 설정되지 않았습니다.');
      console.warn('실제 API 키를 .env 파일에 설정하거나 환경 변수로 설정하세요.');
    }

    return {
      openai: {
        apiKey,
        model,
        organization: process.env.OPENAI_ORGANIZATION,
        timeout: parseInt(process.env.API_TIMEOUT || '30000'),
      },
      app: {
        environment: process.env.APP_ENV || 'development',
        debugMode: process.env.DEBUG_MODE === 'true',
        enableAnalytics: process.env.ENABLE_ANALYTICS === 'true',
      },
      logging: {
        level: process.env.LOG_LEVEL || 'info',
        enableDebugLogs: __DEV__,
      },
    };
  }

  /**
   * 프로덕션 환경 설정 로드
   */
  private async loadProductionConfig(): Promise<SecurityConfig> {
    // 프로덕션에서는 네이티브 모듈을 통해 보안 저장소에서 로드
    // iOS: Keychain, Android: Keystore 등
    
    try {
      // 여기서는 네이티브 모듈을 통해 보안 저장소에서 로드하는 로직
      // 실제 구현에서는 보안 모듈을 만들어야 함
      
      return {
        openai: {
          apiKey: 'production_key_from_secure_storage',
          model: 'gpt-5',
          timeout: 30000,
        },
        app: {
          environment: 'production',
          debugMode: false,
          enableAnalytics: true,
        },
        logging: {
          level: 'warn',
          enableDebugLogs: false,
        },
      };
    } catch (error) {
      console.error('프로덕션 설정 로드 실패:', error);
      throw new Error('프로덕션 설정을 로드할 수 없습니다.');
    }
  }

  /**
   * 설정 유효성 검사
   */
  private validateConfig(config: SecurityConfig): void {
    if (!config.openai.apiKey || config.openai.apiKey === 'development_key_placeholder') {
      throw new Error('OpenAI API 키가 설정되지 않았습니다.');
    }

    if (!config.openai.model) {
      throw new Error('OpenAI 모델이 설정되지 않았습니다.');
    }

    if (config.openai.timeout <= 0) {
      throw new Error('API 타임아웃이 유효하지 않습니다.');
    }
  }

  /**
   * 설정을 가져옵니다.
   */
  public getConfig(): SecurityConfig {
    if (!this.isInitialized || !this.config) {
      throw new Error('보안 설정이 초기화되지 않았습니다. initialize()를 먼저 호출하세요.');
    }
    return this.config;
  }

  /**
   * OpenAI 설정을 가져옵니다.
   */
  public getOpenAIConfig() {
    return this.getConfig().openai;
  }

  /**
   * 앱 설정을 가져옵니다.
   */
  public getAppConfig() {
    return this.getConfig().app;
  }

  /**
   * 로깅 설정을 가져옵니다.
   */
  public getLoggingConfig() {
    return this.getConfig().logging;
  }

  /**
   * 설정을 재로드합니다.
   */
  public async reload(): Promise<void> {
    this.isInitialized = false;
    this.config = null;
    await this.initialize();
  }

  /**
   * 디버그 정보를 반환합니다 (민감한 정보는 제외).
   */
  public getDebugInfo(): Record<string, any> {
    if (!this.config) {
      return { status: 'not_initialized' };
    }

    return {
      status: 'initialized',
      environment: this.config.app.environment,
      model: this.config.openai.model,
      timeout: this.config.openai.timeout,
      debugMode: this.config.app.debugMode,
      logLevel: this.config.logging.level,
    };
  }
}

export default SecurityConfigManager;
