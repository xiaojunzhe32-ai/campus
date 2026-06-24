// 应用颜色常量
export class Colors {
  // 主色调
  static readonly Primary: string = '#667eea';
  static readonly Secondary: string = '#764ba2';

  // 功能色
  static readonly Success: string = '#26de81';
  static readonly Warning: string = '#FF9F43';
  static readonly Error: string = '#FF4757';

  // 文字色
  static readonly TextPrimary: string = '#333333';
  static readonly TextSecondary: string = '#888888';
  static readonly Placeholder: string = '#AAAAAA';

  // 背景色
  static readonly Background: string = '#F8F9FC';
  static readonly CardBackground: string = '#FFFFFF';
  static readonly InputBackground: string = '#F5F7FA';

  // 渐变
  static readonly GradientPrimary: GradientColors = {
    angle: 135,
    colors: [['#667eea', 0], ['#764ba2', 1]]
  };

  // 优先级颜色
  static readonly PriorityLow: string = '#26de81';
  static readonly PriorityMedium: string = '#FF9F43';
  static readonly PriorityHigh: string = '#FF4757';
}

// 渐变颜色类型
export interface GradientColors {
  angle: number;
  colors: [string, number][];
}