import router from '@ohos.router';
import { httpClient } from '../http/HttpClient';
import { ApiConfig } from '../http/ApiConfig';
import { Category } from '../model/Common';
import { User, getDisplayName } from '../model/User';

interface OrderItem {
  id: number;
  orderNo: string;
  title: string;
  dormitory: string;
  roomNumber: string;
  priority: number;
  status: number;
  createTime: string;
  completeTime: string;
  categoryName: string;
  userName: string;
  userPhone: string;
  staffName: string;
}

interface PageData {
  records: OrderItem[];
  total: number;
  pages: number;
  current: number;
}

interface AssignRequest {
  staffId: number;
}

@Entry
@Component
struct OrderManage {
  @State orders: OrderItem[] = [];
  @State categories: Category[] = [];
  @State staffList: User[] = [];
  @State isLoading: boolean = true;
  @State currentPage: number = 1;
  @State totalPages: number = 1;
  @State selectedStatus: number = -1;
  @State selectedCategory: number = -1;
  @State showAssignDialog: boolean = false;
  @State selectedOrderId: number = 0;
  @State selectedStaffId: number = 0;
  @State errorMessage: string = '';
  @State statusText: string = '全部状态';
  @State categoryText: string = '全部分类';

  async aboutToAppear(): Promise<void> {
    await Promise.all([
      this.loadCategories(),
      this.loadStaffList(),
      this.loadOrders()
    ]);
    this.isLoading = false;
  }

