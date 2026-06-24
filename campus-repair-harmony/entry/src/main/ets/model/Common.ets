// 分类模型
export interface Category {
  id: number;
  name: string;
  description: string;
  sortOrder: number;
  status: number;
}

// 分页数据模型
export interface PageData<T> {
  records: T[];
  total: number;
  size: number;
  current: number;
  pages: number;
}

// 统计数据模型
export interface StatsData {
  total: number;
  pending: number;
  processing: number;
  completed: number;
}