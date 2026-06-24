package com.example.campusrepair.service;

import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.example.campusrepair.entity.Notification;
import com.example.campusrepair.entity.RepairOrder;
import com.example.campusrepair.entity.RepairRecord;
import com.example.campusrepair.entity.User;
import com.example.campusrepair.enums.OrderStatus;
import com.example.campusrepair.exception.BusinessException;
import com.example.campusrepair.mapper.NotificationMapper;
import com.example.campusrepair.mapper.RepairOrderMapper;
import com.example.campusrepair.mapper.RepairRecordMapper;
import com.example.campusrepair.mapper.UserMapper;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

/**
 * 维修任务服务 - 维修工端
 */
@Service
public class TaskService {

    private static final Logger log = LoggerFactory.getLogger(TaskService.class);

    @Autowired
    private RepairOrderMapper orderMapper;

    @Autowired
    private UserMapper userMapper;

    @Autowired
    private RepairRecordMapper recordMapper;

    @Autowired
    private NotificationMapper notificationMapper;

    /**
     * 获取维修员的任务列表(分页)
     */
    public IPage<RepairOrder> getStaffTasks(Long staffId, Integer status, int pageNum, int pageSize) {
        log.debug("获取维修员任务: staffId={}, status={}, pageNum={}, pageSize={}", staffId, status, pageNum, pageSize);
        Page<RepairOrder> page = new Page<>(pageNum, pageSize);
        // 处理-1的情况：-1表示查询全部，应该传null给Mapper
        Integer queryStatus = (status != null && status >= 0) ? status : null;
        log.debug("实际查询参数: queryStatus={}", queryStatus);
        return orderMapper.findStaffTasks(page, staffId, queryStatus);
    }

    /**
     * 接单
     */
    @Transactional
    public RepairOrder acceptTask(Long orderId, Long staffId) {
        RepairOrder order = orderMapper.selectById(orderId);
        if (order == null) {
            throw new BusinessException("工单不存在");
        }
        if (order.getStatus() != OrderStatus.PENDING.getCode()) {
            throw new BusinessException("工单已被处理");
        }

        order.setStatus(OrderStatus.ACCEPTED.getCode());
        order.setAssigneeId(staffId);
        order.setAssignTime(LocalDateTime.now());
        orderMapper.updateById(order);
        log.info("维修员接单: orderId={}, staffId={}", orderId, staffId);

        // 创建接单记录
        User staff = userMapper.selectById(staffId);
        String staffName = staff != null ? staff.getRealName() : "维修员";
        createRecord(orderId, staffId, "接单", staffName + "接单处理");

        // 通知用户：工单已被接单
        createNotification(order.getUserId(), "工单已接单",
            "您的报修工单 #" + order.getOrderNo() + " 已被维修员接单，正在处理中", 2, orderId);

        return order;
    }

    /**
     * 开始处理
     */
    @Transactional
    public RepairOrder startTask(Long orderId, Long staffId) {
        RepairOrder order = orderMapper.selectById(orderId);
        if (order == null || !order.getAssigneeId().equals(staffId)) {
            throw new BusinessException("无权操作此工单");
        }
        if (order.getStatus() != OrderStatus.ACCEPTED.getCode()) {
            throw new BusinessException("工单状态不正确");
        }

        order.setStatus(OrderStatus.IN_PROGRESS.getCode());
        orderMapper.updateById(order);
        log.info("开始维修: orderId={}, staffId={}", orderId, staffId);

        // 创建开始处理记录
        createRecord(orderId, staffId, "开始处理", "维修员已到达现场，开始维修");

        return order;
    }

    /**
     * 完成任务
     */
    @Transactional
    public RepairOrder completeTask(Long orderId, Long staffId, String repairResult) {
        RepairOrder order = orderMapper.selectById(orderId);
        if (order == null || !order.getAssigneeId().equals(staffId)) {
            throw new BusinessException("无权操作此工单");
        }
        if (order.getStatus() != OrderStatus.IN_PROGRESS.getCode()) {
            throw new BusinessException("工单状态不正确");
        }

        order.setStatus(OrderStatus.COMPLETED.getCode());
        order.setCompleteTime(LocalDateTime.now());
        order.setRepairResult(repairResult);
        orderMapper.updateById(order);
        log.info("维修完成: orderId={}, staffId={}", orderId, staffId);

        // 创建完成记录
        createRecord(orderId, staffId, "完成", repairResult);

        // 通知用户：工单已完成
        createNotification(order.getUserId(), "工单已完成",
            "您的报修工单 #" + order.getOrderNo() + " 已完成维修，请确认并评价", 2, orderId);

        return order;
    }

    /**
     * 获取维修员各状态任务统计 - 使用SQL聚合
     */
    public Map<String, Integer> getStaffTaskStats(Long staffId) {
        Map<String, Integer> stats = orderMapper.countByStatusForStaff(staffId);
        if (stats == null) {
            stats = new HashMap<>();
            stats.put("total", 0);
            stats.put("pending", 0);
            stats.put("processing", 0);
            stats.put("completed", 0);
        }
        return stats;
    }

    // ===== 私有辅助方法 =====

    /**
     * 创建维修记录
     */
    private void createRecord(Long orderId, Long operatorId, String action, String content) {
        RepairRecord record = new RepairRecord();
        record.setOrderId(orderId);
        record.setOperatorId(operatorId);
        record.setAction(action);
        record.setContent(content);
        recordMapper.insert(record);
    }

    /**
     * 创建通知
     */
    private void createNotification(Long userId, String title, String content, Integer type, Long relatedId) {
        Notification notification = new Notification();
        notification.setUserId(userId);
        notification.setTitle(title);
        notification.setContent(content);
        notification.setType(type);
        notification.setRelatedId(relatedId);
        notificationMapper.insert(notification);
    }
}