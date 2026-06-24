# 后端 AiChatService 重构修改文档

## 一、当前问题

文件：`src/main/java/com/example/campusrepair/service/AiChatService.java`

当前 `chat()` 方法根据意图走不同分支：

| 意图 | 当前行为 | 问题 |
|------|---------|------|
| `repair` | 返回**硬编码**固定文本 | ❌ 不调用通义千问，回答永远一样 |
| `query` | 返回**硬编码**固定文本 | ❌ 不调用通义千问，回答永远一样 |
| `consult` | 从知识库**直接复制** answer 字段 | ❌ 知识库内容原样输出，非 AI 生成 |
| `consult`(无匹配) | 调用通义千问 API | ✅ 唯一正确路径 |

**核心问题**：只有知识库无匹配时才调用通义千问，其他情况要么硬编码要么直接搬运知识库。

---

## 二、修改目标

1. **所有意图都调用通义千问**生成回答
2. **知识库仅作为参考上下文**传给 AI，不直接输出
3. **推荐问题优先从知识库检索**生成
4. **API 不可用时降级**到知识库内容

---

## 三、具体修改步骤

### 步骤 1：替换 `chat()` 方法

**位置**：`AiChatService.java` 的 `chat()` 方法（约第 47-95 行）

**原代码**：
```java
public Map<String, Object> chat(String sessionId, String question, Long userId) {
    Map<String, Object> result = new HashMap<>();

    // 1. 意图识别
    String intent = recognizeIntent(question);

    // 2. 获取对话历史上下文
    List<AiChatHistory> history = chatHistoryMapper.findBySessionId(sessionId);

    // 3. 根据意图处理
    String answer;
    List<String> recommendQuestions = new ArrayList<>();

    if ("repair".equals(intent)) {
        // 报修意图 - 引导用户提交报修
        answer = "看起来您遇到了报修问题。您可以直接提交报修申请，我会帮您快速处理。\n\n请告诉我：\n1. 报修类型是什么？（水电/网络/家具等）\n2. 具体位置在哪里？\n3. 问题详细描述？";
        recommendQuestions.add("如何提交报修申请？");
        recommendQuestions.add("报修流程是什么？");
    } else if ("query".equals(intent)) {
        // 查询意图 - 返回工单查询提示
        answer = "您想查询报修进度吗？请在「我的报修」页面查看您的工单状态，状态说明：\n• 待处理：等待维修员接单\n• 已接单：维修员已接受\n• 维修中：正在处理\n• 已完成：维修完成，待评价";
        recommendQuestions.add("如何查看我的报修？");
        recommendQuestions.add("报修多久能处理？");
    } else {
        // 咨询意图 - 知识库检索 + AI回答(带历史上下文)
        List<Knowledge> knowledgeList = retrieveKnowledge(question);

        if (!knowledgeList.isEmpty()) {
            // 有匹配的知识库内容
            Knowledge bestMatch = knowledgeList.get(0);
            answer = "【相关问题】\n" + bestMatch.getQuestion() + "\n\n【解决方案】\n" + bestMatch.getAnswer();
            knowledgeMapper.incrementViewCount(bestMatch.getId());

            // 添加其他相关问题
            for (int i = 1; i < Math.min(3, knowledgeList.size()); i++) {
                recommendQuestions.add(knowledgeList.get(i).getQuestion());
            }
        } else {
            // 无匹配，调用通义千问(带历史上下文)
            answer = callQwenApiWithContext(question, history);
            recommendQuestions.add("水电维修相关问题");
            recommendQuestions.add("网络故障如何处理");
            recommendQuestions.add("家具损坏怎么办");
        }
    }

    // 4. 保存对话历史
    AiChatHistory chatHistory = new AiChatHistory();
    chatHistory.setSessionId(sessionId);
    chatHistory.setUserId(userId);
    chatHistory.setQuestion(question);
    chatHistory.setAnswer(answer);
    chatHistory.setIntentType(intent);
    chatHistoryMapper.insert(chatHistory);

    result.put("answer", answer);
    result.put("intent", intent);
    result.put("recommendQuestions", recommendQuestions);
    result.put("sessionId", sessionId);

    return result;
}
```

