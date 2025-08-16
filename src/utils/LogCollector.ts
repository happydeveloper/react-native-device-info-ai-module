/**
 * 로그 수집 및 네이티브 스택 수집 유틸리티
 * 버튼 클릭 시 모든 로그와 네이티브 스택을 수집하여 표시합니다.
 */

export interface LogEntry {
  timestamp: number;
  level: 'info' | 'warn' | 'error' | 'debug';
  message: string;
  data?: any;
  stack?: string;
  nativeStack?: string;
}

export interface NativeStackInfo {
  moduleName: string;
  methodName: string;
  isAvailable: boolean;
  error?: string;
  stackTrace?: string;
}

export class LogCollector {
  private static instance: LogCollector;
  private logs: LogEntry[] = [];
  private maxLogs: number = 1000;

  private constructor() {}

  public static getInstance(): LogCollector {
    if (!LogCollector.instance) {
      LogCollector.instance = new LogCollector();
    }
    return LogCollector.instance;
  }

  /**
   * 로그 추가
   */
  public addLog(level: LogEntry['level'], message: string, data?: any, stack?: string): void {
    const logEntry: LogEntry = {
      timestamp: Date.now(),
      level,
      message,
      data,
      stack,
    };

    this.logs.push(logEntry);

    // 최대 로그 수 제한
    if (this.logs.length > this.maxLogs) {
      this.logs = this.logs.slice(-this.maxLogs);
    }

    // 콘솔에도 출력
    console.log(`[${level.toUpperCase()}] ${message}`, data || '');
  }

  /**
   * 네이티브 스택 정보 수집
   */
  public async collectNativeStackInfo(): Promise<NativeStackInfo[]> {
    const { NativeModules } = require('react-native');
    const stackInfo: NativeStackInfo[] = [];

    try {
      // 사용 가능한 모든 네이티브 모듈 확인
      const availableModules = Object.keys(NativeModules);
      
      for (const moduleName of availableModules) {
        const module = NativeModules[moduleName];
        const moduleInfo: NativeStackInfo = {
          moduleName,
          methodName: 'N/A',
          isAvailable: !!module,
        };

        try {
          // 모듈의 메서드들 확인
          if (module && typeof module === 'object') {
            const methods = Object.getOwnPropertyNames(module).filter(
              prop => typeof module[prop] === 'function'
            );
            
            if (methods.length > 0) {
              moduleInfo.methodName = methods.join(', ');
            }
          }
        } catch (error) {
          moduleInfo.error = `메서드 확인 실패: ${error}`;
        }

        stackInfo.push(moduleInfo);
      }
    } catch (error) {
      stackInfo.push({
        moduleName: 'Error',
        methodName: 'N/A',
        isAvailable: false,
        error: `네이티브 스택 수집 실패: ${error}`,
      });
    }

    return stackInfo;
  }

  /**
   * 현재 스택 트레이스 수집
   */
  public collectCurrentStackTrace(): string {
    try {
      const error = new Error();
      return error.stack || '스택 트레이스를 수집할 수 없습니다.';
    } catch (e) {
      return `스택 트레이스 수집 오류: ${e}`;
    }
  }

  /**
   * 모든 로그 가져오기
   */
  public getLogs(): LogEntry[] {
    return [...this.logs];
  }

  /**
   * 로그 초기화
   */
  public clearLogs(): void {
    this.logs = [];
  }

  /**
   * 로그를 텍스트로 내보내기
   */
  public exportLogsAsText(): string {
    return this.logs
      .map(log => {
        const timestamp = new Date(log.timestamp).toISOString();
        const level = log.level.toUpperCase().padEnd(5);
        let text = `[${timestamp}] ${level} ${log.message}`;
        
        if (log.data) {
          text += `\n  Data: ${JSON.stringify(log.data, null, 2)}`;
        }
        
        if (log.stack) {
          text += `\n  Stack: ${log.stack}`;
        }
        
        return text;
      })
      .join('\n\n');
  }

  /**
   * 특정 레벨의 로그만 필터링
   */
  public getLogsByLevel(level: LogEntry['level']): LogEntry[] {
    return this.logs.filter(log => log.level === level);
  }

  /**
   * 최근 N개의 로그 가져오기
   */
  public getRecentLogs(count: number): LogEntry[] {
    return this.logs.slice(-count);
  }
}

export default LogCollector;
