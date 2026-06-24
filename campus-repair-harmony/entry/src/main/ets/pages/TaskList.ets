import router from '@ohos.router';
import { httpClient } from '../http/HttpClient';
import { ApiConfig } from '../http/ApiConfig';
import { RepairOrder, OrderStatus, getStatusName, getStatusColor } from '../model/Order';
import { PageData } from '../model/Common';

interface TaskListParams {
  pageNum: number;
  pageSize: number;
  status?: number;
}

interface TaskListParamsRecord extends Record<string, string | number> {
  pageNum: number;
  pageSize: number;
  status: number;
}

@Entry
@Component
struct TaskList {
  @State tasks: RepairOrder[] = [];
  @State currentPage: number = 1;
  @State pageSize: number = 10;
  @State total: number = 0;
  @State isLoading: boolean = true;
  @State selectedStatus: number = -1;

  private convertParams(params: TaskListParams): TaskListParamsRecord {
    const result: TaskListParamsRecord = {
      pageNum: params.pageNum,
      pageSize: params.pageSize,
      status: params.status !== undefined ? params.status : -1
    };
    return result;
  }

  aboutToAppear(): void {
    this.loadTasks();
  }

  build() {
    Column() {
      // 标题栏
      Row() {
        Text('←')
          .fontSize(22)
          .fontColor('#FFFFFF')
          .onClick(() => {
            router.back();
          })

        Text('我的任务')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor('#FFFFFF')
          .margin({ left: 16 })
      }
      .width('100%')
      .height(50)
      .padding({ left: 20, right: 20 })
      .backgroundColor('#1976D2')

      // 状态筛选
      Row() {
        FilterButton({ title: '全部', selected: this.selectedStatus === -1, onButtonClick: () => {
          this.selectedStatus = -1;
          this.currentPage = 1;
          this.loadTasks();
        } })

        FilterButton({ title: '已接单', selected: this.selectedStatus === OrderStatus.ACCEPTED, onButtonClick: () => {
          this.selectedStatus = OrderStatus.ACCEPTED;
          this.currentPage = 1;
          this.loadTasks();
        } })

        FilterButton({ title: '维修中', selected: this.selectedStatus === OrderStatus.IN_PROGRESS, onButtonClick: () => {
          this.selectedStatus = OrderStatus.IN_PROGRESS;
          this.currentPage = 1;
          this.loadTasks();
        } })

        FilterButton({ title: '已完成', selected: this.selectedStatus === OrderStatus.COMPLETED, onButtonClick: () => {
          this.selectedStatus = OrderStatus.COMPLETED;
          this.currentPage = 1;
          this.loadTasks();
        } })
      }
      .width('92%')
      .margin({ top: 16 })
      .justifyContent(FlexAlign.SpaceAround)

      // 任务列表
      if (this.isLoading) {
        Column() {
          LoadingProgress()
            .width(50)
            .height(50)
            .color('#1976D2')
        }
        .width('100%')
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
      } else if (this.tasks.length === 0) {
        Column() {
          Text('📋')
            .fontSize(48)
            .margin({ bottom: 16 })
          Text('暂无任务数据')
            .fontSize(16)
            .fontColor('#888888')
        }
        .width('100%')
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
      } else {
        List() {
          ForEach(this.tasks, (task: RepairOrder) => {
            ListItem() {
              TaskCard({ task: task, onCardClick: () => {
                // 点击卡片跳转到详情页面
                router.pushUrl({ url: 'pages/TaskDetail', params: { taskId: task.id } });
              }, onButtonClick: () => {
                // 点击按钮直接执行操作（待处理状态）
                if (task.status === OrderStatus.PENDING) {
                  this.handleQuickAction(task, 'accept');
                } else {
                  // 其他状态跳转详情页面
                  router.pushUrl({ url: 'pages/TaskDetail', params: { taskId: task.id } });
                }
              } })
            }
          }, (task: RepairOrder) => task.id.toString())
        }
        .width('92%')
        .layoutWeight(1)
        .margin({ top: 8 })
        .scrollBar(BarState.Auto)
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F8F9FC')
  }

  async loadTasks(): Promise<void> {
    this.isLoading = true;
    try {
      const params: TaskListParams = {
        pageNum: this.currentPage,
        pageSize: this.pageSize
      };
      if (this.selectedStatus >= 0) {
        params.status = this.selectedStatus;
      }

      console.info('加载任务请求: params=' + JSON.stringify(this.convertParams(params)));
      const response = await httpClient.get<PageData<RepairOrder>>(ApiConfig.TASK_MY, this.convertParams(params));
      console.info('加载任务响应: code=' + response.code + ', records=' + (response.data?.records?.length || 0));

      if (response.code === 200 && response.data) {
        this.tasks = response.data.records || [];
        this.total = response.data.total || 0;
      } else {
        console.error('加载任务失败: ' + response.message);
        this.tasks = [];
      }
    } catch (error) {
      console.error('加载任务异常: ' + JSON.stringify(error));
      this.tasks = [];
    } finally {
      this.isLoading = false;
    }
  }

  async handleQuickAction(task: RepairOrder, action: string): Promise<void> {
    try {
      if (action === 'accept') {
        console.info('接单: taskId=' + task.id);
        const response = await httpClient.post<void>(`${ApiConfig.TASK_ACCEPT}/${task.id}`);
        console.info('接单响应: code=' + response.code);
        if (response.code === 200) {
          this.tasks = [];
          await this.loadTasks();
        }
      }
    } catch (error) {
      console.error('操作异常:', error);
    }
  }
}

// 筛选按钮组件
@Component
struct FilterButton {
  @Prop title: string = '';
  @Prop selected: boolean = false;
  onButtonClick: () => void = () => {};

  build() {
    Button(this.title)
      .fontSize(13)
      .height(32)
      .backgroundColor(this.selected ? '#1976D2' : '#FFFFFF')
      .fontColor(this.selected ? '#FFFFFF' : '#666666')
      .borderRadius(16)
      .border({ width: this.selected ? 0 : 1, color: '#EEEEEE' })
      .onClick(this.onButtonClick)
  }
}

// 任务卡片组件
@Component
struct TaskCard {
  @Prop task: RepairOrder;
  onCardClick: () => void = () => {};
  onButtonClick: () => void = () => {};

  private getActionText(): string {
    switch (this.task.status) {
      case OrderStatus.PENDING:
        return '接单';
      case OrderStatus.ACCEPTED:
        return '开始维修';
      case OrderStatus.IN_PROGRESS:
        return '完成维修';
      case OrderStatus.COMPLETED:
        return '已完成';
      default:
        return '查看详情';
    }
  }

  private getActionColor(): string {
    switch (this.task.status) {
      case OrderStatus.PENDING:
        return '#FF9800';
      case OrderStatus.ACCEPTED:
        return '#9C27B0';
      case OrderStatus.IN_PROGRESS:
        return '#4CAF50';
      case OrderStatus.COMPLETED:
        return '#26de81';
      default:
        return '#1976D2';
    }
  }

  build() {
    Column() {
      // 标题和状态
      Row() {
        Text(this.task.title)
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
          .fontColor('#333333')
          .layoutWeight(1)

        Text(getStatusName(this.task.status))
          .fontSize(12)
          .fontColor('#FFFFFF')
          .backgroundColor(getStatusColor(this.task.status))
          .borderRadius(4)
          .padding({ left: 8, right: 8, top: 4, bottom: 4 })
      }
      .width('100%')

      // 位置和联系方式
      Row() {
        Text('📍 ' + this.task.dormitory + ' ' + this.task.roomNumber)
          .fontSize(13)
          .fontColor('#666666')
          .layoutWeight(1)

        Text('📱 ' + this.task.contactPhone)
          .fontSize(12)
          .fontColor('#888888')
      }
      .width('100%')
      .margin({ top: 8 })

      // 创建时间
      Text('🕐 ' + this.task.createTime)
        .fontSize(11)
        .fontColor('#AAAAAA')
        .margin({ top: 6 })

      // 操作按钮
      Button(this.getActionText())
        .width('100%')
        .height(36)
        .fontSize(13)
        .fontWeight(FontWeight.Bold)
        .backgroundColor(this.getActionColor())
        .fontColor('#FFFFFF')
        .borderRadius(18)
        .margin({ top: 12 })
        .onClick(this.onButtonClick)
    }
    .width('100%')
    .padding(16)
    .backgroundColor('#FFFFFF')
    .borderRadius(12)
    .margin({ bottom: 12 })
    .shadow({ radius: 4, color: 'rgba(0,0,0,0.06)', offsetX: 0, offsetY: 2 })
    .onClick(this.onCardClick)  // 点击整个卡片也可以跳转详情
  }
}