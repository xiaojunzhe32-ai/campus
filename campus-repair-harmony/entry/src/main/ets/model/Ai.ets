// 维修知识库模型
export interface Knowledge {
  id: number;
  question: string;
  answer: string;
  category: string;
  keywords: string;
  helpfulCount: number;
  viewCount: number;
  status: number;
  createTime: string;
}

// AI聊天消息模型
export interface ChatMessage {
  id: string;
  content: string;
  isUser: boolean;
  timestamp: number;
}

// AI聊天响应
export interface AiChatResponse {
  answer: string;
  intent: string;
  recommendQuestions: string[];
  sessionId: string;
}