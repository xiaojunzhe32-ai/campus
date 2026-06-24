// API配置
export class ApiConfig {
  // 后端API地址 - 模拟器使用10.0.2.2，真机使用实际IP
  static readonly BASE_URL: string = 'http://10.0.2.2:8080/api';

  // API端点
  static readonly AUTH_LOGIN: string = '/auth/login';
  static readonly AUTH_REGISTER: string = '/auth/register';
  static readonly AUTH_INFO: string = '/auth/info';

  static readonly ORDER_CREATE: string = '/order/create';
  static readonly ORDER_MY_LIST: string = '/order/my-list';
  static readonly ORDER_DETAIL: string = '/order/detail';
  static readonly ORDER_CANCEL: string = '/order/cancel';
  static readonly ORDER_EVALUATE: string = '/order/evaluate';
  static readonly ORDER_DELETE: string = '/order';
  static readonly ORDER_MY_STATS: string = '/order/my-stats';

  static readonly FILE_UPLOAD: string = '/file/upload';

  static readonly TASK_MY: string = '/task/my';
  static readonly TASK_ACCEPT: string = '/task/accept';
  static readonly TASK_START: string = '/task/start';
  static readonly TASK_COMPLETE: string = '/task/complete';
  static readonly TASK_MY_STATS: string = '/task/my-stats';

  static readonly ADMIN_USERS: string = '/admin/users';
  static readonly ADMIN_CATEGORIES: string = '/admin/categories';
  static readonly ADMIN_STAFF: string = '/admin/staff';
  static readonly ADMIN_USER_STATS: string = '/admin/user-stats';
  static readonly ADMIN_CATEGORY_STATS: string = '/admin/category-stats';
  static readonly ADMIN_LOCATION_STATS: string = '/admin/location-stats';
  static readonly ADMIN_CATEGORY_ADD: string = '/admin/category/add';
  static readonly ADMIN_CATEGORY_DELETE: string = '/admin/category';
  static readonly ADMIN_ORDERS: string = '/admin/orders';
  static readonly ADMIN_ORDER_ASSIGN: string = '/admin/order';
  static readonly ADMIN_ORDER_STATS: string = '/admin/order-stats';

  static readonly AI_CHAT: string = '/ai/chat';
  static readonly AI_INTENT: string = '/ai/intent';
  static readonly AI_KNOWLEDGE_SEARCH: string = '/ai/knowledge/search';
  static readonly AI_KNOWLEDGE_CATEGORY: string = '/ai/knowledge/category';
  static readonly AI_KNOWLEDGE_CATEGORIES: string = '/ai/knowledge/categories';

  static readonly NOTIFICATION_MY_LIST: string = '/notification/my-list';
  static readonly NOTIFICATION_UNREAD_COUNT: string = '/notification/unread-count';
  static readonly NOTIFICATION_READ: string = '/notification/read';
  static readonly NOTIFICATION_READ_ALL: string = '/notification/read-all';
}