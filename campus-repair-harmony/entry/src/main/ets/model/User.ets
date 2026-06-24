// 用户模型
export interface User {
  id: number;
  userId: string;
  username: string;
  name: string;
  realName: string;
  role: number; // 0-学生 1-维修工 2-管理员
  phone: string;
  dormitory?: string;
  roomNumber?: string;
  createTime: string;
}

// 用户角色枚举
export enum UserRole {
  STUDENT = 0,
  REPAIRMAN = 1,
  ADMIN = 2
}

// 角色名称映射
export function getRoleName(role: number): string {
  switch (role) {
    case UserRole.STUDENT:
      return '学生';
    case UserRole.REPAIRMAN:
      return '维修工';
    case UserRole.ADMIN:
      return '管理员';
    default:
      return '未知';
  }
}

// 获取用户显示名称
export function getDisplayName(user: User): string {
  if (user.realName && user.realName.length > 0) {
    return user.realName;
  }
  if (user.name && user.name.length > 0) {
    return user.name;
  }
  return user.username || '未知用户';
}