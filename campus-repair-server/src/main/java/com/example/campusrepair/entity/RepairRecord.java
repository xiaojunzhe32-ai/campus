package com.example.campusrepair.entity;

import com.baomidou.mybatisplus.annotation.*;
import lombok.Data;
import java.time.LocalDateTime;

/**
 * 维修记录实体类 - 核心业务表B
 */
@Data
@TableName("repair_record")
public class RepairRecord {

    @TableId(type = IdType.AUTO)
    private Long id;

    private Long orderId;

    private Long operatorId;

    private String action;

    private String content;

    @TableField(fill = FieldFill.INSERT)
    private LocalDateTime createTime;
}