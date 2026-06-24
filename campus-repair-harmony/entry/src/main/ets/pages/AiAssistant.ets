import router from '@ohos.router';
import { httpClient } from '../http/HttpClient';
import { ApiConfig } from '../http/ApiConfig';
import { ChatMessage, AiChatResponse, Knowledge } from '../model/Ai';

interface ChatRequest {
  sessionId: string;
  question: string;
}

interface KnowledgeSearchParams {
  keyword: string;
}

interface KnowledgeSearchParamsRecord extends Record<string, string | number> {
  keyword: string;
}

@Entry
@Component
struct AiAssistant {
  @State messages: ChatMessage[] = [];
  @State inputText: string = '';
  @State sessionId: string = '';
  @State isLoading: boolean = false;
  @State recommendQuestions: string[] = [];
  @State showKnowledge: boolean = false;
  @State knowledgeList: Knowledge[] = [];

  private convertKnowledgeSearchParams(params: KnowledgeSearchParams): KnowledgeSearchParamsRecord {
    const result: KnowledgeSearchParamsRecord = {
      keyword: params.keyword || ''
    };
    return result;
  }

  aboutToAppear(): void {
    // 初始化会话ID
    this.sessionId = `session-${Date.now()}`;

    // 添加欢迎消息
    this.messages.push({
      id: 'welcome',
      content: '您好！我是校园报修智能助手，可以帮助您：\n\n1. 解答报修相关问题\n2. 查询工单进度\n3. 提供维修建议\n\n请问有什么可以帮助您的？',
      isUser: false,
      timestamp: Date.now()
    });

    // 设置推荐问题
    this.recommendQuestions = [
      '宿舍灯坏了怎么办？',
      '网络故障如何处理？',
      '报修流程是什么？'
    ];
  }

  build() {
    Column() {
      // 标题栏
      Row() {
        Text('返回')
          .fontSize(16)
          .fontColor('#FFFFFF')
          .onClick(() => {
            router.back();
          })

        Text('AI智能助手')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor('#FFFFFF')
          .margin({ left: 16 })

        Text('知识库')
          .fontSize(14)
          .fontColor('#FFFFFF')
          .onClick(() => {
            this.showKnowledge = true;
          })
      }
      .width('100%')
      .height(50)
      .padding({ left: 16, right: 16 })
      .backgroundColor('#1976D2')
      .justifyContent(FlexAlign.SpaceBetween)

      // 聊天消息列表 - 自动填充中间空间
      List() {
        ForEach(this.messages, (message: ChatMessage) => {
          ListItem() {
            ChatBubble({ message: message })
          }
        }, (message: ChatMessage) => message.id)
      }
      .width('100%')
      .layoutWeight(1)
      .scrollBar(BarState.Auto)
      .padding(8)

      // 推荐问题
      if (this.recommendQuestions.length > 0) {
        Column() {
          Text('推荐问题')
            .fontSize(12)
            .fontColor('#666666')
            .margin({ bottom: 8 })

          Flex({ wrap: FlexWrap.Wrap }) {
            ForEach(this.recommendQuestions.slice(0, 3), (question: string) => {
              Button(question)
                .fontSize(12)
                .height(32)
                .backgroundColor('#E3F2FD')
                .fontColor('#1976D2')
                .margin({ right: 8, bottom: 4 })
                .onClick(() => {
                  this.inputText = question;
                  this.sendMessage();
                })
            })
          }
        }
        .width('100%')
        .padding({ left: 16, right: 16, top: 8, bottom: 8 })
        .backgroundColor('#FFFFFF')
      }

      // 输入框和发送按钮 - 固定在底部
      Row() {
        TextInput({ placeholder: '输入您的问题...', text: this.inputText })
          .layoutWeight(1)
          .height(44)
          .backgroundColor('#FFFFFF')
          .borderRadius(22)
          .padding({ left: 16, right: 16 })
          .onChange((value: string) => {
            this.inputText = value;
          })

        Button('发送')
          .width(70)
          .height(44)
          .backgroundColor('#1976D2')
          .fontColor('#FFFFFF')
          .borderRadius(22)
          .margin({ left: 12 })
          .enabled(!this.isLoading && this.inputText.length > 0)
          .onClick(() => {
            this.sendMessage();
          })
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 12, bottom: 12 })
      .backgroundColor('#F5F5F5')
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#FAFAFA')
    .bindSheet($$this.showKnowledge, () => KnowledgeSheet({
      knowledgeList: this.knowledgeList,
      onClose: () => {
        this.showKnowledge = false;
      },
      onSearch: (keyword: string) => {
        this.searchKnowledge(keyword);
      }
    }), { height: '70%', dragBar: true })
  }

