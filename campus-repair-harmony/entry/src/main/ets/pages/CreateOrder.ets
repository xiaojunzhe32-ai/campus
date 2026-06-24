import router from '@ohos.router';
import picker from '@ohos.file.picker';
import fs from '@ohos.file.fs';
import { httpClient } from '../http/HttpClient';
import { ApiConfig } from '../http/ApiConfig';
import { StorageUtil } from '../utils/Storage';
import { Category } from '../model/Common';
import { User } from '../model/User';

interface CreateOrderRequest {
  categoryId: number;
  dormitory: string;
  roomNumber: string;
  contactPhone: string;
  title: string;
  description: string;
  priority: number;
  images: string | null;
}

@Entry
@Component
struct CreateOrder {
  @State categories: Category[] = [];
  @State selectedCategoryId: number = 0;
  @State dormitory: string = '';
  @State roomNumber: string = '';
  @State contactPhone: string = '';
  @State title: string = '';
  @State description: string = '';
  @State priority: number = 1;
  @State isLoading: boolean = false;
  @State errorMessage: string = '';
  @State user: User | null = null;
  @State imageUrls: string[] = [];
  @State isUploading: boolean = false;

  async aboutToAppear(): Promise<void> {
    const results = await Promise.all([
      StorageUtil.getUser(),
      this.loadCategories()
    ]);
    this.user = results[0];
    if (this.user?.phone) {
      this.contactPhone = this.user.phone;
    }
  }

