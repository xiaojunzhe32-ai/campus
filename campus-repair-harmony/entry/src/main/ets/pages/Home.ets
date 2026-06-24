import router from '@ohos.router';
import { StorageUtil } from '../utils/Storage';
import { User, UserRole, getRoleName } from '../model/User';
import { httpClient } from '../http/HttpClient';
import { ApiConfig } from '../http/ApiConfig';
import { StatsData } from '../model/Common';

// 未读数量响应
class UnreadCountResponse {
  count: number = 0;
}

@Entry
@Component
struct Home {
  @State user: User | null = null;
  @State stats: StatsData = { total: 0, pending: 0, processing: 0, completed: 0 };
  @State isLoading: boolean = true;
  @State unreadCount: number = 0;

  async aboutToAppear(): Promise<void> {
    this.user = await StorageUtil.getUser();
    if (this.user) {
      await Promise.all([
        this.loadStats(),
        this.loadUnreadCount()
      ]);
    }
    this.isLoading = false;
  }

  build() {
    Column() {
      if (this.isLoading) {
        Column() {
          LoadingProgress()
            .width(50)
            .height(50)
            .color('#764ba2')
          Text('加载中...')
            .fontSize(14)
            .fontColor('#888888')
            .margin({ top: 16 })
        }
        .width('100%')
        .height('100%')
        .justifyContent(FlexAlign.Center)
      } else if (this.user) {
        // 顶部用户信息栏
        Column() {
          Row() {
            // 用户头像和信息
            Row() {
              Column() {
                Row() {
                  Text('👋')
                    .fontSize(16)
                  Text('欢迎，' + this.user.name)
                    .fontSize(20)
                    .fontWeight(FontWeight.Bold)
                    .fontColor('#FFFFFF')
                    .margin({ left: 4 })
                }
                Text(getRoleName(this.user.role))
                  .fontSize(12)
                  .fontColor('rgba(255,255,255,0.8)')
                  .margin({ top: 4 })
              }
            }
            .layoutWeight(1)

            // 通知图标
            Row() {
              Stack() {
                Text('🔔')
                  .fontSize(22)
                  .onClick(() => {
                    router.pushUrl({ url: 'pages/NotificationList' });
                  })
                if (this.unreadCount > 0) {
                  Text(this.unreadCount.toString())
                    .fontSize(10)
                    .fontWeight(FontWeight.Bold)
                    .fontColor('#FFFFFF')
                    .backgroundColor('#FF4757')
                    .borderRadius(10)
                    .width(18)
                    .height(18)
                    .textAlign(TextAlign.Center)
                    .margin({ left: 12, top: -6 })
                }
              }
              .width(36)
              .height(36)
              .alignContent(Alignment.Center)
            }
            .backgroundColor('rgba(255,255,255,0.2)')
            .borderRadius(18)
          }
          .width('100%')
          .padding({ left: 20, right: 20, top: 16, bottom: 16 })
        }
        .width('100%')
        .linearGradient({
          angle: 135,
          colors: [['#667eea', 0], ['#764ba2', 1]]
        })
        .shadow({ radius: 10, color: 'rgba(102,126,234,0.3)', offsetX: 0, offsetY: 4 })

        // 统计卡片区域
        Column() {
          Row() {
            StatsCard({ title: '全部', value: this.stats.total, color: '#667eea', icon: '📋' })
            StatsCard({ title: '待处理', value: this.stats.pending, color: '#FF9F43', icon: '⏳' })
          }
          .width('100%')
          .justifyContent(FlexAlign.SpaceBetween)
          .margin({ bottom: 12 })

          Row() {
            StatsCard({ title: '进行中', value: this.stats.processing, color: '#764ba2', icon: '🔧' })
            StatsCard({ title: '已完成', value: this.stats.completed, color: '#26de81', icon: '✅' })
          }
          .width('100%')
          .justifyContent(FlexAlign.SpaceBetween)
        }
        .width('92%')
        .padding(16)
        .margin({ top: 16 })

        // 功能入口区域
        Column() {
          Text('快捷功能')
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .fontColor('#333333')
            .margin({ bottom: 12 })

          if (this.user.role === UserRole.STUDENT) {
            Row() {
              FunctionCard({ title: '提交报修', icon: '📝', color: '#667eea', targetPage: 'pages/CreateOrder' })
              FunctionCard({ title: '我的报修', icon: '📋', color: '#764ba2', targetPage: 'pages/OrderList' })
            }
            .width('100%')
            .justifyContent(FlexAlign.SpaceBetween)
            .margin({ bottom: 12 })

            Row() {
              FunctionCard({ title: 'AI助手', icon: '🤖', color: '#FF9F43', targetPage: 'pages/AiAssistant' })
              FunctionCard({ title: '知识库', icon: '📚', color: '#26de81', targetPage: 'pages/Knowledge' })
            }
            .width('100%')
            .justifyContent(FlexAlign.SpaceBetween)
          } else if (this.user.role === UserRole.REPAIRMAN) {
            Row() {
              FunctionCard({ title: '我的任务', icon: '🔧', color: '#667eea', targetPage: 'pages/TaskList' })
              FunctionCard({ title: 'AI助手', icon: '🤖', color: '#FF9F43', targetPage: 'pages/AiAssistant' })
            }
            .width('100%')
            .justifyContent(FlexAlign.SpaceBetween)
            .margin({ bottom: 12 })

            Row() {
              FunctionCard({ title: '知识库', icon: '📚', color: '#26de81', targetPage: 'pages/Knowledge' })
            }
            .width('100%')
            .justifyContent(FlexAlign.Start)
          } else if (this.user.role === UserRole.ADMIN) {
            Row() {
              FunctionCard({ title: '工单管理', icon: '📋', color: '#667eea', targetPage: 'pages/OrderManage' })
              FunctionCard({ title: '用户管理', icon: '👥', color: '#764ba2', targetPage: 'pages/UserManage' })
            }
            .width('100%')
            .justifyContent(FlexAlign.SpaceBetween)
            .margin({ bottom: 12 })

            Row() {
              FunctionCard({ title: '数据统计', icon: '📊', color: '#FF9F43', targetPage: 'pages/DataAnalysis' })
              FunctionCard({ title: '分类管理', icon: '📁', color: '#26de81', targetPage: 'pages/CategoryManage' })
            }
            .width('100%')
            .justifyContent(FlexAlign.SpaceBetween)
          }
        }
        .width('92%')
        .padding(16)
        .margin({ top: 8 })

        // 退出登录按钮
        Button('退出登录')
          .width('92%')
          .height(44)
          .fontSize(15)
          .fontWeight(FontWeight.Medium)
          .fontColor('#FF4757')
          .backgroundColor('#FFFFFF')
          .borderRadius(12)
          .margin({ top: 24 })
          .border({ width: 1, color: '#FFEAEA' })
          .onClick(async () => {
            await StorageUtil.clear();
            router.replaceUrl({ url: 'pages/Login' });
          })
      } else {
        Column() {
          Text('🔒')
            .fontSize(48)
            .margin({ bottom: 16 })
          Text('请先登录')
            .fontSize(18)
            .fontColor('#888888')
            .margin({ bottom: 24 })
          Button('前往登录')
            .width(160)
            .height(44)
            .fontSize(16)
            .fontColor('#FFFFFF')
            .backgroundColor('#667eea')
            .borderRadius(22)
            .onClick(() => {
              router.replaceUrl({ url: 'pages/Login' });
            })
        }
        .width('100%')
        .height('100%')
        .justifyContent(FlexAlign.Center)
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F8F9FC')
  }

  async loadStats(): Promise<void> {
    try {
      if (this.user?.role === UserRole.STUDENT) {
        const response = await httpClient.get<StatsData>(ApiConfig.ORDER_MY_STATS);
        if (response.code === 200 && response.data) {
          this.stats = response.data;
        }
      } else if (this.user?.role === UserRole.REPAIRMAN) {
        const response = await httpClient.get<StatsData>(ApiConfig.TASK_MY_STATS);
        if (response.code === 200 && response.data) {
          this.stats = response.data;
        }
      } else if (this.user?.role === UserRole.ADMIN) {
        // 管理员加载所有工单统计
        const response = await httpClient.get<StatsData>(ApiConfig.ADMIN_ORDER_STATS);
        if (response.code === 200 && response.data) {
          this.stats = response.data;
        }
      }
    } catch (error) {
      console.error('加载统计失败:', error);
    }
  }

  async loadUnreadCount(): Promise<void> {
    try {
      const response = await httpClient.get<UnreadCountResponse>(ApiConfig.NOTIFICATION_UNREAD_COUNT);
      if (response.code === 200 && response.data) {
        this.unreadCount = response.data.count;
      }
    } catch (error) {
      console.error('加载通知数失败:', error);
    }
  }
}

// 统计卡片组件
@Component
struct StatsCard {
  @Prop title: string = '';
  @Prop value: number = 0;
  @Prop color: string = '#667eea';
  @Prop icon: string = '📋';

  build() {
    Column() {
      Row() {
        Text(this.icon)
          .fontSize(20)
        Text(this.value.toString())
          .fontSize(24)
          .fontWeight(FontWeight.Bold)
          .fontColor(this.color)
          .margin({ left: 8 })
      }
      Text(this.title)
        .fontSize(12)
        .fontColor('#888888')
        .margin({ top: 8 })
    }
    .width('48%')
    .height(80)
    .backgroundColor('#FFFFFF')
    .borderRadius(16)
    .justifyContent(FlexAlign.Center)
    .shadow({ radius: 8, color: 'rgba(0,0,0,0.08)', offsetX: 0, offsetY: 4 })
    .border({ width: 1, color: '#EEEEEE' })
  }
}

// 功能卡片组件
@Component
struct FunctionCard {
  @Prop title: string = '';
  @Prop icon: string = '';
  @Prop color: string = '#667eea';
  @Prop targetPage: string = '';

  build() {
    Column() {
      Column() {
        Text(this.icon)
          .fontSize(28)
      }
      .width(56)
      .height(56)
      .backgroundColor(this.color + '20')
      .borderRadius(28)
      .justifyContent(FlexAlign.Center)

      Text(this.title)
        .fontSize(14)
        .fontWeight(FontWeight.Medium)
        .fontColor('#333333')
        .margin({ top: 12 })
    }
    .width('48%')
    .height(120)
    .backgroundColor('#FFFFFF')
    .borderRadius(16)
    .justifyContent(FlexAlign.Center)
    .shadow({ radius: 8, color: 'rgba(0,0,0,0.06)', offsetX: 0, offsetY: 4 })
    .border({ width: 1, color: '#EEEEEE' })
    .onClick(() => {
      router.pushUrl({ url: this.targetPage });
    })
  }
}