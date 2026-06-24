import router from '@ohos.router';
import { httpClient } from '../http/HttpClient';
import { ApiConfig } from '../http/ApiConfig';
import { RepairOrder, OrderStatus, getStatusName, getStatusColor, getPriorityName, getPriorityIcon } from '../model/Order';
import { ApiResponse } from '../model/Response';

interface AlertDialogButtonOptions {
  value: string;
  action: () => void;
}

interface OrderDetailData {
  id: number;
  orderNo: string;
  title: string;
  description: string;
  dormitory: string;
  roomNumber: string;
  contactPhone: string;
  categoryName: string;
  priority: number;
  status: number;
  createTime: string;
  completeTime: string;
  repairResult: string;
  userName: string;
  userPhone: string;
  images: string;
}

interface CompleteRequest {
  repairResult: string;
}

@Entry
@Component
struct TaskDetail {
  @State taskId: number = 0;
  @State task: OrderDetailData | null = null;
  @State isLoading: boolean = true;
  @State showConfirmDialog: boolean = false;
  @State confirmAction: string = '';
  @State showCompleteDialog: boolean = false;
  @State repairResult: string = '';
  @State errorMessage: string = '';
  @State imageList: string[] = [];
  @State showImagePreview: boolean = false;
  @State previewImageUrl: string = '';

