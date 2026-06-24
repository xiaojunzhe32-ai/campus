import router from '@ohos.router';
import { httpClient } from '../http/HttpClient';
import { ApiConfig } from '../http/ApiConfig';
import { RepairOrder, OrderStatus, getStatusName, getStatusColor, getPriorityName } from '../model/Order';
import { AiChatResponse, ChatMessage } from '../model/Ai';

interface OrderDetailResponse {
  order: RepairOrder;
}

interface EvaluateRequest {
  rating: number;
  feedback: string;
}

@Entry
@Component
struct OrderDetail {
  @State orderId: number = 0;
  @State order: RepairOrder | null = null;
  @State isLoading: boolean = true;
  @State showEvaluate: boolean = false;
  @State showCancelConfirm: boolean = false;
  @State rating: number = 5;
  @State feedback: string = '';
  @State errorMessage: string = '';

  aboutToAppear(): void {
    const params = router.getParams() as Record<string, number>;
    if (params && params.orderId) {
      this.orderId = params.orderId;
      this.loadOrderDetail();
    }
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

        Text('工单详情')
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
      } else if (this.order) {
        // 工单详情
        Scroll() {
          Column() {
            // 状态和标题
            Row() {
              Text(this.order.title)
                .fontSize(18)
                .fontWeight(FontWeight.Bold)

              Text(getStatusName(this.order.status))
                .fontSize(14)
                .fontColor('#FFFFFF')
                .backgroundColor(getStatusColor(this.order.status))
                .padding({ left: 12, right: 12, top: 6, bottom: 6 })
                .borderRadius(6)
            }
            .width('100%')
            .justifyContent(FlexAlign.SpaceBetween)
            .padding(16)

            // 基本信息
            Column() {
              DetailItem({ label: '报修类型', value: this.order.categoryName })
              DetailItem({ label: '宿舍位置', value: `${this.order.dormitory} ${this.order.roomNumber}` })
              DetailItem({ label: '联系电话', value: this.order.contactPhone })
              DetailItem({ label: '紧急程度', value: getPriorityName(this.order.priority) })
              DetailItem({ label: '提交时间', value: this.order.createTime })

              if (this.order.staffName) {
                DetailItem({ label: '维修员', value: this.order.staffName })
              }
              if (this.order.completeTime) {
                DetailItem({ label: '完成时间', value: this.order.completeTime })
              }
            }
            .width('100%')
            .padding(16)

            // 详细描述
            Column() {
              Text('问题描述')
                .fontSize(14)
                .fontColor('#666666')
                .margin({ bottom: 8 })

              Text(this.order.description || '暂无描述')
                .fontSize(14)
                .lineHeight(22)
            }
            .width('100%')
            .padding(16)

            // 维修结果
            if (this.order.status >= OrderStatus.COMPLETED && this.order.repairResult) {
              Column() {
                Text('维修结果')
                  .fontSize(14)
                  .fontColor('#666666')
                  .margin({ bottom: 8 })

                Text(this.order.repairResult)
                  .fontSize(14)
                  .lineHeight(22)
              }
              .width('100%')
              .padding(16)
            }

            // 评价显示
            if (this.order.status === OrderStatus.EVALUATED && this.order.rating) {
              Column() {
                Text('用户评价')
                  .fontSize(14)
                  .fontColor('#666666')
                  .margin({ bottom: 8 })

                Row() {
                  Text(`评分：${this.order.rating}星`)
                    .fontSize(14)

                  ForEach([1, 2, 3, 4, 5], (star: number) => {
                    Text(star <= (this.order?.rating ?? 0) ? '★' : '☆')
                      .fontSize(18)
                      .fontColor(star <= (this.order?.rating ?? 0) ? '#FF9800' : '#9E9E9E')
                  })
                }

                if (this.order.feedback) {
                  Text(`反馈：${this.order.feedback}`)
                    .fontSize(14)
                    .margin({ top: 8 })
                }
              }
              .width('100%')
              .padding(16)
            }

            // 评价按钮
            if (this.order.status === OrderStatus.COMPLETED) {
              if (this.showEvaluate) {
                // 评价表单
                Column() {
                  Text('请评价本次服务')
                    .fontSize(16)
                    .margin({ bottom: 16 })

                  Row() {
                    ForEach([1, 2, 3, 4, 5], (star: number) => {
                      Text(star <= this.rating ? '★' : '☆')
                        .fontSize(32)
                        .fontColor(star <= this.rating ? '#FF9800' : '#9E9E9E')
                        .onClick(() => {
                          this.rating = star;
                        })
                    })
                  }
                  .justifyContent(FlexAlign.Center)

                  TextArea({ placeholder: '请输入反馈意见', text: this.feedback })
                    .width('100%')
                    .height(80)
                    .margin({ top: 16 })
                    .onChange((value: string) => {
                      this.feedback = value;
                    })

                  Row() {
                    Button('取消')
                      .backgroundColor('#E0E0E0')
                      .onClick(() => {
                        this.showEvaluate = false;
                      })

                    Button('提交评价')
                      .backgroundColor('#1976D2')
                      .onClick(() => {
                        this.submitEvaluate();
                      })
                  }
                  .justifyContent(FlexAlign.SpaceAround)
                }
                .width('100%')
                .padding(16)
                .backgroundColor('#F5F5F5')
              } else {
                Button('评价服务')
                  .width('80%')
                  .height(45)
                  .backgroundColor('#1976D2')
                  .onClick(() => {
                    this.showEvaluate = true;
                  })
              }
            }

            // 取消工单按钮 (待处理或已接单状态可取消)
            if (this.order.status === OrderStatus.PENDING || this.order.status === OrderStatus.ACCEPTED) {
              if (this.showCancelConfirm) {
                Column() {
                  Text('确认取消工单？')
                    .fontSize(16)
                    .fontWeight(FontWeight.Bold)
                    .margin({ bottom: 12 })

                  Text('取消后将无法恢复，维修员会收到通知')
                    .fontSize(14)
                    .fontColor('#666666')
                    .margin({ bottom: 16 })

                  if (this.errorMessage) {
                    Text(this.errorMessage)
                      .fontSize(14)
                      .fontColor('#F44336')
                      .margin({ bottom: 12 })
                  }

                  Row() {
                    Button('返回')
                      .backgroundColor('#E0E0E0')
                      .onClick(() => {
                        this.showCancelConfirm = false;
                        this.errorMessage = '';
                      })

                    Button('确认取消')
                      .backgroundColor('#F44336')
                      .onClick(() => {
                        this.cancelOrder();
                      })
                  }
                  .justifyContent(FlexAlign.SpaceAround)
                }
                .width('100%')
                .padding(16)
                .backgroundColor('#FFF3E0')
                .borderRadius(8)
              } else {
                Button('取消工单')
                  .width('80%')
                  .height(45)
                  .backgroundColor('#F44336')
                  .margin({ top: 12 })
                  .onClick(() => {
                    this.showCancelConfirm = true;
                  })
              }
            }
          }
          .width('100%')
        }
        .width('100%')
        .height('100%')
        .scrollBar(BarState.Auto)
      } else {
        Text('加载失败')
          .fontSize(16)
          .fontColor('#F44336')
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#FAFAFA')
  }

