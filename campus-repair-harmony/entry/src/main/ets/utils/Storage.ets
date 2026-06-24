import preferences from '@ohos.data.preferences';
import { User } from '../model/User';

// 本地存储工具类
export class StorageUtil {
  private static readonly STORE_NAME = 'campus_repair_store';
  private static store: preferences.Preferences | null = null;

  // 初始化存储
  static async init(context: Context): Promise<void> {
    try {
      StorageUtil.store = await preferences.getPreferences(context, StorageUtil.STORE_NAME);
    } catch (error) {
      console.error('Preferences初始化失败:', error);
    }
  }

  // 保存Token
  static async setToken(token: string): Promise<void> {
    if (StorageUtil.store) {
      try {
        await StorageUtil.store.put('token', token);
        await StorageUtil.store.flush();
      } catch (error) {
        console.error('保存Token失败:', error);
      }
    }
  }

  // 获取Token
  static async getToken(): Promise<string> {
    if (StorageUtil.store) {
      try {
        const value = await StorageUtil.store.get('token', '');
        return value as string;
      } catch (error) {
        console.error('获取Token失败:', error);
      }
    }
    return '';
  }

  // 保存用户信息
  static async setUser(user: User): Promise<void> {
    if (StorageUtil.store) {
      try {
        await StorageUtil.store.put('user', JSON.stringify(user));
        await StorageUtil.store.flush();
      } catch (error) {
        console.error('保存用户信息失败:', error);
      }
    }
  }

  // 获取用户信息
  static async getUser(): Promise<User | null> {
    if (StorageUtil.store) {
      try {
        const userStr = await StorageUtil.store.get('user', '');
        if (userStr) {
          return JSON.parse(userStr as string) as User;
        }
      } catch (error) {
        console.error('获取用户信息失败:', error);
      }
    }
    return null;
  }

  // 清除所有数据（退出登录）
  static async clear(): Promise<void> {
    if (StorageUtil.store) {
      try {
        await StorageUtil.store.clear();
        await StorageUtil.store.flush();
      } catch (error) {
        console.error('清除数据失败:', error);
      }
    }
  }

  // 检查是否已登录
  static async isLoggedIn(): Promise<boolean> {
    const token = await StorageUtil.getToken();
    return token.length > 0;
  }
}