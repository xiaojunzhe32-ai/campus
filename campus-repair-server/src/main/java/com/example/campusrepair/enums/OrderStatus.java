package com.example.campusrepair.enums;

import lombok.Getter;

/**
 * 工单状态枚举
 */
@Getter
public enum OrderStatus {
    PENDING(0, "待处理"),
    ACCEPTED(1, "已接单"),
    IN_PROGRESS(2, "维修中"),
    COMPLETED(3, "已完成"),
    CLOSED(4, "已关闭"),
    REJECTED(5, "已驳回");

    private final Integer code;
    private final String desc;

    OrderStatus(Integer code, String desc) {
        this.code = code;
        this.desc = desc;
    }

    public static OrderStatus fromCode(Integer code) {
        for (OrderStatus status : values()) {
            if (status.getCode().equals(code)) {
                return status;
            }
        }
        return PENDING;
    }
}