  build() {
    Column() {
      // 顶部标题栏
      Column() {
        Row() {
          Row() {
            Text('←')
              .fontSize(22)
              .fontColor('#FFFFFF')
          }
          .width(36)
          .height(36)
          .backgroundColor('rgba(255,255,255,0.2)')
          .borderRadius(18)
          .justifyContent(FlexAlign.Center)
          .onClick(() => {
            router.back();
          })

          Text('提交报修')
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
            .fontColor('#FFFFFF')
            .margin({ left: 12 })

          Blank()
        }
        .width('100%')
        .padding({ left: 20, right: 20, top: 12, bottom: 12 })
      }
      .width('100%')
      .linearGradient({
        angle: 135,
        colors: [['#667eea', 0], ['#764ba2', 1]]
      })

      // 表单内容
      Scroll() {
        Column() {
          // 报修类型选择
          Column() {
            Row() {
              Text('🏷️')
                .fontSize(16)
              Text('报修类型')
                .fontSize(16)
                .fontWeight(FontWeight.Bold)
                .fontColor('#333333')
                .margin({ left: 8 })
            }
            .margin({ bottom: 12 })

            Row() {
              ForEach(this.categories, (category: Category) => {
                Column() {
                  Text(category.name)
                    .fontSize(14)
                    .fontColor(this.selectedCategoryId === category.id ? '#FFFFFF' : '#666666')
                }
                .height(36)
                .padding({ left: 16, right: 16 })
                .backgroundColor(this.selectedCategoryId === category.id ? '#667eea' : '#F5F7FA')
                .borderRadius(18)
                .justifyContent(FlexAlign.Center)
                .margin({ right: 8 })
                .onClick(() => {
                  this.selectedCategoryId = category.id;
                })
              })
            }
            .width('100%')
          }
          .width('100%')
          .padding(16)
          .backgroundColor('#FFFFFF')
          .borderRadius(16)
          .margin({ top: 16, left: 16, right: 16 })
          .shadow({ radius: 8, color: 'rgba(0,0,0,0.06)', offsetX: 0, offsetY: 4 })

          // 地址信息
          Column() {
            Row() {
              Text('📍')
                .fontSize(16)
              Text('报修地址')
                .fontSize(16)
                .fontWeight(FontWeight.Bold)
                .fontColor('#333333')
                .margin({ left: 8 })
            }
            .margin({ bottom: 16 })

            Row() {
              Text('宿舍楼')
                .fontSize(14)
                .fontColor('#888888')
                .width(60)
              TextInput({ placeholder: '请输入宿舍楼', text: this.dormitory })
                .layoutWeight(1)
                .height(40)
                .backgroundColor('#F5F7FA')
                .borderRadius(8)
                .padding({ left: 12, right: 12 })
                .onChange((value: string) => {
                  this.dormitory = value;
                })
            }
            .width('100%')
            .margin({ bottom: 12 })

            Row() {
              Text('房间号')
                .fontSize(14)
                .fontColor('#888888')
                .width(60)
              TextInput({ placeholder: '请输入房间号', text: this.roomNumber })
                .layoutWeight(1)
                .height(40)
                .backgroundColor('#F5F7FA')
                .borderRadius(8)
                .padding({ left: 12, right: 12 })
                .onChange((value: string) => {
                  this.roomNumber = value;
                })
            }
            .width('100%')

            if (this.user?.dormitory) {
              Row() {
                Text('💡')
                  .fontSize(12)
                Text('您的宿舍: ' + this.user.dormitory + ' ' + (this.user.roomNumber || ''))
                  .fontSize(12)
                  .fontColor('#888888')
                  .margin({ left: 4 })
              }
              .margin({ top: 8 })
            }
          }
          .width('100%')
          .padding(16)
          .backgroundColor('#FFFFFF')
          .borderRadius(16)
          .margin({ top: 12, left: 16, right: 16 })
          .shadow({ radius: 8, color: 'rgba(0,0,0,0.06)', offsetX: 0, offsetY: 4 })

          // 联系方式
          Column() {
            Row() {
              Text('📱')
                .fontSize(16)
              Text('联系方式')
                .fontSize(16)
                .fontWeight(FontWeight.Bold)
                .fontColor('#333333')
                .margin({ left: 8 })
            }
            .margin({ bottom: 12 })

            TextInput({ placeholder: '请输入联系电话', text: this.contactPhone })
              .width('100%')
              .height(44)
              .type(InputType.PhoneNumber)
              .backgroundColor('#F5F7FA')
              .borderRadius(8)
              .padding({ left: 12, right: 12 })
              .onChange((value: string) => {
                this.contactPhone = value;
              })
          }
          .width('100%')
          .padding(16)
          .backgroundColor('#FFFFFF')
          .borderRadius(16)
          .margin({ top: 12, left: 16, right: 16 })
          .shadow({ radius: 8, color: 'rgba(0,0,0,0.06)', offsetX: 0, offsetY: 4 })

          // 问题描述
          Column() {
            Row() {
              Text('📝')
                .fontSize(16)
              Text('问题描述')
                .fontSize(16)
                .fontWeight(FontWeight.Bold)
                .fontColor('#333333')
                .margin({ left: 8 })
            }
            .margin({ bottom: 12 })

            TextInput({ placeholder: '简要标题，如：灯泡损坏', text: this.title })
              .width('100%')
              .height(44)
              .backgroundColor('#F5F7FA')
              .borderRadius(8)
              .padding({ left: 12, right: 12 })
              .onChange((value: string) => {
                this.title = value;
              })

            TextArea({ placeholder: '详细描述问题情况，便于维修员准备工具...', text: this.description })
              .width('100%')
              .height(100)
              .backgroundColor('#F5F7FA')
              .borderRadius(8)
              .margin({ top: 12 })
              .onChange((value: string) => {
                this.description = value;
              })
          }
          .width('100%')
          .padding(16)
          .backgroundColor('#FFFFFF')
          .borderRadius(16)
          .margin({ top: 12, left: 16, right: 16 })
          .shadow({ radius: 8, color: 'rgba(0,0,0,0.06)', offsetX: 0, offsetY: 4 })

          // 图片上传
          Column() {
            Row() {
              Text('📷')
                .fontSize(16)
              Text('上传图片')
                .fontSize(16)
                .fontWeight(FontWeight.Bold)
                .fontColor('#333333')
                .margin({ left: 8 })
              Text('(可选，最多3张)')
                .fontSize(12)
                .fontColor('#888888')
            }
            .margin({ bottom: 12 })

            Row() {
              ForEach(this.imageUrls, (imageUrl: string) => {
                Stack() {
                  Image(imageUrl)
                    .width(80)
                    .height(80)
                    .borderRadius(12)
                  Column() {
                    Text('×')
                      .fontSize(16)
                      .fontColor('#FFFFFF')
                  }
                  .width(24)
                  .height(24)
                  .backgroundColor('#FF4757')
                  .borderRadius(12)
                  .margin({ top: 4, right: 4 })
                  .justifyContent(FlexAlign.Center)
                }
                .width(80)
                .height(80)
                .margin({ right: 8 })
              })

              if (this.imageUrls.length < 3) {
                Column() {
                  if (this.isUploading) {
                    LoadingProgress()
                      .width(24)
                      .height(24)
                      .color('#667eea')
                  } else {
                    Text('+')
                      .fontSize(28)
                      .fontColor('#667eea')
                  }
                }
                .width(80)
                .height(80)
                .backgroundColor('#F5F7FA')
                .borderRadius(12)
                .justifyContent(FlexAlign.Center)
                .border({ width: 1, color: '#667eea', style: BorderStyle.Dashed })
                .onClick(() => {
                  this.selectImage();
                })
              }
            }
          }
          .width('100%')
          .padding(16)
          .backgroundColor('#FFFFFF')
          .borderRadius(16)
          .margin({ top: 12, left: 16, right: 16 })
          .shadow({ radius: 8, color: 'rgba(0,0,0,0.06)', offsetX: 0, offsetY: 4 })

          // 紧急程度
          Column() {
            Row() {
              Text('⚡')
                .fontSize(16)
              Text('紧急程度')
                .fontSize(16)
                .fontWeight(FontWeight.Bold)
                .fontColor('#333333')
                .margin({ left: 8 })
            }
            .margin({ bottom: 12 })

            Row() {
              PriorityCard({ label: '普通', icon: '🔵', selected: this.priority === 1, color: '#26de81', onSelected: () => { this.priority = 1; } })
              PriorityCard({ label: '紧急', icon: '🟡', selected: this.priority === 2, color: '#FF9F43', onSelected: () => { this.priority = 2; } })
              PriorityCard({ label: '特急', icon: '🔴', selected: this.priority === 3, color: '#FF4757', onSelected: () => { this.priority = 3; } })
            }
            .width('100%')
            .justifyContent(FlexAlign.SpaceBetween)
          }
          .width('100%')
          .padding(16)
          .backgroundColor('#FFFFFF')
          .borderRadius(16)
          .margin({ top: 12, left: 16, right: 16 })
          .shadow({ radius: 8, color: 'rgba(0,0,0,0.06)', offsetX: 0, offsetY: 4 })

          // 错误提示
          if (this.errorMessage) {
            Row() {
              Text('⚠️')
                .fontSize(14)
                .fontColor('#FF4757')
              Text(this.errorMessage)
                .fontSize(14)
                .fontColor('#FF4757')
                .margin({ left: 4 })
            }
            .width('92%')
            .padding(12)
            .backgroundColor('#FFF5F5')
            .borderRadius(8)
            .margin({ top: 12 })
          }

          // 提交按钮
          Button('提交报修申请')
            .width('92%')
            .height(48)
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .fontColor('#FFFFFF')
            .backgroundColor('#667eea')
            .borderRadius(24)
            .margin({ top: 24, bottom: 24 })
            .enabled(!this.isLoading)
            .onClick(() => {
              this.handleSubmit();
            })
        }
        .width('100%')
      }
      .width('100%')
      .layoutWeight(1)
      .scrollBar(BarState.Auto)
      .backgroundColor('#F8F9FC')
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F8F9FC')
  }

  async loadCategories(): Promise<void> {
    try {
      const response = await httpClient.get<Category[]>(ApiConfig.ADMIN_CATEGORIES);
      if (response.code === 200 && response.data) {
        this.categories = response.data;
        if (this.categories.length > 0) {
          this.selectedCategoryId = this.categories[0].id;
        }
      }
    } catch (error) {
      console.error('加载分类失败:', error);
    }
  }

  async selectImage(): Promise<void> {
    try {
      const photoSelectOptions = new picker.PhotoSelectOptions();
      photoSelectOptions.MIMEType = picker.PhotoViewMIMETypes.IMAGE_TYPE;
      photoSelectOptions.maxSelectNumber = 3 - this.imageUrls.length;

      const photoViewPicker = new picker.PhotoViewPicker();
      const photoSelectResult = await photoViewPicker.select(photoSelectOptions);

      console.info('选择图片结果: ' + JSON.stringify(photoSelectResult));

      if (photoSelectResult.photoUris && photoSelectResult.photoUris.length > 0) {
        this.isUploading = true;
        this.errorMessage = '';

        try {
          for (const uri of photoSelectResult.photoUris) {
            console.info('原始图片URI: ' + uri);
            // 将picker返回的URI转为可用的文件路径
            const filePath = this.resolveFilePath(uri);
            console.info('转换后文件路径: ' + filePath);
            const url = await this.uploadSingleImage(filePath);
            if (url) {
              this.imageUrls = [...this.imageUrls, url];
            }
          }
        } finally {
          this.isUploading = false;
        }
      }
    } catch (error) {
      console.error('选择图片失败: ' + JSON.stringify(error));
      this.errorMessage = '选择图片失败: ' + (error as Error).message;
    }
  }

  /**
   * 将picker返回的URI转换为文件路径
   * picker返回格式: file://media/Photo/xxx
   * fs.openSync 需要直接使用这种URI格式
   */
  private resolveFilePath(uri: string): string {
    // HarmonyOS fs模块可以直接处理 file://media/ 格式的URI
    // 不需要做任何转换
    return uri;
  }

  async uploadSingleImage(filePath: string): Promise<string | null> {
    try {
      console.info('开始上传图片: ' + filePath);
      const response = await httpClient.uploadFile(ApiConfig.FILE_UPLOAD, filePath);
      console.info('上传响应: code=' + response.code + ', message=' + response.message + ', data=' + response.data);

      if (response.code === 200 && response.data) {
        return response.data;
      } else {
        this.errorMessage = response.message || '上传图片失败';
        return null;
      }
    } catch (error) {
      console.error('上传图片异常: ' + JSON.stringify(error));
      this.errorMessage = '上传图片失败: ' + (error as Error).message;
      return null;
    }
  }

  async handleSubmit(): Promise<void> {
    if (!this.selectedCategoryId) {
      this.errorMessage = '请选择报修类型';
      return;
    }
    if (!this.dormitory) {
      this.errorMessage = '请输入宿舍楼';
      return;
    }
    if (!this.roomNumber) {
      this.errorMessage = '请输入房间号';
      return;
    }
    if (!this.contactPhone) {
      this.errorMessage = '请输入联系电话';
      return;
    }
    if (!this.title) {
      this.errorMessage = '请输入报修标题';
      return;
    }

    this.isLoading = true;
    this.errorMessage = '';

    try {
      const requestData: CreateOrderRequest = {
        categoryId: this.selectedCategoryId,
        dormitory: this.dormitory,
        roomNumber: this.roomNumber,
        contactPhone: this.contactPhone,
        title: this.title,
        description: this.description,
        priority: this.priority,
        images: this.imageUrls.length > 0 ? JSON.stringify(this.imageUrls) : null
      };
      const response = await httpClient.post<void>(ApiConfig.ORDER_CREATE, requestData);

      if (response.code === 200) {
        router.back();
      } else {
        this.errorMessage = response.message || '提交失败';
      }
    } catch (error) {
      this.errorMessage = '网络连接失败';
    } finally {
      this.isLoading = false;
    }
  }
}

// 紧急程度卡片
@Component
struct PriorityCard {
  @Prop label: string = '';
  @Prop icon: string = '';
  @Prop selected: boolean = false;
  @Prop color: string = '#26de81';
  onSelected: () => void = () => {};

  build() {
    Column() {
      Text(this.icon)
        .fontSize(24)
      Text(this.label)
        .fontSize(14)
        .fontColor(this.selected ? '#FFFFFF' : '#666666')
        .margin({ top: 4 })
    }
    .width('30%')
    .height(70)
    .backgroundColor(this.selected ? this.color : '#F5F7FA')
    .borderRadius(12)
    .justifyContent(FlexAlign.Center)
    .border({ width: this.selected ? 0 : 1, color: '#EEEEEE' })
    .onClick(() => {
      this.onSelected();
    })
  }
}