**替换为**：
```java
public Map<String, Object> chat(String sessionId, String question, Long userId) {
    Map<String, Object> result = new HashMap<>();

    // 1. 意图识别
    String intent = recognizeIntent(question);

    // 2. 获取对话历史上下文
    List<AiChatHistory> history = chatHistoryMapper.findBySessionId(sessionId);

    // 3. 检索知识库作为参考
    List<Knowledge> knowledgeList = retrieveKnowledge(question);

    // 4. 构建带知识库参考的提示词，调用通义千问生成回答
    String answer = callQwenApiWithKnowledge(question, history, knowledgeList, intent);

    // 5. 从知识库生成推荐问题
    List<String> recommendQuestions = generateRecommendQuestions(knowledgeList, intent);

    // 6. 保存对话历史
    AiChatHistory chatHistory = new AiChatHistory();
    chatHistory.setSessionId(sessionId);
    chatHistory.setUserId(userId);
    chatHistory.setQuestion(question);
    chatHistory.setAnswer(answer);
    chatHistory.setIntentType(intent);
    chatHistoryMapper.insert(chatHistory);

    // 7. 更新知识库浏览量
    if (!knowledgeList.isEmpty()) {
        knowledgeMapper.incrementViewCount(knowledgeList.get(0).getId());
    }

    result.put("answer", answer);
    result.put("intent", intent);
    result.put("recommendQuestions", recommendQuestions);
    result.put("sessionId", sessionId);

    return result;
}
```

---

### 步骤 2：新增 `generateRecommendQuestions()` 方法

在 `retrieveKnowledge()` 方法后面添加：

```java
/**
 * 从知识库生成推荐问题
 */
private List<String> generateRecommendQuestions(List<Knowledge> knowledgeList, String intent) {
    List<String> recommendQuestions = new ArrayList<>();

    // 优先从知识库检索结果中提取相关问题
    for (int i = 0; i < Math.min(3, knowledgeList.size()); i++) {
        recommendQuestions.add(knowledgeList.get(i).getQuestion());
    }

    // 知识库结果不足时，根据意图补充默认推荐
    if (recommendQuestions.size() < 2) {
        if ("repair".equals(intent)) {
            if (recommendQuestions.isEmpty()) {
                recommendQuestions.add("如何提交报修申请？");
            }
            recommendQuestions.add("报修流程是什么？");
        } else if ("query".equals(intent)) {
            if (recommendQuestions.isEmpty()) {
                recommendQuestions.add("如何查看我的报修？");
            }
            recommendQuestions.add("报修多久能处理？");
        } else {
            recommendQuestions.add("水电维修相关问题");
            recommendQuestions.add("网络故障如何处理");
        }
    }

    return recommendQuestions;
}
```

---

### 步骤 3：新增 `callQwenApiWithKnowledge()` 方法

替换原来的 `callQwenApi()` 和 `callQwenApiWithContext()` 方法，统一为一个方法：

```java
/**
 * 调用通义千问API(带知识库参考 + 历史上下文)
 */
private String callQwenApiWithKnowledge(String question, List<AiChatHistory> history,
                                        List<Knowledge> knowledgeList, String intent) {
    try {
        String url = baseUrl + "/services/aigc/text-generation/generation";

        // 构建请求体
        JSONObject requestBody = new JSONObject();
        requestBody.put("model", model);

        JSONObject input = new JSONObject();

        // 构建系统提示词
        StringBuilder promptBuilder = new StringBuilder();
        promptBuilder.append("你是校园报修智能助手，帮助学生解决宿舍维修问题。");
        promptBuilder.append("请用简洁友好的语言回答，并提供实用的建议。\n\n");

        // 根据意图添加引导提示
        if ("repair".equals(intent)) {
            promptBuilder.append("当前用户意图：报修。请引导用户描述具体问题，包括报修类型、位置和详细描述。\n\n");
        } else if ("query".equals(intent)) {
            promptBuilder.append("当前用户意图：查询进度。请帮助用户了解如何查看报修工单状态。\n\n");
        }

        // 添加知识库参考内容（仅作参考，不直接输出）
        if (!knowledgeList.isEmpty()) {
            promptBuilder.append("【以下为知识库参考内容，请结合参考信息生成回答，但不要直接复制，要用自己的语言重新组织】\n");
            for (int i = 0; i < Math.min(3, knowledgeList.size()); i++) {
                Knowledge k = knowledgeList.get(i);
                promptBuilder.append("参考").append(i + 1).append("：问题-").append(k.getQuestion())
                        .append("；答案-").append(k.getAnswer()).append("\n");
            }
            promptBuilder.append("\n");
        }

        // 添加历史对话上下文（最多3轮）
        int historyCount = Math.min(3, history.size());
        if (historyCount > 0) {
            promptBuilder.append("【历史对话】\n");
            for (int i = 0; i < historyCount; i++) {
                AiChatHistory h = history.get(history.size() - historyCount + i);
                promptBuilder.append("用户: ").append(h.getQuestion()).append("\n");
                promptBuilder.append("助手: ").append(h.getAnswer()).append("\n");
            }
            promptBuilder.append("\n");
        }

        promptBuilder.append("用户问题：").append(question);
        input.put("prompt", promptBuilder.toString());
        requestBody.put("input", input);

        JSONObject parameters = new JSONObject();
        parameters.put("max_tokens", 500);
        parameters.put("result_format", "text");
        requestBody.put("parameters", parameters);

        // 发送HTTP请求
        URL urlObj = new URL(url);
        HttpURLConnection conn = (HttpURLConnection) urlObj.openConnection();
        conn.setRequestMethod("POST");
        conn.setRequestProperty("Content-Type", "application/json");
        conn.setRequestProperty("Authorization", "Bearer " + apiKey);
        conn.setDoOutput(true);
        conn.setConnectTimeout(30000);
        conn.setReadTimeout(30000);

        OutputStream os = conn.getOutputStream();
        os.write(requestBody.toJSONString().getBytes(StandardCharsets.UTF_8));
        os.flush();

        // 读取响应
        int responseCode = conn.getResponseCode();
        if (responseCode == 200) {
            BufferedReader br = new BufferedReader(new InputStreamReader(conn.getInputStream(), StandardCharsets.UTF_8));
            StringBuilder response = new StringBuilder();
            String line;
            while ((line = br.readLine()) != null) {
                response.append(line);
            }
            br.close();

            // 解析响应
            JSONObject jsonResponse = JSON.parseObject(response.toString());
            if (jsonResponse.containsKey("output")) {
                JSONObject output = jsonResponse.getJSONObject("output");
                String text = output.getString("text");
                if (text != null && !text.trim().isEmpty()) {
                    return text;
                }
            }
        }

        // API调用失败，降级到知识库内容
        return fallbackToKnowledge(knowledgeList, intent);

    } catch (Exception e) {
        // API调用异常，降级到知识库内容
        return fallbackToKnowledge(knowledgeList, intent);
    }
}
```

