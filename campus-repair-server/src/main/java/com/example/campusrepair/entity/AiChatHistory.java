package com.example.campusrepair.entity;

import com.baomidou.mybatisplus.annotation.*;
import lombok.Data;
import java.time.LocalDateTime;

/**
 * AI对话历史实体类
 */
@Data
@TableName("ai_chat_history")
public class AiChatHistory {

    @TableId(type = IdType.AUTO)
    private Long id;

    private String sessionId;

    private Long userId;

    private String question;

    private String answer;

    private String intentType;  // repair/query/consult

    @TableField(fill = FieldFill.INSERT)
    private LocalDateTime createTime;
}