  build() {
    Column() {
      // 顶部标题栏
      Row() {
        Text('←')
          .fontSize(22)
          .fontColor('#FFFFFF')
          .onClick(() => {
            router.back();
          })

        Text('工单管理')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor('#FFFFFF')
          .margin({ left: 16 })
      }
      .width('100%')
      .height(50)
      .padding({ left: 20, right: 20 })
      .backgroundColor('#667eea')

      if (this.isLoading) {
        Column() {
          LoadingProgress()
            .width(50)
            .height(50)
            .color('#667eea')
        }
        .width('100%')
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
      } else {
        // 筛选区域
        Row() {
          // 状态筛选
          Column() {
            Text('状态')
              .fontSize(12)
              .fontColor('#888888')
            Row() {
              Text(this.statusText)
                .fontSize(14)
                .fontColor('#333333')
              Text('▼')
                .fontSize(12)
                .fontColor('#888888')
                .margin({ left: 4 })
            }
            .width('100%')
            .height(36)
            .backgroundColor('#F5F7FA')
            .borderRadius(8)
            .padding({ left: 12, right: 12 })
            .justifyContent(FlexAlign.Center)
            .onClick(() => {
              this.showStatusPicker();
            })
          }
          .width('45%')

          // 分类筛选
          Column() {
            Text('分类')
              .fontSize(12)
              .fontColor('#888888')
            Row() {
              Text(this.categoryText)
                .fontSize(14)
                .fontColor('#333333')
              Text('▼')
                .fontSize(12)
                .fontColor('#888888')
                .margin({ left: 4 })
            }
            .width('100%')
            .height(36)
            .backgroundColor('#F5F7FA')
            .borderRadius(8)
            .padding({ left: 12, right: 12 })
            .justifyContent(FlexAlign.Center)
            .onClick(() => {
              this.showCategoryPicker();
            })
          }
          .width('45%')
        }
        .width('92%')
        .justifyContent(FlexAlign.SpaceBetween)
        .margin({ top: 16 })

        // 工单统计
        Row() {
          Text('共 ' + this.orders.length + ' 条工单')
            .fontSize(12)
            .fontColor('#888888')
        }
        .width('92%')
        .margin({ top: 8 })

        // 工单列表
        if (this.orders.length === 0) {
          Column() {
            Text('📋')
              .fontSize(48)
              .margin({ bottom: 16 })
            Text('暂无工单数据')
              .fontSize(16)
              .fontColor('#888888')
          }
          .width('100%')
          .layoutWeight(1)
          .justifyContent(FlexAlign.Center)
        } else {
          List() {
            ForEach(this.orders, (order: OrderItem) => {
              ListItem() {
                OrderManageCard({
                  order: order,
                  onAssign: () => {
                    this.selectedOrderId = order.id;
                    this.selectedStaffId = 0;
                    this.errorMessage = '';
                    this.showAssignDialog = true;
                  }
                })
              }
            }, (order: OrderItem) => order.id.toString())
          }
          .width('92%')
          .layoutWeight(1)
          .margin({ top: 8 })
          .scrollBar(BarState.Auto)
        }

        // 分页
        Row() {
          Button('上一页')
            .fontSize(12)
            .height(32)
            .backgroundColor(this.currentPage > 1 ? '#667eea' : '#CCCCCC')
            .fontColor('#FFFFFF')
            .enabled(this.currentPage > 1)
            .onClick(() => {
              if (this.currentPage > 1) {
                this.currentPage--;
                this.loadOrders();
              }
            })

          Text(`${this.currentPage}/${this.totalPages}`)
            .fontSize(14)
            .fontColor('#333333')
            .margin({ left: 16, right: 16 })

          Button('下一页')
            .fontSize(12)
            .height(32)
            .backgroundColor(this.currentPage < this.totalPages ? '#667eea' : '#CCCCCC')
            .fontColor('#FFFFFF')
            .enabled(this.currentPage < this.totalPages)
            .onClick(() => {
              if (this.currentPage < this.totalPages) {
                this.currentPage++;
                this.loadOrders();
              }
            })
        }
        .width('92%')
        .margin({ top: 12, bottom: 16 })
        .justifyContent(FlexAlign.Center)
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F8F9FC')
    .bindSheet($$this.showAssignDialog, this.AssignDialogSheet(), { height: 400, dragBar: true })
  }

  private showStatusPicker(): void {
    AlertDialog.show({
      title: '选择状态',
      message: '请选择要筛选的工单状态',
      buttons: [
        { value: '全部', action: () => { this.selectedStatus = -1; this.statusText = '全部状态'; this.currentPage = 1; this.loadOrders(); } },
        { value: '待处理', action: () => { this.selectedStatus = 0; this.statusText = '待处理'; this.currentPage = 1; this.loadOrders(); } },
        { value: '已接单', action: () => { this.selectedStatus = 1; this.statusText = '已接单'; this.currentPage = 1; this.loadOrders(); } },
        { value: '维修中', action: () => { this.selectedStatus = 2; this.statusText = '维修中'; this.currentPage = 1; this.loadOrders(); } },
        { value: '已完成', action: () => { this.selectedStatus = 3; this.statusText = '已完成'; this.currentPage = 1; this.loadOrders(); } },
        { value: '已关闭', action: () => { this.selectedStatus = 4; this.statusText = '已关闭'; this.currentPage = 1; this.loadOrders(); } }
      ]
    });
  }

  private showCategoryPicker(): void {
    const buttons: AlertDialogButtonOptions[] = [];
    buttons.push({ value: '全部', action: () => { this.selectedCategory = -1; this.categoryText = '全部分类'; this.currentPage = 1; this.loadOrders(); } });
    for (let i = 0; i < this.categories.length; i++) {
      const cat = this.categories[i];
      buttons.push({
        value: cat.name,
        action: () => {
          this.selectedCategory = i;
          this.categoryText = cat.name;
          this.currentPage = 1;
          this.loadOrders();
        }
      });
    }
    AlertDialog.show({
      title: '选择分类',
      message: '请选择要筛选的工单分类',
      buttons: buttons
    });
  }

  @Builder
  AssignDialogSheet() {
    Column() {
      Text('分配维修员')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .margin({ bottom: 16 })

      if (this.staffList.length === 0) {
        Text('暂无维修员，请先添加维修员')
          .fontSize(14)
          .fontColor('#888888')
      } else {
        List() {
          ForEach(this.staffList, (staff: User) => {
            ListItem() {
              Row() {
                Column() {
                  Text('🔧')
                    .fontSize(20)
                }
                .width(40)
                .height(40)
                .backgroundColor(this.selectedStaffId === staff.id ? '#667eea' : '#FFF3E0')
                .borderRadius(20)
                .justifyContent(FlexAlign.Center)

                Text(getDisplayName(staff))
                  .fontSize(14)
                  .fontColor('#333333')
                  .margin({ left: 12 })
                  .layoutWeight(1)

                if (this.selectedStaffId === staff.id) {
                  Text('✓')
                    .fontSize(16)
                    .fontColor('#667eea')
                }
              }
              .width('100%')
              .padding(12)
              .backgroundColor('#FFFFFF')
              .borderRadius(8)
              .onClick(() => {
                this.selectedStaffId = staff.id;
              })
            }
          }, (staff: User) => staff.id.toString())
        }
        .width('90%')
        .height(200)
        .scrollBar(BarState.Auto)
      }

      if (this.errorMessage) {
        Text(this.errorMessage)
          .fontSize(12)
          .fontColor('#FF4757')
          .margin({ top: 8 })
      }

      Row() {
        Button('取消')
          .width('40%')
          .height(40)
          .backgroundColor('#F5F7FA')
          .fontColor('#666666')
          .onClick(() => {
            this.showAssignDialog = false;
          })

        Button('确认分配')
          .width('40%')
          .height(40)
          .backgroundColor('#667eea')
          .fontColor('#FFFFFF')
          .onClick(() => {
            this.assignOrder();
          })
      }
      .width('90%')
      .margin({ top: 16 })
      .justifyContent(FlexAlign.SpaceBetween)
    }
    .width('100%')
    .padding(16)
    .backgroundColor('#FFFFFF')
  }

  async loadOrders(): Promise<void> {
    try {
      interface OrderParams {
        pageNum: number;
        pageSize: number;
        status?: number;
        categoryId?: number;
      }
      interface OrderParamsRecord extends Record<string, string | number> {
        pageNum: number;
        pageSize: number;
        status: number;
        categoryId: number;
      }

      const params: OrderParams = {
        pageNum: this.currentPage,
        pageSize: 10
      };
      if (this.selectedStatus >= 0) {
        params.status = this.selectedStatus;
      }
      if (this.selectedCategory >= 0 && this.categories[this.selectedCategory]) {
        params.categoryId = this.categories[this.selectedCategory].id;
      }

      const requestParams: OrderParamsRecord = {
        pageNum: params.pageNum,
        pageSize: params.pageSize,
        status: params.status !== undefined ? params.status : -1,
        categoryId: params.categoryId !== undefined ? params.categoryId : -1
      };

      console.info('加载工单请求: params=' + JSON.stringify(requestParams));
      const response = await httpClient.get<PageData>(ApiConfig.ADMIN_ORDERS, requestParams);
      console.info('加载工单响应: code=' + response.code + ', message=' + response.message + ', data=' + JSON.stringify(response.data));

      if (response.code === 200 && response.data) {
        this.orders = response.data.records || [];
        this.totalPages = response.data.pages || 1;
        console.info('工单列表: ' + this.orders.length + ' 条');
      } else {
        console.error('加载工单失败: ' + response.message);
        this.orders = [];
      }
    } catch (error) {
      console.error('加载工单异常: ' + JSON.stringify(error));
      this.orders = [];
    }
  }

  async loadCategories(): Promise<void> {
    try {
      const response = await httpClient.get<Category[]>(ApiConfig.ADMIN_CATEGORIES);
      console.info('加载分类响应: code=' + response.code + ', data=' + JSON.stringify(response.data));
      if (response.code === 200 && response.data) {
        this.categories = response.data;
      }
    } catch (error) {
      console.error('加载分类失败:', error);
    }
  }

  async loadStaffList(): Promise<void> {
    try {
      const response = await httpClient.get<User[]>(ApiConfig.ADMIN_STAFF);
      console.info('加载维修员响应: code=' + response.code + ', data=' + JSON.stringify(response.data));
      if (response.code === 200 && response.data) {
        this.staffList = response.data;
      }
    } catch (error) {
      console.error('加载维修员失败:', error);
    }
  }

  async assignOrder(): Promise<void> {
    if (this.selectedStaffId === 0) {
      this.errorMessage = '请选择维修员';
      return;
    }

    try {
      const request: AssignRequest = {
        staffId: this.selectedStaffId
      };
      console.info('分配工单: orderId=' + this.selectedOrderId + ', staffId=' + this.selectedStaffId);
      const response = await httpClient.put<void>(ApiConfig.ADMIN_ORDER_ASSIGN + '/' + this.selectedOrderId + '/assign', request);
      console.info('分配响应: code=' + response.code + ', message=' + response.message);
      if (response.code === 200) {
        this.showAssignDialog = false;
        this.errorMessage = '';
        // 强制刷新工单列表
        this.orders = [];
        await this.loadOrders();
      } else {
        this.errorMessage = response.message || '分配失败';
      }
    } catch (error) {
      console.error('分配工单异常: ' + JSON.stringify(error));
      this.errorMessage = '网络错误';
    }
  }
}

// 工单管理卡片
@Component
struct OrderManageCard {
  @Prop order: OrderItem;
  onAssign: () => void = () => {};

  private getStatusText(status: number): string {
    switch (status) {
      case 0: return '待处理';
      case 1: return '已接单';
      case 2: return '维修中';
      case 3: return '已完成';
      case 4: return '已关闭';
      case 5: return '已驳回';
      default: return '未知';
    }
  }

  private getStatusColor(status: number): string {
    switch (status) {
      case 0: return '#FF9F43';
      case 1: return '#667eea';
      case 2: return '#764ba2';
      case 3: return '#26de81';
      case 4: return '#888888';
      case 5: return '#FF4757';
      default: return '#888888';
    }
  }

  private getPriorityText(priority: number): string {
    switch (priority) {
      case 1: return '普通';
      case 2: return '紧急';
      case 3: return '特急';
      default: return '普通';
    }
  }

  build() {
    Column() {
      Row() {
        Text('#' + this.order.orderNo)
          .fontSize(12)
          .fontColor('#888888')

        Blank()

        Text(this.getStatusText(this.order.status))
          .fontSize(12)
          .fontColor('#FFFFFF')
          .backgroundColor(this.getStatusColor(this.order.status))
          .borderRadius(4)
          .padding({ left: 8, right: 8, top: 4, bottom: 4 })
      }
      .width('100%')

      Text(this.order.title)
        .fontSize(16)
        .fontWeight(FontWeight.Bold)
        .fontColor('#333333')
        .margin({ top: 8 })

      Row() {
        Text('📍 ' + this.order.dormitory + ' ' + this.order.roomNumber)
          .fontSize(13)
          .fontColor('#666666')
          .layoutWeight(1)

        Text('⭐ ' + this.getPriorityText(this.order.priority))
          .fontSize(13)
          .fontColor(this.order.priority >= 2 ? '#FF9F43' : '#888888')
      }
      .width('100%')
      .margin({ top: 8 })

      Row() {
        Text('分类: ' + (this.order.categoryName || '未知'))
          .fontSize(12)
          .fontColor('#888888')

        Text('用户: ' + (this.order.userName || '未知'))
          .fontSize(12)
          .fontColor('#888888')
          .margin({ left: 12 })
      }
      .width('100%')
      .margin({ top: 6 })

      Row() {
        Text('创建: ' + this.order.createTime)
          .fontSize(11)
          .fontColor('#AAAAAA')

        if (this.order.staffName) {
          Text('维修员: ' + this.order.staffName)
            .fontSize(12)
            .fontColor('#667eea')
            .margin({ left: 12 })
        }
      }
      .width('100%')
      .margin({ top: 6 })

      if (this.order.status === 0) {
        Button('分配维修员')
          .width('100%')
          .height(36)
          .fontSize(13)
          .backgroundColor('#667eea')
          .fontColor('#FFFFFF')
          .borderRadius(8)
          .margin({ top: 12 })
          .onClick(() => {
            this.onAssign();
          })
      } else if (this.order.status === 1 && this.order.staffName) {
        Row() {
          Text('已分配给: ' + this.order.staffName)
            .fontSize(12)
            .fontColor('#667eea')
        }
        .width('100%')
        .margin({ top: 8 })
      }
    }
    .width('100%')
    .padding(16)
    .backgroundColor('#FFFFFF')
    .borderRadius(12)
    .margin({ bottom: 12 })
    .shadow({ radius: 4, color: 'rgba(0,0,0,0.06)', offsetX: 0, offsetY: 2 })
  }
}