---

### 步骤 4：新增 `fallbackToKnowledge()` 降级方法

```java
/**
 * 降级方案：API不可用时使用知识库内容
 */
private String fallbackToKnowledge(List<Knowledge> knowledgeList, String intent) {
    if (!knowledgeList.isEmpty()) {
        Knowledge bestMatch = knowledgeList.get(0);
        return "【参考信息】\n" + bestMatch.getQuestion() + "\n\n" + bestMatch.getAnswer();
    }

    // 知识库也无匹配，返回意图对应的默认提示
    if ("repair".equals(intent)) {
        return "看起来您遇到了报修问题。您可以直接提交报修申请，我会帮您快速处理。\n\n请告诉我：\n1. 报修类型是什么？（水电/网络/家具等）\n2. 具体位置在哪里？\n3. 问题详细描述？";
    } else if ("query".equals(intent)) {
        return "您想查询报修进度吗？请在「我的报修」页面查看您的工单状态，状态说明：\n• 待处理：等待维修员接单\n• 已接单：维修员已接受\n• 维修中：正在处理\n• 已完成：维修完成，待评价";
    } else {
        return "抱歉，我暂时无法回答这个问题，您可以查看知识库或直接提交报修申请。";
    }
}
```

---

### 步骤 5：修改原有 `callQwenApi()` 和 `callQwenApiWithContext()`

将原来的两个方法改为委托调用新方法（保持向后兼容）：

```java
/**
 * 调用通义千问API(带历史上下文) - 保留供其他场景使用
 */
private String callQwenApiWithContext(String question, List<AiChatHistory> history) {
    return callQwenApiWithKnowledge(question, history, Collections.emptyList(), "consult");
}

/**
 * 调用通义千问API - 保留供其他场景使用
 */
private String callQwenApi(String question) {
    return callQwenApiWithKnowledge(question, Collections.emptyList(), Collections.emptyList(), "consult");
}
```

> 注意：需要添加 `import java.util.Collections;`（如果还没有的话）

---

## 四、修改前后对比

### 修改前流程
```
用户提问 → 意图识别
  ├─ repair  → 返回硬编码文本 ❌
  ├─ query   → 返回硬编码文本 ❌
  └─ consult → 知识库检索
       ├─ 有匹配 → 直接复制知识库 ❌
       └─ 无匹配 → 调用通义千问 ✅
```

### 修改后流程
```
用户提问 → 意图识别 → 知识库检索 → 构建提示词(意图+知识库参考+历史上下文) → 调用通义千问 ✅
                                                              ↓ 失败
                                                    降级到知识库内容/默认提示
```

---

## 五、关键改动总结

| 改动点 | 说明 |
|--------|------|
| `chat()` 方法 | 去掉 if-else 分支，统一走 AI 生成 |
| 新增 `callQwenApiWithKnowledge()` | 统一入口，将意图+知识库+历史都作为 prompt 传给 AI |
| 新增 `generateRecommendQuestions()` | 推荐问题优先从知识库提取 |
| 新增 `fallbackToKnowledge()` | API 不可用时的降级方案 |
| `callQwenApi()` / `callQwenApiWithContext()` | 改为委托调用新方法 |

---

## 六、前端无需修改

前端 `AiAssistant.ets` 的接口调用和响应结构完全不变：
- 请求：`POST /ai/chat`，参数 `{ sessionId, question }`
- 响应：`{ answer, intent, recommendQuestions, sessionId }`

后端只是内部逻辑重构，接口契约不变，前端零改动。
