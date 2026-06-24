import router from '@ohos.router';
import { httpClient } from '../http/HttpClient';
import { ApiConfig } from '../http/ApiConfig';
import { RepairOrder, OrderStatus, getStatusName, getStatusColor } from '../model/Order';
import { PageData } from '../model/Common';

interface OrderListParams {
  pageNum: number;
  pageSize: number;
  status?: number;
}

interface OrderListParamsRecord extends Record<string, string | number> {
  pageNum: number;
  pageSize: number;
  status: number;
}

@Entry
@Component
struct OrderList {
  @State orders: RepairOrder[] = [];
  @State currentPage: number = 1;
  @State pageSize: number = 10;
  @State total: number = 0;
  @State isLoading: boolean = true;
  @State selectedStatus: number = -1; // -1表示全部

  aboutToAppear(): void {
    this.loadOrders();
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

        Text('我的报修')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .margin({ left: 16 })
      }
      .width('100%')
      .height(50)
      .padding({ left: 16, right: 16 })
      .backgroundColor('#1976D2')

      // 状态筛选
      Row() {
        FilterButton({ title: '全部', selected: this.selectedStatus === -1, onButtonClick: () => {
          this.selectedStatus = -1;
          this.currentPage = 1;
          this.loadOrders();
        } })

        FilterButton({ title: '待处理', selected: this.selectedStatus === OrderStatus.PENDING, onButtonClick: () => {
          this.selectedStatus = OrderStatus.PENDING;
          this.currentPage = 1;
          this.loadOrders();
        } })

        FilterButton({ title: '维修中', selected: this.selectedStatus === OrderStatus.IN_PROGRESS, onButtonClick: () => {
          this.selectedStatus = OrderStatus.IN_PROGRESS;
          this.currentPage = 1;
          this.loadOrders();
        } })

        FilterButton({ title: '已完成', selected: this.selectedStatus === OrderStatus.COMPLETED, onButtonClick: () => {
          this.selectedStatus = OrderStatus.COMPLETED;
          this.currentPage = 1;
          this.loadOrders();
        } })
      }
      .width('100%')
      .padding(8)
      .justifyContent(FlexAlign.SpaceAround)

      // 订单列表
      if (this.isLoading) {
        LoadingProgress()
          .width(50)
          .height(50)
          .color('#1976D2')
          .margin({ top: 100 })
      } else if (this.orders.length === 0) {
        Text('暂无报修记录')
          .fontSize(16)
          .fontColor('#666666')
          .margin({ top: 100 })
      } else {
        List() {
          ForEach(this.orders, (order: RepairOrder) => {
            ListItem() {
              OrderCard({ order: order, onButtonClick: () => {
                router.pushUrl({
                  url: 'pages/OrderDetail',
                  params: { orderId: order.id }
                });
              } })
            }
          })
        }
        .width('100%')
        .height('100%')
        .scrollBar(BarState.Auto)
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#FAFAFA')
  }

  private convertParams(params: OrderListParams): OrderListParamsRecord {
    const result: OrderListParamsRecord = {
      pageNum: params.pageNum,
      pageSize: params.pageSize,
      status: params.status !== undefined ? params.status : -1
    };
    return result;
  }

  async loadOrders(): Promise<void> {
    this.isLoading = true;
    try {
      const params: OrderListParams = {
        pageNum: this.currentPage,
        pageSize: this.pageSize
      };
      if (this.selectedStatus >= 0) {
        params.status = this.selectedStatus;
      }

      const response = await httpClient.get<PageData<RepairOrder>>(ApiConfig.ORDER_MY_LIST, this.convertParams(params));
      if (response.code === 200 && response.data) {
        this.orders = response.data.records;
        this.total = response.data.total;
      }
    } catch (error) {
      console.error('加载订单失败:', error);
    } finally {
      this.isLoading = false;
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
      .fontSize(12)
      .height(30)
      .backgroundColor(this.selected ? '#1976D2' : '#E0E0E0')
      .fontColor(this.selected ? '#FFFFFF' : '#333333')
      .onClick(this.onButtonClick)
  }
}

// 订单卡片组件
@Component
struct OrderCard {
  @Prop order: RepairOrder;
  onButtonClick: () => void = () => {};

  build() {
    Column() {
      Row() {
        Text(this.order.title)
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
          .maxLines(1)

        Text(getStatusName(this.order.status))
          .fontSize(12)
          .fontColor('#FFFFFF')
          .backgroundColor(getStatusColor(this.order.status))
          .padding({ left: 8, right: 8, top: 4, bottom: 4 })
          .borderRadius(4)
      }
      .width('100%')
      .justifyContent(FlexAlign.SpaceBetween)

      Row() {
        Text(`${this.order.dormitory} ${this.order.roomNumber}`)
          .fontSize(14)
          .fontColor('#666666')

        Text(this.order.categoryName)
          .fontSize(12)
          .fontColor('#9E9E9E')
          .margin({ left: 8 })
      }
      .width('100%')
      .margin({ top: 8 })

      Row() {
        Text(this.order.createTime)
          .fontSize(12)
          .fontColor('#9E9E9E')

        Text('查看详情 →')
          .fontSize(12)
          .fontColor('#1976D2')
      }
      .width('100%')
      .justifyContent(FlexAlign.SpaceBetween)
      .margin({ top: 8 })
    }
    .width('100%')
    .padding(16)
    .backgroundColor('#FFFFFF')
    .borderRadius(8)
    .margin({ bottom: 12 })
    .onClick(this.onButtonClick)
    .shadow({ radius: 2, color: '#E0E0E0', offsetX: 0, offsetY: 2 })
  }
}