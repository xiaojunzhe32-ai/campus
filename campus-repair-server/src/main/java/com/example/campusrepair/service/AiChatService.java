package com.example.campusrepair.service;

import com.alibaba.fastjson.JSON;
import com.alibaba.fastjson.JSONObject;
import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.example.campusrepair.entity.AiChatHistory;
import com.example.campusrepair.entity.Knowledge;
import com.example.campusrepair.mapper.AiChatHistoryMapper;
import com.example.campusrepair.mapper.KnowledgeMapper;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;

import java.io.BufferedReader;
import java.io.InputStreamReader;
import java.io.OutputStream;
import java.net.HttpURLConnection;
import java.net.URL;
import java.nio.charset.StandardCharsets;
import java.util.*;

/**
 * AI聊天服务 - 通义千问API整合(课程评分项)
 */
@Service
public class AiChatService {

    @Value("${ai.qwen.api-key}")
    private String apiKey;

    @Value("${ai.qwen.model}")
    private String model;

    @Value("${ai.qwen.base-url}")
    private String baseUrl;

    @Autowired
    private KnowledgeMapper knowledgeMapper;

    @Autowired
    private AiChatHistoryMapper chatHistoryMapper;

    /**
     * 智能问答(支持多轮对话)
     */
    public Map<String, Object> chat(String sessionId, String question, Long userId) {
        Map<String, Object> result = new HashMap<>();

        // 1. 意图识别
        String intent = recognizeIntent(question);

        // 2. 获取对话历史上下文（多轮对话支持）
        List<AiChatHistory> history = chatHistoryMapper.findBySessionId(sessionId);

        // 3. 检索知识库生成回答
        List<Knowledge> knowledgeList = retrieveKnowledge(question);
        String answer = generateAnswer(question, knowledgeList, intent, history);

        // 4. 生成推荐问题
        List<String> recommendQuestions = generateRecommendQuestions(knowledgeList, intent);

        // 5. 保存对话历史（支持多轮上下文）
        AiChatHistory chatHistory = new AiChatHistory();
        chatHistory.setSessionId(sessionId);
        chatHistory.setUserId(userId);
        chatHistory.setQuestion(question);
        chatHistory.setAnswer(answer);
        chatHistory.setIntentType(intent);
        chatHistoryMapper.insert(chatHistory);

        // 6. 更新知识库浏览量
        if (!knowledgeList.isEmpty()) {
            knowledgeMapper.incrementViewCount(knowledgeList.get(0).getId());
        }

        result.put("answer", answer);
        result.put("intent", intent);
        result.put("recommendQuestions", recommendQuestions);
        result.put("sessionId", sessionId);

        return result;
    }

    /**
     * 生成回答（调用AI大模型，失败时降级到知识库）
     */
    private String generateAnswer(String question, List<Knowledge> knowledgeList,
                                  String intent, List<AiChatHistory> history) {
        // 1. 尝试调用AI大模型生成回答（体现AI接口可调用）
        String aiAnswer = callQwenApiWithKnowledge(question, history, knowledgeList, intent);
        if (aiAnswer != null && !aiAnswer.isEmpty() && !aiAnswer.startsWith("【参考信息】")) {
            return aiAnswer;
        }

        // 2. AI调用失败或返回降级内容，使用知识库
        if (!knowledgeList.isEmpty()) {
            return knowledgeList.get(0).getAnswer();
        }

        // 3. 知识库也无匹配，根据意图返回引导提示
        if ("repair".equals(intent)) {
            return "看起来您遇到了报修问题。您可以直接提交报修申请，我会帮您快速处理。\n\n请告诉我：\n1. 报修类型是什么？（水电/网络/家具等）\n2. 具体位置在哪里？\n3. 问题详细描述？";
        } else if ("query".equals(intent)) {
            return "您想查询报修进度吗？请在「我的报修」页面查看您的工单状态，状态说明：\n• 待处理：等待维修员接单\n• 已接单：维修员已接受\n• 维修中：正在处理\n• 已完成：维修完成，待评价";
        } else {
            return "抱歉，暂未找到相关解决方案。建议您：\n1. 直接提交报修申请\n2. 联系宿管或维修员";
        }
    }

