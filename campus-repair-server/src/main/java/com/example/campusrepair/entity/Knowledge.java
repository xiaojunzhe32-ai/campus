package com.example.campusrepair.entity;

import com.baomidou.mybatisplus.annotation.*;
import lombok.Data;
import java.time.LocalDateTime;

/**
 * 维修知识库实体类 - AI知识库(课程评分项)
 */
@Data
@TableName("repair_knowledge")
public class Knowledge {

    @TableId(type = IdType.AUTO)
    private Long id;

    private String category;

    private String question;

    private String answer;

    private String keywords;

    private Integer viewCount;

    private Integer helpfulCount;

    private Integer status;

    @TableField(fill = FieldFill.INSERT)
    private LocalDateTime createTime;
}