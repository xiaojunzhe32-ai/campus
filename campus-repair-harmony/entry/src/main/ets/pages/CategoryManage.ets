import router from '@ohos.router';
import { httpClient } from '../http/HttpClient';
import { ApiConfig } from '../http/ApiConfig';
import { Category } from '../model/Common';

interface AddCategoryRequest {
  name: string;
}

@Entry
@Component
struct CategoryManage {
  @State categories: Category[] = [];
  @State isLoading: boolean = true;
  @State showAddDialog: boolean = false;
  @State newCategoryName: string = '';
  @State errorMessage: string = '';

  async aboutToAppear(): Promise<void> {
    await this.loadCategories();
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

        Text('分类管理')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor('#FFFFFF')
          .margin({ left: 16 })

        Blank()

        Text('+ 新增')
          .fontSize(14)
          .fontColor('#FFFFFF')
          .onClick(() => {
            this.showAddDialog = true;
            this.newCategoryName = '';
            this.errorMessage = '';
          })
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
        // 分类列表
        if (this.categories.length === 0) {
          Column() {
            Text('📁')
              .fontSize(48)
              .margin({ bottom: 16 })
            Text('暂无分类')
              .fontSize(16)
              .fontColor('#888888')
            Text('点击右上角"+ 新增"添加分类')
              .fontSize(12)
              .fontColor('#AAAAAA')
              .margin({ top: 8 })
          }
          .width('100%')
          .layoutWeight(1)
          .justifyContent(FlexAlign.Center)
        } else {
          List() {
            ForEach(this.categories, (category: Category) => {
              ListItem() {
                CategoryCard({
                  category: category,
                  onDelete: () => {
                    this.deleteCategory(category.id);
                  }
                })
              }
            }, (category: Category) => category.id.toString())
          }
          .width('92%')
          .layoutWeight(1)
          .margin({ top: 16 })
          .scrollBar(BarState.Auto)
        }
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F8F9FC')
    .bindSheet($$this.showAddDialog, this.AddCategorySheet(), { height: 300, dragBar: true })
  }

  @Builder
  AddCategorySheet() {
    Column() {
      Text('新增分类')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .margin({ bottom: 16 })

      TextInput({ placeholder: '请输入分类名称', text: this.newCategoryName })
        .width('90%')
        .height(44)
        .backgroundColor('#F5F7FA')
        .borderRadius(8)
        .onChange((value: string) => {
          this.newCategoryName = value;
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
            this.showAddDialog = false;
          })

        Button('确定')
          .width('40%')
          .height(40)
          .backgroundColor('#667eea')
          .fontColor('#FFFFFF')
          .onClick(() => {
            this.addCategory();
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

  async loadCategories(): Promise<void> {
    try {
      const response = await httpClient.get<Category[]>(ApiConfig.ADMIN_CATEGORIES);
      if (response.code === 200 && response.data) {
        this.categories = response.data;
      }
    } catch (error) {
      console.error('加载分类失败:', error);
    }
  }

  async addCategory(): Promise<void> {
    if (!this.newCategoryName.trim()) {
      this.errorMessage = '请输入分类名称';
      return;
    }

    try {
      const request: AddCategoryRequest = {
        name: this.newCategoryName.trim()
      };
      const response = await httpClient.post<void>(ApiConfig.ADMIN_CATEGORY_ADD, request);
      if (response.code === 200) {
        this.showAddDialog = false;
        await this.loadCategories();
      } else {
        this.errorMessage = response.message || '添加失败';
      }
    } catch (error) {
      this.errorMessage = '网络错误';
    }
  }

  async deleteCategory(id: number): Promise<void> {
    try {
      const response = await httpClient.delete<void>(ApiConfig.ADMIN_CATEGORY_DELETE + '/' + id);
      if (response.code === 200) {
        await this.loadCategories();
      }
    } catch (error) {
      console.error('删除分类失败:', error);
    }
  }
}

// 分类卡片组件
@Component
struct CategoryCard {
  @Prop category: Category;
  onDelete: () => void = () => {};

  build() {
    Row() {
      Column() {
        Text('📁')
          .fontSize(24)
      }
      .width(50)
      .height(50)
      .backgroundColor('#FFF3E0')
      .borderRadius(25)
      .justifyContent(FlexAlign.Center)

      Column() {
        Text(this.category.name)
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
          .fontColor('#333333')

        Text('ID: ' + this.category.id)
          .fontSize(12)
          .fontColor('#888888')
          .margin({ top: 4 })
      }
      .margin({ left: 12 })
      .layoutWeight(1)

      Button('删除')
        .fontSize(12)
        .height(32)
        .backgroundColor('#FF4757')
        .fontColor('#FFFFFF')
        .borderRadius(16)
        .onClick(() => {
          this.onDelete();
        })
    }
    .width('100%')
    .padding(16)
    .backgroundColor('#FFFFFF')
    .borderRadius(12)
    .margin({ bottom: 12 })
    .shadow({ radius: 4, color: 'rgba(0,0,0,0.06)', offsetX: 0, offsetY: 2 })
  }
}