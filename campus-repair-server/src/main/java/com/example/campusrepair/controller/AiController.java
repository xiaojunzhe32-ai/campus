package com.example.campusrepair.controller;

import com.example.campusrepair.dto.response.Result;
import com.example.campusrepair.entity.Knowledge;
import com.example.campusrepair.service.AiChatService;
import io.swagger.annotations.Api;
import io.swagger.annotations.ApiOperation;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;

/**
 * AI智能助手控制器 - AI大模型整合(课程评分项)
 */
@Api(tags = "AI智能助手接口")
@RestController
@RequestMapping("/ai")
public class AiController {

    @Autowired
    private AiChatService aiChatService;

    /**
     * 智能问答
     */
    @ApiOperation("智能问答")
    @PostMapping("/chat")
    public Result<Map<String, Object>> chat(
            @RequestBody Map<String, String> params,
            @RequestAttribute(value = "userId", required = false) Long userId) {

        String sessionId = params.get("sessionId");
        String question = params.get("question");

        if (sessionId == null || sessionId.isEmpty()) {
            sessionId = "session-" + System.currentTimeMillis();
        }

        Map<String, Object> response = aiChatService.chat(sessionId, question, userId);
        return Result.success(response);
    }

    /**
     * 意图识别
     */
    @ApiOperation("意图识别")
    @PostMapping("/intent")
    public Result<String> recognizeIntent(@RequestBody Map<String, String> params) {
        String question = params.get("question");
        String intent = aiChatService.recognizeIntent(question);
        return Result.success(intent);
    }

    /**
     * 知识库检索
     */
    @ApiOperation("知识库检索")
    @GetMapping("/knowledge/search")
    public Result<List<Knowledge>> searchKnowledge(@RequestParam String keyword) {
        List<Knowledge> knowledge = aiChatService.searchKnowledge(keyword);
        return Result.success(knowledge);
    }

    /**
     * 按分类获取知识库
     */
    @ApiOperation("按分类获取知识库")
    @GetMapping("/knowledge/category")
    public Result<List<Knowledge>> getKnowledgeByCategory(@RequestParam String category) {
        List<Knowledge> knowledge = aiChatService.getKnowledgeByCategory(category);
        return Result.success(knowledge);
    }

    /**
     * 获取所有知识库分类
     */
    @ApiOperation("获取所有知识库分类")
    @GetMapping("/knowledge/categories")
    public Result<List<String>> getAllCategories() {
        List<String> categories = aiChatService.getAllCategories();
        return Result.success(categories);
    }
}