  aboutToAppear(): void {
    const params = router.getParams() as Record<string, number>;
    if (params && params.taskId) {
      this.taskId = params.taskId;
      this.loadTaskDetail();
    }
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

        Text('任务详情')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor('#FFFFFF')
          .margin({ left: 16 })
      }
      .width('100%')
      .height(50)
      .padding({ left: 20, right: 20 })
      .backgroundColor('#1976D2')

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
      } else if (this.task) {
        Scroll() {
          Column() {
            // 工单号和状态
            Row() {
              Text('#' + (this.task.orderNo || ''))
                .fontSize(14)
                .fontColor('#888888')

              Blank()

              Text(getStatusName(this.task.status))
                .fontSize(14)
                .fontColor('#FFFFFF')
                .backgroundColor(getStatusColor(this.task.status))
                .borderRadius(6)
                .padding({ left: 12, right: 12, top: 6, bottom: 6 })
            }
            .width('92%')
            .margin({ top: 16 })

            // 标题和优先级
            Row() {
              Text(this.task.title)
                .fontSize(18)
                .fontWeight(FontWeight.Bold)
                .fontColor('#333333')
                .layoutWeight(1)

              Row() {
                Text(getPriorityIcon(this.task.priority))
                  .fontSize(16)
                Text(getPriorityName(this.task.priority))
                  .fontSize(12)
                  .fontColor(this.task.priority >= 2 ? '#FF9F43' : '#888888')
                  .margin({ left: 4 })
              }
            }
            .width('92%')
            .margin({ top: 12 })

            // 基本信息
            Column() {
              DetailItem({ icon: '📍', label: '位置', value: `${this.task.dormitory} ${this.task.roomNumber}` })
              DetailItem({ icon: '📱', label: '联系电话', value: this.task.contactPhone })
              DetailItem({ icon: '📂', label: '报修类型', value: this.task.categoryName || '未知' })
              DetailItem({ icon: '👤', label: '报修人', value: this.task.userName || '未知' })
              DetailItem({ icon: '🕐', label: '提交时间', value: this.task.createTime })

              if (this.task.completeTime) {
                DetailItem({ icon: '✅', label: '完成时间', value: this.task.completeTime })
              }
            }
            .width('92%')
            .margin({ top: 16 })
            .backgroundColor('#FFFFFF')
            .borderRadius(12)
            .padding(16)
            .shadow({ radius: 4, color: 'rgba(0,0,0,0.06)', offsetX: 0, offsetY: 2 })

            // 问题描述
            Column() {
              Text('问题描述')
                .fontSize(16)
                .fontWeight(FontWeight.Bold)
                .fontColor('#333333')
                .margin({ bottom: 8 })

              Text(this.task.description || '暂无描述')
                .fontSize(14)
                .fontColor('#666666')
                .lineHeight(22)

              // 图片展示区域 - 不使用if条件，直接渲染
              Column() {
                Text('报修图片 (' + this.imageList.length + '张)')
                  .fontSize(14)
                  .fontColor('#888888')
                  .margin({ top: 16, bottom: 8 })

                if (this.imageList.length > 0) {
                  Grid() {
                    ForEach(this.imageList, (imageUrl: string, index: number) => {
                      GridItem() {
                        Column() {
                          Image(this.getFullImageUrl(imageUrl))
                            .width(80)
                            .height(80)
                            .objectFit(ImageFit.Cover)
                            .borderRadius(8)
                            .onComplete(() => {
                              console.info('图片加载成功: ' + this.getFullImageUrl(imageUrl));
                            })
                            .onError(() => {
                              console.error('图片加载失败: ' + this.getFullImageUrl(imageUrl));
                            })
                          Text('图' + (index + 1))
                            .fontSize(10)
                            .fontColor('#888888')
                        }
                        .onClick(() => {
                          this.previewImageUrl = this.getFullImageUrl(imageUrl);
                          this.showImagePreview = true;
                        })
                      }
                    }, (imageUrl: string, index: number) => index.toString())
                  }
                  .columnsTemplate('1fr 1fr 1fr 1fr')
                  .rowsGap(8)
                  .columnsGap(8)
                  .width('100%')
                  .height(Math.ceil(this.imageList.length / 4) * 100)
                } else {
                  Text('暂无图片')
                    .fontSize(12)
                    .fontColor('#AAAAAA')
                }
              }
              .width('100%')
            }
            .width('92%')
            .margin({ top: 16 })
            .backgroundColor('#FFFFFF')
            .borderRadius(12)
            .padding(16)
            .shadow({ radius: 4, color: 'rgba(0,0,0,0.06)', offsetX: 0, offsetY: 2 })

            // 维修结果（已完成状态）
            if (this.task.status >= OrderStatus.COMPLETED && this.task.repairResult) {
              Column() {
                Text('维修结果')
                  .fontSize(16)
                  .fontWeight(FontWeight.Bold)
                  .fontColor('#333333')
                  .margin({ bottom: 8 })

                Text(this.task.repairResult)
                  .fontSize(14)
                  .fontColor('#666666')
                  .lineHeight(22)
              }
              .width('92%')
              .margin({ top: 16 })
              .backgroundColor('#FFFFFF')
              .borderRadius(12)
              .padding(16)
              .shadow({ radius: 4, color: 'rgba(0,0,0,0.06)', offsetX: 0, offsetY: 2 })
            }

            // 操作按钮
            Column() {
              if (this.task.status === OrderStatus.PENDING) {
                Button('接单处理')
                  .width('100%')
                  .height(48)
                  .fontSize(16)
                  .fontWeight(FontWeight.Bold)
                  .backgroundColor('#FF9800')
                  .fontColor('#FFFFFF')
                  .borderRadius(24)
                  .onClick(() => {
                    AlertDialog.show({
                      title: '确认接单',
                      message: '接单后请尽快前往现场处理，用户会收到通知',
                      buttons: [
                        {
                          value: '取消',
                          action: () => {}
                        },
                        {
                          value: '确认接单',
                          action: () => {
                            this.doActionDirect('accept');
                          }
                        }
                      ]
                    });
                  })
              } else if (this.task.status === OrderStatus.ACCEPTED) {
                Button('开始维修')
                  .width('100%')
                  .height(48)
                  .fontSize(16)
                  .fontWeight(FontWeight.Bold)
                  .backgroundColor('#9C27B0')
                  .fontColor('#FFFFFF')
                  .borderRadius(24)
                  .onClick(() => {
                    console.info('点击开始维修按钮: status=' + this.task?.status + ', OrderStatus.ACCEPTED=' + OrderStatus.ACCEPTED);
                    this.confirmAction = 'start';
                    // 使用AlertDialog替代bindSheet
                    AlertDialog.show({
                      title: '确认开始维修',
                      message: '开始维修后，用户会收到通知，请认真完成维修工作',
                      buttons: [
                        {
                          value: '取消',
                          action: () => {
                            console.info('取消开始维修');
                          }
                        },
                        {
                          value: '确认开始',
                          action: () => {
                            this.doActionDirect('start');
                          }
                        }
                      ]
                    });
                    console.info('showConfirmDialog=' + this.showConfirmDialog + ', confirmAction=' + this.confirmAction);
                  })
              } else if (this.task.status === OrderStatus.IN_PROGRESS) {
                Column() {
                  if (this.showCompleteDialog) {
                    // 显示完成维修输入表单
                    Column() {
                      Text('完成维修')
                        .fontSize(16)
                        .fontWeight(FontWeight.Bold)
                        .fontColor('#333333')
                        .margin({ bottom: 12 })

                      Text('请填写维修结果说明：')
                        .fontSize(14)
                        .fontColor('#666666')
                        .margin({ bottom: 8 })

                      TextArea({ placeholder: '请输入维修结果...', text: this.repairResult })
                        .width('100%')
                        .height(100)
                        .backgroundColor('#F5F7FA')
                        .borderRadius(8)
                        .placeholderColor('#AAAAAA')
                        .onChange((value: string) => {
                          this.repairResult = value;
                        })

                      if (this.errorMessage) {
                        Text(this.errorMessage)
                          .fontSize(12)
                          .fontColor('#FF4757')
                          .margin({ top: 8 })
                      }

                      Row() {
                        Button('取消')
                          .width('45%')
                          .height(40)
                          .backgroundColor('#F5F7FA')
                          .fontColor('#666666')
                          .onClick(() => {
                            this.showCompleteDialog = false;
                            this.errorMessage = '';
                          })

                        Button('确认完成')
                          .width('45%')
                          .height(40)
                          .backgroundColor('#4CAF50')
                          .fontColor('#FFFFFF')
                          .onClick(() => {
                            this.completeTask();
                          })
                      }
                      .width('100%')
                      .margin({ top: 16 })
                      .justifyContent(FlexAlign.SpaceBetween)
                    }
                    .width('100%')
                    .padding(16)
                    .backgroundColor('#FFF3E0')
                    .borderRadius(12)
                  } else {
                    Button('完成维修')
                      .width('100%')
                      .height(48)
                      .fontSize(16)
                      .fontWeight(FontWeight.Bold)
                      .backgroundColor('#4CAF50')
                      .fontColor('#FFFFFF')
                      .borderRadius(24)
                      .onClick(() => {
                        console.info('点击完成维修按钮');
                        this.repairResult = '';
                        this.errorMessage = '';
                        this.showCompleteDialog = true;
                      })
                  }
                }
                .width('100%')
              } else if (this.task.status === OrderStatus.COMPLETED) {
                Row() {
                  Text('✅')
                    .fontSize(24)
                    .fontColor('#4CAF50')
                  Text('此任务已完成')
                    .fontSize(16)
                    .fontColor('#4CAF50')
                    .fontWeight(FontWeight.Bold)
                    .margin({ left: 8 })
                }
                .width('100%')
                .justifyContent(FlexAlign.Center)
              }
            }
            .width('92%')
            .margin({ top: 24, bottom: 24 })
          }
          .width('100%')
        }
        .width('100%')
        .layoutWeight(1)
        .scrollBar(BarState.Auto)
      } else {
        Column() {
          Text('❌')
            .fontSize(48)
          Text('加载失败')
            .fontSize(16)
            .fontColor('#888888')
            .margin({ top: 12 })
          Button('返回')
            .width('60%')
            .height(40)
            .backgroundColor('#1976D2')
            .fontColor('#FFFFFF')
            .margin({ top: 24 })
            .onClick(() => {
              router.back();
            })
        }
        .width('100%')
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F8F9FC')
    .bindSheet($$this.showImagePreview, this.ImagePreviewSheet(), {
      height: SheetSize.FIT_CONTENT,
      dragBar: true,
      backgroundColor: Color.White,
      onDisappear: () => {
        this.showImagePreview = false;
      }
    })
  }

  // 获取完整图片URL
  private getFullImageUrl(relativeUrl: string): string {
    // 如果已经是完整URL则直接返回
    if (relativeUrl.startsWith('http://') || relativeUrl.startsWith('https://')) {
      console.info('图片URL已是完整: ' + relativeUrl);
      return relativeUrl;
    }
    // 拼接服务器地址（后端context-path是/api，静态资源也需要加上）
    const fullUrl = 'http://10.0.2.2:8080/api' + relativeUrl;
    console.info('图片URL拼接: ' + relativeUrl + ' -> ' + fullUrl);
    return fullUrl;
  }

  async loadTaskDetail(): Promise<void> {
    this.isLoading = true;
    try {
      console.info('加载任务详情: taskId=' + this.taskId);
      const response = await httpClient.get<OrderDetailData>(`${ApiConfig.ORDER_DETAIL}/${this.taskId}`);
      console.info('任务详情响应: code=' + response.code + ', data=' + JSON.stringify(response.data));
      console.info('images字段原始值: ' + response.data.images);
      if (response.code === 200 && response.data) {
        this.task = response.data;
        // 解析图片列表
        console.info('开始解析图片: images长度=' + (response.data.images ? response.data.images.length : 0));
        if (response.data.images && response.data.images.length > 0) {
          try {
            // images可能是JSON数组字符串，也可能是逗号分隔的字符串
            console.info('images内容: ' + response.data.images.substring(0, Math.min(100, response.data.images.length)));
            if (response.data.images.startsWith('[')) {
              this.imageList = JSON.parse(response.data.images);
              console.info('JSON解析成功: imageList=' + JSON.stringify(this.imageList));
            } else {
              this.imageList = response.data.images.split(',').filter((url: string) => url.trim().length > 0);
              console.info('逗号分隔解析成功: imageList=' + JSON.stringify(this.imageList));
            }
          } catch (e) {
            // 如果解析失败，尝试按逗号分隔
            console.error('解析图片失败: ' + JSON.stringify(e));
            this.imageList = response.data.images.split(',').filter((url: string) => url.trim().length > 0);
          }
        } else {
          this.imageList = [];
          console.info('images为空或不存在');
        }
        console.info('图片列表解析完成: ' + this.imageList.length + ' 张, 内容=' + JSON.stringify(this.imageList));
      }
    } catch (error) {
      console.error('加载详情失败:', error);
    } finally {
      this.isLoading = false;
    }
  }

  async doAction(): Promise<void> {
    this.showConfirmDialog = false;
    try {
      let response: ApiResponse<void> | null = null;
      if (this.confirmAction === 'accept') {
        response = await httpClient.post<void>(`${ApiConfig.TASK_ACCEPT}/${this.taskId}`);
      } else if (this.confirmAction === 'start') {
        response = await httpClient.post<void>(`${ApiConfig.TASK_START}/${this.taskId}`);
      }

      if (response && response.code === 200) {
        await this.loadTaskDetail();
      } else {
        console.error('操作失败: ' + (response?.message || '未知错误'));
      }
    } catch (error) {
      console.error('操作异常:', error);
    }
  }

  async doActionDirect(action: string): Promise<void> {
    try {
      console.info('执行操作: action=' + action + ', taskId=' + this.taskId);
      let response: ApiResponse<void> | null = null;
      if (action === 'accept') {
        response = await httpClient.post<void>(`${ApiConfig.TASK_ACCEPT}/${this.taskId}`);
      } else if (action === 'start') {
        response = await httpClient.post<void>(`${ApiConfig.TASK_START}/${this.taskId}`);
      }

      console.info('操作响应: code=' + (response?.code || 0) + ', message=' + (response?.message || ''));
      if (response && response.code === 200) {
        await this.loadTaskDetail();
      } else {
        console.error('操作失败: ' + (response?.message || '未知错误'));
      }
    } catch (error) {
      console.error('操作异常:', error);
    }
  }

  async completeTask(): Promise<void> {
    if (!this.repairResult || this.repairResult.trim().length === 0) {
      this.errorMessage = '请填写维修结果';
      return;
    }

    try {
      const request: CompleteRequest = {
        repairResult: this.repairResult
      };
      console.info('完成任务: taskId=' + this.taskId + ', repairResult=' + this.repairResult);
      const response = await httpClient.post<void>(`${ApiConfig.TASK_COMPLETE}/${this.taskId}`, request);
      console.info('完成响应: code=' + response.code + ', message=' + response.message);
      if (response.code === 200) {
        this.showCompleteDialog = false;
        await this.loadTaskDetail();
      } else {
        this.errorMessage = response.message || '完成失败';
      }
    } catch (error) {
      console.error('完成任务异常:', error);
      this.errorMessage = '网络错误';
    }
  }

  @Builder
  ConfirmDialogSheet() {
    Column() {
      Text(this.confirmAction === 'accept' ? '确认接单' : '确认开始维修')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .margin({ bottom: 16 })

      Text(this.confirmAction === 'accept' ?
        '接单后请尽快前往现场处理，用户会收到通知' :
        '开始维修后，用户会收到通知，请认真完成维修工作')
        .fontSize(14)
        .fontColor('#666666')
        .textAlign(TextAlign.Center)
        .margin({ bottom: 24 })

      Row() {
        Button('取消')
          .width('40%')
          .height(40)
          .backgroundColor('#F5F7FA')
          .fontColor('#666666')
          .onClick(() => {
            this.showConfirmDialog = false;
          })

        Button(this.confirmAction === 'accept' ? '确认接单' : '确认开始')
          .width('40%')
          .height(40)
          .backgroundColor(this.confirmAction === 'accept' ? '#FF9800' : '#9C27B0')
          .fontColor('#FFFFFF')
          .onClick(() => {
            this.doAction();
          })
      }
      .width('90%')
      .justifyContent(FlexAlign.SpaceBetween)
    }
    .width('100%')
    .padding(16)
    .backgroundColor('#FFFFFF')
  }

  @Builder
  CompleteDialogSheet() {
    Column() {
      Text('完成维修确认')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .margin({ bottom: 16 })

      Text('请填写维修结果说明：')
        .fontSize(14)
        .fontColor('#666666')
        .margin({ bottom: 12 })

      TextArea({ placeholder: '请输入维修结果...', text: this.repairResult })
        .width('90%')
        .height(120)
        .backgroundColor('#F5F7FA')
        .borderRadius(8)
        .placeholderColor('#AAAAAA')
        .onChange((value: string) => {
          this.repairResult = value;
        })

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
            this.showCompleteDialog = false;
          })

        Button('确认完成')
          .width('40%')
          .height(40)
          .backgroundColor('#4CAF50')
          .fontColor('#FFFFFF')
          .onClick(() => {
            this.completeTask();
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

  @Builder
  ImagePreviewSheet() {
    Column() {
      Text('图片预览')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .margin({ bottom: 16 })

      Image(this.previewImageUrl)
        .width('90%')
        .height(300)
        .objectFit(ImageFit.Contain)
        .borderRadius(8)

      Button('关闭')
        .width('60%')
        .height(40)
        .backgroundColor('#F5F7FA')
        .fontColor('#666666')
        .margin({ top: 16 })
        .onClick(() => {
          this.showImagePreview = false;
        })
    }
    .width('100%')
    .padding(16)
    .backgroundColor('#FFFFFF')
  }
}

// 详情项组件
@Component
struct DetailItem {
  @Prop icon: string = '';
  @Prop label: string = '';
  @Prop value: string = '';

  build() {
    Row() {
      Text(this.icon)
        .fontSize(18)
        .width(30)

      Text(this.label)
        .fontSize(14)
        .fontColor('#888888')
        .width(70)

      Text(this.value)
        .fontSize(14)
        .fontColor('#333333')
        .layoutWeight(1)
    }
    .width('100%')
    .margin({ bottom: 12 })
  }
}