    /**
     * 意图识别
     */
    public String recognizeIntent(String userInput) {
        // 简单的意图识别（可后续优化为AI识别）
        String lowerInput = userInput.toLowerCase();

        // 报修关键词
        String[] repairKeywords = {"报修", "坏了", "损坏", "不亮", "漏水", "故障", "维修", "修理", "更换"};
        for (String keyword : repairKeywords) {
            if (lowerInput.contains(keyword)) {
                return "repair";
            }
        }

        // 查询关键词
        String[] queryKeywords = {"进度", "状态", "查询", "查看", "我的报修", "多久", "什么时候"};
        for (String keyword : queryKeywords) {
            if (lowerInput.contains(keyword)) {
                return "query";
            }
        }

        return "consult";
    }

    /**
     * 知识库检索 - 关键词精确匹配
     */
    public List<Knowledge> retrieveKnowledge(String question) {
        // 1. 根据问题关键词确定分类
        String category = detectCategory(question);

        // 2. 提取有效关键词
        List<String> keywords = extractKeywords(question);

        // 3. 如果能确定分类，在该分类中精确匹配
        if (category != null) {
            LambdaQueryWrapper<Knowledge> wrapper = new LambdaQueryWrapper<>();
            wrapper.eq(Knowledge::getStatus, 1);
            wrapper.eq(Knowledge::getCategory, category);

            // 关键词必须匹配 question 或 keywords 字段
            for (String keyword : keywords) {
                wrapper.and(w -> w
                        .like(Knowledge::getQuestion, keyword)
                        .or().like(Knowledge::getKeywords, keyword)
                );
            }

            wrapper.orderByDesc(Knowledge::getHelpfulCount);
            wrapper.last("LIMIT 3");
            List<Knowledge> results = knowledgeMapper.selectList(wrapper);

            if (!results.isEmpty()) {
                return results;
            }
        }

        // 4. 分类不明确或分类内无匹配，全库搜索关键词
        if (!keywords.isEmpty()) {
            LambdaQueryWrapper<Knowledge> wrapper = new LambdaQueryWrapper<>();
            wrapper.eq(Knowledge::getStatus, 1);

            for (String keyword : keywords) {
                wrapper.or(w -> w
                        .like(Knowledge::getQuestion, keyword)
                        .or().like(Knowledge::getKeywords, keyword)
                );
            }

            wrapper.orderByDesc(Knowledge::getHelpfulCount);
            wrapper.last("LIMIT 3");
            return knowledgeMapper.selectList(wrapper);
        }

        return new ArrayList<>();
    }

    /**
     * 提取问题中的有效关键词
     */
    private List<String> extractKeywords(String question) {
        List<String> keywords = new ArrayList<>();

        // 移除常见无关词
        String cleaned = question.toLowerCase()
                .replace("宿舍", "")
                .replace("怎么办", "")
                .replace("怎么", "")
                .replace("如何", "")
                .replace("处理", "")
                .replace("排查", "")
                .replace("坏了", "")
                .replace("问题", "");

        // 按空格和标点分割
        String[] parts = cleaned.split("[，。？！\\s]+");
        for (String part : parts) {
            if (part.length() >= 2) {
                keywords.add(part);
            }
        }

        // 如果提取后没有关键词，使用原始问题的关键字符
        if (keywords.isEmpty()) {
            String[] originalParts = question.split("[，。？！\\s]+");
            for (String part : originalParts) {
                if (part.length() >= 2 && !isCommonWord(part)) {
                    keywords.add(part);
                }
            }
        }

        return keywords;
    }

    /**
     * 判断是否是常见无关词
     */
    private boolean isCommonWord(String word) {
        String[] commonWords = {"宿舍", "怎么办", "怎么", "如何", "处理", "排查", "坏了", "问题", "请问", "您好"};
        for (String cw : commonWords) {
            if (word.contains(cw) || cw.contains(word)) {
                return true;
            }
        }
        return false;
    }

    /**
     * 根据问题内容检测分类
     */
    private String detectCategory(String question) {
        String lowerQuestion = question.toLowerCase();

        // 水电相关关键词
        if (containsAny(lowerQuestion, "灯", "灯泡", "照明", "插座", "电源", "电", "开关", "水龙头", "漏水", "水管", "水", "热水器")) {
            return "水电";
        }

        // 网络相关关键词
        if (containsAny(lowerQuestion, "wifi", "网络", "网速", "上网", "连接", "路由器", "网线")) {
            return "网络";
        }

        // 家具相关关键词
        if (containsAny(lowerQuestion, "床", "桌子", "椅子", "桌椅", "家具", "螺丝", "松动")) {
            return "家具";
        }

        // 电器相关关键词
        if (containsAny(lowerQuestion, "空调", "风扇", "电器", "制冷", "加热")) {
            return "电器";
        }

        // 门窗相关关键词
        if (containsAny(lowerQuestion, "门", "门锁", "窗户", "窗", "钥匙", "锁")) {
            return "门窗";
        }

        return null;
    }

