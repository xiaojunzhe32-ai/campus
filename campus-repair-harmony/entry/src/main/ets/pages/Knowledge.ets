import router from '@ohos.router';
import { httpClient } from '../http/HttpClient';
import { ApiConfig } from '../http/ApiConfig';
import { Knowledge } from '../model/Ai';

interface KnowledgeCategoryParams {
  category: string;
}

interface KnowledgeCategoryParamsRecord extends Record<string, string | number> {
  category: string;
}

@Entry
@Component
struct KnowledgePage {
  @State categories: string[] = [];
  @State selectedCategory: string = '';
  @State knowledgeList: Knowledge[] = [];
  @State isLoading: boolean = true;

  private convertKnowledgeCategoryParams(params: KnowledgeCategoryParams): KnowledgeCategoryParamsRecord {
    const result: KnowledgeCategoryParamsRecord = {
      category: params.category || ''
    };
    return result;
  }

  async aboutToAppear(): Promise<void> {
    await this.loadCategories();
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

        Text('维修知识库')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .margin({ left: 16 })
      }
      .width('100%')
      .height(50)
      .padding({ left: 16, right: 16 })
      .backgroundColor('#1976D2')

      // 分类筛选
      if (this.categories.length > 0) {
        Scroll() {
          Row() {
            ForEach(this.categories, (category: string) => {
              Button(category)
                .fontSize(12)
                .height(30)
                .backgroundColor(this.selectedCategory === category ? '#1976D2' : '#E0E0E0')
                .fontColor(this.selectedCategory === category ? '#FFFFFF' : '#333333')
                .margin({ right: 8 })
                .onClick(() => {
                  this.selectedCategory = category;
                  this.loadKnowledgeByCategory(category);
                })
            })
          }
          .width('100%')
          .padding(8)
        }
        .scrollable(ScrollDirection.Horizontal)
        .scrollBar(BarState.Off)
      }

      // 知识库列表
      if (this.isLoading) {
        LoadingProgress()
          .width(50)
          .height(50)
          .color('#1976D2')
          .margin({ top: 100 })
      } else if (this.knowledgeList.length === 0) {
        Text('暂无知识库内容')
          .fontSize(16)
          .fontColor('#666666')
          .margin({ top: 100 })
      } else {
        List() {
          ForEach(this.knowledgeList, (item: Knowledge) => {
            ListItem() {
              Column() {
                Text(item.question)
                  .fontSize(16)
                  .fontWeight(FontWeight.Bold)
                  .margin({ bottom: 8 })

                Text(item.answer)
                  .fontSize(14)
                  .fontColor('#666666')
                  .lineHeight(20)

                Row() {
                  Text(`分类: ${item.category}`)
                    .fontSize(12)
                    .fontColor('#9E9E9E')

                  Text(`浏览: ${item.viewCount}`)
                    .fontSize(12)
                    .fontColor('#9E9E9E')
                    .margin({ left: 16 })
                }
                .width('100%')
                .margin({ top: 8 })
              }
              .width('100%')
              .padding(16)
              .backgroundColor('#FFFFFF')
              .borderRadius(8)
              .margin({ bottom: 12 })
              .shadow({ radius: 2, color: '#E0E0E0', offsetX: 0, offsetY: 2 })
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

  async loadCategories(): Promise<void> {
    try {
      const response = await httpClient.get<string[]>(ApiConfig.AI_KNOWLEDGE_CATEGORIES);
      if (response.code === 200 && response.data) {
        this.categories = response.data;
        if (this.categories.length > 0) {
          this.selectedCategory = this.categories[0];
          await this.loadKnowledgeByCategory(this.selectedCategory);
        }
      }
    } catch (error) {
      console.error('加载分类失败:', error);
    } finally {
      this.isLoading = false;
    }
  }

  async loadKnowledgeByCategory(category: string): Promise<void> {
    this.isLoading = true;
    try {
      const params: KnowledgeCategoryParams = {
        category: category
      };
      const response = await httpClient.get<Knowledge[]>(ApiConfig.AI_KNOWLEDGE_CATEGORY, this.convertKnowledgeCategoryParams(params));
      if (response.code === 200 && response.data) {
        this.knowledgeList = response.data;
      }
    } catch (error) {
      console.error('加载知识库失败:', error);
    } finally {
      this.isLoading = false;
    }
  }
}