  async sendMessage(): Promise<void> {
    if (!this.inputText || this.isLoading) {
      return;
    }

    // 检查是否为纯数字输入（用户可能想选择选项）
    if (/^\d+$/.test(this.inputText.trim())) {
      const tipMessage: ChatMessage = {
        id: `tip-${Date.now()}`,
        content: '请直接输入您的回答内容，而不是数字编号。\n\n例如：\n• 报修类型：水电问题\n• 位置：3号楼201室\n• 问题描述：宿舍灯泡不亮',
        isUser: false,
        timestamp: Date.now()
      };
      this.messages = [...this.messages, tipMessage];
      this.inputText = '';
      return;
    }

    const userMessage: ChatMessage = {
      id: `user-${Date.now()}`,
      content: this.inputText,
      isUser: true,
      timestamp: Date.now()
    };
    this.messages = [...this.messages, userMessage];

    const question: string = this.inputText;
    this.inputText = '';
    this.isLoading = true;
    this.recommendQuestions = [];

    try {
      const requestData: ChatRequest = {
        sessionId: this.sessionId,
        question: question
      };
      console.info('AI请求发送: sessionId=' + this.sessionId + ', question=' + question);
      const response = await httpClient.post<AiChatResponse>(ApiConfig.AI_CHAT, requestData);
      console.info('AI响应收到: code=' + response.code + ', data=' + JSON.stringify(response.data));

      if (response.code === 200 && response.data) {
        console.info('AI回答内容: ' + response.data.answer);
        const aiMessage: ChatMessage = {
          id: `ai-${Date.now()}`,
          content: response.data.answer,
          isUser: false,
          timestamp: Date.now()
        };
        this.messages = [...this.messages, aiMessage];
        console.info('消息列表长度: ' + this.messages.length);
        this.sessionId = response.data.sessionId;
        this.recommendQuestions = response.data.recommendQuestions || [];
      } else {
        console.error('AI响应失败: ' + response.message);
        const errorMessage: ChatMessage = {
          id: `error-${Date.now()}`,
          content: '抱歉，网络连接出现问题，请稍后再试。',
          isUser: false,
          timestamp: Date.now()
        };
        this.messages = [...this.messages, errorMessage];
      }
    } catch (error) {
      console.error('AI请求异常: ' + JSON.stringify(error));
      const errorMessage: ChatMessage = {
        id: `error-${Date.now()}`,
        content: '抱歉，发生错误，请重试。',
        isUser: false,
        timestamp: Date.now()
      };
      this.messages = [...this.messages, errorMessage];
    } finally {
      this.isLoading = false;
    }
  }

  async searchKnowledge(keyword: string): Promise<void> {
    try {
      const params: KnowledgeSearchParams = {
        keyword: keyword
      };
      const response = await httpClient.get<Knowledge[]>(ApiConfig.AI_KNOWLEDGE_SEARCH, this.convertKnowledgeSearchParams(params));
      if (response.code === 200 && response.data) {
        this.knowledgeList = response.data;
      }
    } catch (error) {
      console.error('搜索知识库失败:', error);
    }
  }
}

// 聊天气泡组件
@Component
struct ChatBubble {
  @Prop message: ChatMessage;

  build() {
    Row() {
      if (this.message.isUser) {
        // 用户消息 - 右侧
        Column() {
          Text(this.message.content)
            .fontSize(14)
            .fontColor('#FFFFFF')
            .padding(12)
            .backgroundColor('#1976D2')
            .borderRadius(8)
        }
        .justifyContent(FlexAlign.End)
      } else {
        // AI消息 - 左侧
        Column() {
          Text('🤖 AI助手')
            .fontSize(12)
            .fontColor('#666666')
            .margin({ bottom: 4 })

          Text(this.message.content)
            .fontSize(14)
            .fontColor('#333333')
            .padding(12)
            .backgroundColor('#FFFFFF')
            .borderRadius(8)
            .lineHeight(22)
            .width('85%')
            .textAlign(TextAlign.Start)
        }
        .alignItems(HorizontalAlign.Start)
        .width('90%')
      }
    }
    .width('100%')
    .padding(8)
    .justifyContent(this.message.isUser ? FlexAlign.End : FlexAlign.Start)
  }
}

// 知识库弹窗组件
@Component
struct KnowledgeSheet {
  @State knowledgeList: Knowledge[] = [];
  @State searchKeyword: string = '';
  onClose: () => void = () => {};
  onSearch: (keyword: string) => void = () => {};

  build() {
    Column() {
      // 标题和关闭按钮
      Row() {
        Text('维修知识库')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)

        Text('关闭')
          .fontSize(14)
          .fontColor('#1976D2')
          .onClick(this.onClose)
      }
      .width('100%')
      .padding(16)
      .justifyContent(FlexAlign.SpaceBetween)

      // 搜索框
      TextInput({ placeholder: '搜索知识库...', text: this.searchKeyword })
        .width('90%')
        .height(40)
        .margin({ bottom: 16 })
        .onChange((value: string) => {
          this.searchKeyword = value;
          if (value.length >= 2) {
            this.onSearch(value);
          }
        })

      // 知识库列表
      if (this.knowledgeList.length === 0) {
        Text('请输入关键词搜索')
          .fontSize(14)
          .fontColor('#666666')
          .margin({ top: 50 })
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

                Text(`分类: ${item.category}`)
                  .fontSize(12)
                  .fontColor('#9E9E9E')
                  .margin({ top: 8 })
              }
              .width('100%')
              .padding(16)
              .backgroundColor('#FFFFFF')
              .borderRadius(8)
              .margin({ bottom: 12 })
            }
          })
        }
        .width('100%')
        .height('70%')
        .scrollBar(BarState.Auto)
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#FAFAFA')
  }
}