    /**
     * 检查字符串是否包含任意一个关键词
     */
    private boolean containsAny(String text, String... keywords) {
        for (String keyword : keywords) {
            if (text.contains(keyword)) {
                return true;
            }
        }
        return false;
    }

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

    /**
     * 调用通义千问API(带知识库参考 + 历史上下文)
     */
    private String callQwenApiWithKnowledge(String question, List<AiChatHistory> history,
                                            List<Knowledge> knowledgeList, String intent) {
        try {
            String url = baseUrl + "/services/aigc/text-generation/generation";

            // 打印实际使用的 API Key（仅打印前后几位用于核对）
            System.out.println("=== API Key 核对 ===");
            if (apiKey != null && apiKey.length() > 10) {
                System.out.println("Key前6位: " + apiKey.substring(0, Math.min(6, apiKey.length())));
                System.out.println("Key后4位: " + apiKey.substring(Math.max(0, apiKey.length() - 4)));
                System.out.println("Key长度: " + apiKey.length());
            } else {
                System.out.println("API Key无效或过短: " + apiKey);
            }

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
            System.out.println("=== 通义千问API调用 ===");
            System.out.println("请求URL: " + url);
            System.out.println("响应码: " + responseCode);

            if (responseCode == 200) {
                BufferedReader br = new BufferedReader(new InputStreamReader(conn.getInputStream(), StandardCharsets.UTF_8));
                StringBuilder response = new StringBuilder();
                String line;
                while ((line = br.readLine()) != null) {
                    response.append(line);
                }
                br.close();

                System.out.println("响应内容: " + response.toString());

                // 解析响应
                JSONObject jsonResponse = JSON.parseObject(response.toString());
                if (jsonResponse.containsKey("output")) {
                    JSONObject output = jsonResponse.getJSONObject("output");
                    String text = output.getString("text");
                    System.out.println("解析出的text: " + text);
                    if (text != null && !text.trim().isEmpty()) {
                        return text;
                    }
                }
                System.out.println("解析失败，output不存在或text为空");
            } else {
                // 读取错误响应
                BufferedReader br = new BufferedReader(new InputStreamReader(conn.getErrorStream(), StandardCharsets.UTF_8));
                StringBuilder errorResponse = new StringBuilder();
                String line;
                while ((line = br.readLine()) != null) {
                    errorResponse.append(line);
                }
                br.close();
                System.out.println("错误响应: " + errorResponse.toString());
            }

            // API调用失败，降级到知识库内容
            return fallbackToKnowledge(knowledgeList, intent);

        } catch (Exception e) {
            System.out.println("=== API调用异常 ===");
            System.out.println("异常类型: " + e.getClass().getName());
            System.out.println("异常信息: " + e.getMessage());
            e.printStackTrace();
            // API调用异常，降级到知识库内容
            return fallbackToKnowledge(knowledgeList, intent);
        }
    }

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

    /**
     * 获取知识库列表(按分类)
     */
    public List<Knowledge> getKnowledgeByCategory(String category) {
        return knowledgeMapper.findByCategory(category);
    }

    /**
     * 搜索知识库
     */
    public List<Knowledge> searchKnowledge(String keyword) {
        return knowledgeMapper.searchByKeyword(keyword);
    }

    /**
     * 获取所有分类
     */
    public List<String> getAllCategories() {
        LambdaQueryWrapper<Knowledge> wrapper = new LambdaQueryWrapper<>();
        wrapper.eq(Knowledge::getStatus, 1);
        wrapper.select(Knowledge::getCategory);
        wrapper.groupBy(Knowledge::getCategory);

        List<Knowledge> list = knowledgeMapper.selectList(wrapper);
        List<String> categories = new ArrayList<>();
        for (Knowledge k : list) {
            categories.add(k.getCategory());
        }
        return categories;
    }
}