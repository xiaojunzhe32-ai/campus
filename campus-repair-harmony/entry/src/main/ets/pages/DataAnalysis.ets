import router from '@ohos.router';
import { httpClient } from '../http/HttpClient';
import { ApiConfig } from '../http/ApiConfig';
import { Category } from '../model/Common';

interface CategoryStat {
  name: string;
  count: number;
}

interface LocationStat {
  dormitory: string;
  count: number;
}

@Entry
@Component
struct DataAnalysis {
  @State isLoading: boolean = true;
  @State categoryStats: CategoryStat[] = [];
  @State locationStats: LocationStat[] = [];
  @State categories: Category[] = [];

  async aboutToAppear(): Promise<void> {
    await Promise.all([
      this.loadCategoryStats(),
      this.loadLocationStats(),
      this.loadCategories()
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

        Text('数据统计')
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
        Scroll() {
          Column() {
            // 分类统计
            Column() {
              Row() {
                Text('📊')
                  .fontSize(18)
                Text('报修类型统计')
                  .fontSize(18)
                  .fontWeight(FontWeight.Bold)
                  .fontColor('#333333')
                  .margin({ left: 8 })
              }
              .margin({ bottom: 16 })

              if (this.categoryStats.length === 0) {
                Text('暂无数据')
                  .fontSize(14)
                  .fontColor('#888888')
              } else {
                ForEach(this.categoryStats, (stat: CategoryStat) => {
                  Row() {
                    Text(stat.name)
                      .fontSize(14)
                      .fontColor('#333333')
                      .layoutWeight(1)

                    Row() {
                      // 进度条
                      Row() {
                        Row()
                          .width(this.getProgressWidth(stat.count, this.getMaxCategoryCount()))
                          .height(16)
                          .backgroundColor('#667eea')
                          .borderRadius(4)
                      }
                      .width(100)
                      .height(16)
                      .backgroundColor('#F5F5F5')
                      .borderRadius(4)

                      Text(stat.count.toString())
                        .fontSize(14)
                        .fontWeight(FontWeight.Bold)
                        .fontColor('#667eea')
                        .margin({ left: 8 })
                    }
                  }
                  .width('100%')
                  .margin({ bottom: 12 })
                }, (stat: CategoryStat) => stat.name)
              }
            }
            .width('92%')
            .padding(16)
            .backgroundColor('#FFFFFF')
            .borderRadius(16)
            .margin({ top: 16 })
            .shadow({ radius: 8, color: 'rgba(0,0,0,0.06)', offsetX: 0, offsetY: 4 })

            // 位置统计
            Column() {
              Row() {
                Text('📍')
                  .fontSize(18)
                Text('报修位置统计')
                  .fontSize(18)
                  .fontWeight(FontWeight.Bold)
                  .fontColor('#333333')
                  .margin({ left: 8 })
              }
              .margin({ bottom: 16 })

              if (this.locationStats.length === 0) {
                Text('暂无数据')
                  .fontSize(14)
                  .fontColor('#888888')
              } else {
                ForEach(this.locationStats, (stat: LocationStat) => {
                  Row() {
                    Text(stat.dormitory)
                      .fontSize(14)
                      .fontColor('#333333')
                      .layoutWeight(1)

                    Row() {
                      Row() {
                        Row()
                          .width(this.getProgressWidth(stat.count, this.getMaxLocationCount()))
                          .height(16)
                          .backgroundColor('#764ba2')
                          .borderRadius(4)
                      }
                      .width(100)
                      .height(16)
                      .backgroundColor('#F5F5F5')
                      .borderRadius(4)

                      Text(stat.count.toString())
                        .fontSize(14)
                        .fontWeight(FontWeight.Bold)
                        .fontColor('#764ba2')
                        .margin({ left: 8 })
                    }
                  }
                  .width('100%')
                  .margin({ bottom: 12 })
                }, (stat: LocationStat) => stat.dormitory)
              }
            }
            .width('92%')
            .padding(16)
            .backgroundColor('#FFFFFF')
            .borderRadius(16)
            .margin({ top: 12 })
            .shadow({ radius: 8, color: 'rgba(0,0,0,0.06)', offsetX: 0, offsetY: 4 })

            // 分类列表
            Column() {
              Row() {
                Text('📁')
                  .fontSize(18)
                Text('报修类型列表')
                  .fontSize(18)
                  .fontWeight(FontWeight.Bold)
                  .fontColor('#333333')
                  .margin({ left: 8 })
              }
              .margin({ bottom: 16 })

              if (this.categories.length === 0) {
                Text('暂无分类')
                  .fontSize(14)
                  .fontColor('#888888')
              } else {
                ForEach(this.categories, (category: Category) => {
                  Row() {
                    Text(category.name)
                      .fontSize(14)
                      .fontColor('#333333')
                      .layoutWeight(1)

                    Text('ID: ' + category.id)
                      .fontSize(12)
                      .fontColor('#888888')
                  }
                  .width('100%')
                  .padding(12)
                  .backgroundColor('#F8F9FC')
                  .borderRadius(8)
                  .margin({ bottom: 8 })
                }, (category: Category) => category.id.toString())
              }
            }
            .width('92%')
            .padding(16)
            .backgroundColor('#FFFFFF')
            .borderRadius(16)
            .margin({ top: 12, bottom: 24 })
            .shadow({ radius: 8, color: 'rgba(0,0,0,0.06)', offsetX: 0, offsetY: 4 })
          }
          .width('100%')
        }
        .width('100%')
        .layoutWeight(1)
        .scrollBar(BarState.Auto)
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F8F9FC')
  }

  private getMaxCategoryCount(): number {
    let max: number = 0;
    for (let i = 0; i < this.categoryStats.length; i++) {
      if (this.categoryStats[i].count > max) {
        max = this.categoryStats[i].count;
      }
    }
    return max;
  }

  private getMaxLocationCount(): number {
    let max: number = 0;
    for (let i = 0; i < this.locationStats.length; i++) {
      if (this.locationStats[i].count > max) {
        max = this.locationStats[i].count;
      }
    }
    return max;
  }

  private getProgressWidth(count: number, max: number): number {
    if (max === 0) {
      return 0;
    }
    return Math.floor((count / max) * 100);
  }

  async loadCategoryStats(): Promise<void> {
    try {
      const response = await httpClient.get<CategoryStat[]>(ApiConfig.ADMIN_CATEGORY_STATS);
      if (response.code === 200 && response.data) {
        this.categoryStats = response.data;
      }
    } catch (error) {
      console.error('加载分类统计失败:', error);
    }
  }

  async loadLocationStats(): Promise<void> {
    try {
      const response = await httpClient.get<LocationStat[]>(ApiConfig.ADMIN_LOCATION_STATS);
      if (response.code === 200 && response.data) {
        this.locationStats = response.data;
      }
    } catch (error) {
      console.error('加载位置统计失败:', error);
    }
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
}