package com.example.campusrepair.entity;

import com.baomidou.mybatisplus.annotation.*;
import lombok.Data;
import java.time.LocalDateTime;

/**
 * 评价实体类
 */
@Data
@TableName("repair_rating")
public class Rating {

    @TableId(type = IdType.AUTO)
    private Long id;

    private Long orderId;

    private Long studentId;

    private Long staffId;

    private Integer score;  // 1-5分

    private String comment;

    @TableField(fill = FieldFill.INSERT)
    private LocalDateTime createTime;
}