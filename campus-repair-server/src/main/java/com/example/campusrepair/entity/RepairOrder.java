package com.example.campusrepair.entity;

import com.baomidou.mybatisplus.annotation.*;
import lombok.Data;
import java.time.LocalDateTime;

/**
 * 报修工单实体类 - 核心业务表A
 */
@Data
@TableName("repair_order")
public class RepairOrder {

    @TableId(type = IdType.AUTO)
    private Long id;

    private String orderNo;

    private Long userId;

    private Long categoryId;

    private String dormitory;

    private String roomNumber;

    private String contactPhone;

    private String title;

    private String description;

    private String images;  // JSON数组

    private Integer priority;  // 1低/2中/3高/4紧急

    private Integer status;  // 0待处理/1已接单/2维修中/3已完成/4已关闭/5已驳回

    private Long assigneeId;

    private LocalDateTime assignTime;

    private LocalDateTime estimatedTime;

    private LocalDateTime completeTime;

    private String repairResult;

    private String rejectionReason;

    private Integer rating;

    private String feedback;

    @TableLogic
    private Integer isDeleted;

    @TableField(fill = FieldFill.INSERT)
    private LocalDateTime createTime;

    @TableField(fill = FieldFill.INSERT_UPDATE)
    private LocalDateTime updateTime;
}