  async loadOrderDetail(): Promise<void> {
    this.isLoading = true;
    try {
      const response = await httpClient.get<OrderDetailResponse>(`${ApiConfig.ORDER_DETAIL}/${this.orderId}`);
      if (response.code === 200 && response.data) {
        this.order = response.data.order;
      }
    } catch (error) {
      console.error('加载详情失败:', error);
    } finally {
      this.isLoading = false;
    }
  }

  async submitEvaluate(): Promise<void> {
    try {
      const requestData: EvaluateRequest = {
        rating: this.rating,
        feedback: this.feedback
      };
      const response = await httpClient.post<void>(`${ApiConfig.ORDER_EVALUATE}/${this.orderId}`, requestData);

      if (response.code === 200) {
        this.showEvaluate = false;
        this.loadOrderDetail();
      }
    } catch (error) {
      console.error('提交评价失败:', error);
    }
  }

  async cancelOrder(): Promise<void> {
    try {
      const response = await httpClient.put<void>(`${ApiConfig.ORDER_CANCEL}/${this.orderId}`);

      if (response.code === 200) {
        this.showCancelConfirm = false;
        router.back();
      } else {
        this.errorMessage = response.message || '取消失败';
      }
    } catch (error) {
      this.errorMessage = '网络连接失败';
      console.error('取消工单失败:', error);
    }
  }
}

// 详情项组件
@Component
struct DetailItem {
  @Prop label: string = '';
  @Prop value: string = '';

  build() {
    Row() {
      Text(this.label)
        .fontSize(14)
        .fontColor('#666666')
        .width(80)

      Text(this.value)
        .fontSize(14)
    }
    .width('100%')
    .margin({ bottom: 8 })
  }
}