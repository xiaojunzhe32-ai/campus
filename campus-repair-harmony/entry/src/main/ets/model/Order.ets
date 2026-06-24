// 报修工单模型
export interface RepairOrder {
  id: number;
  userId: number;
  userName: string;
  categoryId: number;
  categoryName: string;
  dormitory: string;
  roomNumber: string;
  contactPhone: string;
  title: string;
  description: string;
  priority: number;
  status: number;
  staffId?: number;
  staffName?: string;
  images?: string[];
  createTime: string;
  updateTime: string;
  completeTime?: string;
  repairResult?: string;
  rating?: number;
  feedback?: string;
}

// 工单状态枚举
export enum OrderStatus {
  PENDING = 0,      // 待处理
  ACCEPTED = 1,     // 已接单
  IN_PROGRESS = 2,  // 维修中
  COMPLETED = 3,    // 已完成
  EVALUATED = 4,    // 已评价
  CANCELLED = 5     // 已取消
}

// 状态名称映射
export function getStatusName(status: number): string {
  switch (status) {
    case OrderStatus.PENDING:
      return '待处理';
    case OrderStatus.ACCEPTED:
      return '已接单';
    case OrderStatus.IN_PROGRESS:
      return '维修中';
    case OrderStatus.COMPLETED:
      return '已完成';
    case OrderStatus.EVALUATED:
      return '已评价';
    case OrderStatus.CANCELLED:
      return '已取消';
    default:
      return '未知';
  }
}

// 状态颜色映射
export function getStatusColor(status: number): string {
  switch (status) {
    case OrderStatus.PENDING:
      return '#FF9800';
    case OrderStatus.ACCEPTED:
      return '#2196F3';
    case OrderStatus.IN_PROGRESS:
      return '#9C27B0';
    case OrderStatus.COMPLETED:
      return '#4CAF50';
    case OrderStatus.EVALUATED:
      return '#8BC34A';
    case OrderStatus.CANCELLED:
      return '#F44336';
    default:
      return '#9E9E9E';
  }
}

// 优先级名称
export function getPriorityName(priority: number): string {
  switch (priority) {
    case 1:
      return '普通';
    case 2:
      return '紧急';
    case 3:
      return '特急';
    default:
      return '普通';
  }
}

// 优先级颜色
export function getPriorityColor(priority: number): string {
  switch (priority) {
    case 1:
      return '#26de81';
    case 2:
      return '#FF9F43';
    case 3:
      return '#FF4757';
    default:
      return '#26de81';
  }
}

// 优先级图标
export function getPriorityIcon(priority: number): string {
  switch (priority) {
    case 1:
      return '🔵';
    case 2:
      return '🟡';
    case 3:
      return '🔴';
    default:
      return '🔵';
  }
}