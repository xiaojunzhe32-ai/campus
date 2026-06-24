import router from '@ohos.router';
import { httpClient } from '../http/HttpClient';
import { ApiConfig } from '../http/ApiConfig';
import { StorageUtil } from '../utils/Storage';

interface Notification {
  id: number;
  title: string;
  content: string;
  type: number;
  isRead: number;
  relatedId: number;
  createTime: string;
}

@Entry
@Component
struct NotificationList {
  @State notifications: Notification[] = [];
  @State isLoading: boolean = true;
  @State errorMessage: string = '';

  async aboutToAppear(): Promise<void> {
    await this.loadNotifications();
    await this.markAllAsRead();
  }

  build() {
    Column() {
      // 标题栏
      Row() {
        Text('返回')
          .fontSize(16)
          .onClick(() => {
            router.back();
          })

        Text('通知消息')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .margin({ left: 16 })
      }
      .width('100%')
      .height(50)
      .padding({ left: 16, right: 16 })
      .backgroundColor('#1976D2')

      if (this.isLoading) {
        LoadingProgress()
          .width(50)
          .height(50)
          .color('#1976D2')
          .margin({ top: 100 })
      } else if (this.notifications.length === 0) {
        Column() {
          Text('📭')
            .fontSize(48)
            .margin({ bottom: 16 })

          Text('暂无通知消息')
            .fontSize(16)
            .fontColor('#666666')
        }
        .margin({ top: 100 })
      } else {
        Scroll() {
          Column() {
            ForEach(this.notifications, (notification: Notification) => {
              NotificationItem({ notification: notification })
            })
          }
          .width('100%')
          .padding(16)
        }
        .scrollable(ScrollDirection.Vertical)
        .scrollBar(BarState.Auto)
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#FAFAFA')
  }

  async loadNotifications(): Promise<void> {
    this.isLoading = true;
    try {
      const response = await httpClient.get<Notification[]>(ApiConfig.NOTIFICATION_MY_LIST);
      if (response.code === 200 && response.data) {
        this.notifications = response.data;
      }
    } catch (error) {
      console.error('加载通知失败:', error);
      this.errorMessage = '加载失败';
    } finally {
      this.isLoading = false;
    }
  }

  async markAllAsRead(): Promise<void> {
    try {
      await httpClient.put<void>(ApiConfig.NOTIFICATION_READ_ALL);
    } catch (error) {
      console.error('标记已读失败:', error);
    }
  }
}

// 通知项组件
@Component
struct NotificationItem {
  @Prop notification: Notification;

  getNotificationTypeIcon(): string {
    switch (this.notification.type) {
      case 1:
        return '📢'; // 系统通知
      case 2:
        return '📋'; // 工单通知
      case 3:
        return '🤖'; // AI通知
      default:
        return '🔔';
    }
  }

  build() {
    Column() {
      Row() {
        Text(this.getNotificationTypeIcon())
          .fontSize(24)
          .width(40)

        Column() {
          Text(this.notification.title)
            .fontSize(16)
            .fontWeight(FontWeight.Medium)
            .margin({ bottom: 4 })

          Text(this.notification.content)
            .fontSize(14)
            .fontColor('#666666')
            .lineHeight(20)
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)
      }
      .width('100%')
      .alignItems(VerticalAlign.Top)

      Text(this.notification.createTime)
        .fontSize(12)
        .fontColor('#9E9E9E')
        .margin({ top: 8 })
    }
    .width('100%')
    .padding(16)
    .backgroundColor(this.notification.isRead === 0 ? '#FFF3E0' : '#FFFFFF')
    .borderRadius(8)
    .margin({ bottom: 12 })
    .shadow({ radius: 2, color: '#E0E0E0', offsetX: 0, offsetY: 2 })
    .onClick(() => {
      // 根据通知类型跳转
      if (this.notification.type === 2 && this.notification.relatedId) {
        router.pushUrl({ url: 'pages/OrderDetail', params: { orderId: this.notification.relatedId } });
      }
    })
  }
}