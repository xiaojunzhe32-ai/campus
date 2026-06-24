package com.example.campusrepair.service;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.example.campusrepair.entity.*;
import com.example.campusrepair.enums.OrderStatus;
import com.example.campusrepair.exception.BusinessException;
import com.example.campusrepair.mapper.*;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

/**
 * 报修工单服务 - 核心业务模块A
 */
@Service
public class OrderService {

    private static final Logger log = LoggerFactory.getLogger(OrderService.class);

    @Autowired
    private RepairOrderMapper orderMapper;

    @Autowired
    private CategoryMapper categoryMapper;

    @Autowired
    private UserMapper userMapper;

    @Autowired
    private RepairRecordMapper recordMapper;

    @Autowired
    private RatingMapper ratingMapper;

    @Autowired
    private NotificationMapper notificationMapper;

    private static final DateTimeFormatter ORDER_NO_FORMATTER = DateTimeFormatter.ofPattern("yyyyMMddHHmmss");

    /**
     * 创建报修工单
     */
    @Transactional
    public RepairOrder createOrder(Long userId, Long categoryId, String dormitory, String roomNumber,
                                   String contactPhone, String title, String description, Integer priority, String images) {
        log.debug("创建报修工单: userId={}, categoryId={}", userId, categoryId);

        RepairOrder order = new RepairOrder();
        order.setOrderNo("RO" + LocalDateTime.now().format(ORDER_NO_FORMATTER));
        order.setUserId(userId);
        order.setCategoryId(categoryId);
        order.setDormitory(dormitory);
        order.setRoomNumber(roomNumber);
        order.setContactPhone(contactPhone);
        order.setTitle(title);
        order.setDescription(description);
        order.setPriority(priority);
        order.setStatus(OrderStatus.PENDING.getCode());
        if (images != null && !images.isEmpty()) {
            order.setImages(images);
        }

        orderMapper.insert(order);
        log.info("工单创建成功: orderNo={}", order.getOrderNo());

        // 创建初始记录
        createRecord(order.getId(), userId, "提交报修", "用户提交报修申请");

        return order;
    }

    /**
     * 获取用户的报修列表(分页)
     */
    public IPage<RepairOrder> getUserOrders(Long userId, Integer status, int pageNum, int pageSize) {
        Page<RepairOrder> page = new Page<>(pageNum, pageSize);
        return orderMapper.findUserOrders(page, userId, status);
    }

    /**
     * 获取工单详情 - 修复N+1查询，增加权限校验
     */
    public Map<String, Object> getOrderDetail(Long orderId, Long userId) {
        RepairOrder order = orderMapper.selectById(orderId);
        if (order == null) {
            throw new BusinessException("工单不存在");
        }

        // 权限校验：只有工单所属用户、维修员或管理员可查看
        if (!order.getUserId().equals(userId) &&
            (order.getAssigneeId() == null || !order.getAssigneeId().equals(userId))) {
            throw new BusinessException("无权查看此工单");
        }

        // 使用批量查询替代N+1查询
        Map<String, Object> result = orderMapper.selectOrderDetailById(orderId);
        if (result == null) {
            result = new HashMap<>();
            result.put("order", order);

            // 单独查询关联数据（兜底）
            Category category = categoryMapper.selectById(order.getCategoryId());
            result.put("categoryName", category != null ? category.getName() : "");

            User user = userMapper.selectById(order.getUserId());
            if (user != null) {
                result.put("userName", user.getRealName());
                result.put("userPhone", user.getPhone());
            }

            if (order.getAssigneeId() != null) {
                User staff = userMapper.selectById(order.getAssigneeId());
                if (staff != null) {
                    result.put("staffName", staff.getRealName());
                }
            }
        }

        // 获取维修记录
        List<RepairRecord> records = recordMapper.findByOrderId(orderId);
        result.put("records", records);

        // 获取评价信息
        if (order.getStatus() >= OrderStatus.COMPLETED.getCode()) {
            Rating rating = ratingMapper.findByOrderId(orderId);
            result.put("rating", rating);
        }

        return result;
    }

    /**
     * 取消工单(仅待处理/已接单状态可取消)
     */
    @Transactional
    public void cancelOrder(Long orderId, Long userId) {
        RepairOrder order = orderMapper.selectById(orderId);
        if (order == null) {
            throw new BusinessException("工单不存在");
        }
        if (!order.getUserId().equals(userId)) {
            throw new BusinessException("只能取消自己的工单");
        }
        if (order.getStatus() != OrderStatus.PENDING.getCode() &&
            order.getStatus() != OrderStatus.ACCEPTED.getCode()) {
            throw new BusinessException("只有待处理或已接单状态的工单可取消");
        }

        order.setStatus(OrderStatus.REJECTED.getCode());
        orderMapper.updateById(order);
        log.info("工单已取消: orderId={}, userId={}", orderId, userId);

        // 创建取消记录
        createRecord(orderId, userId, "取消工单", "用户取消报修申请");

        // 如果已接单，通知维修员
        if (order.getAssigneeId() != null) {
            createNotification(order.getAssigneeId(), "工单已取消",
                "您接单的工单 #" + order.getOrderNo() + " 已被用户取消", 2, orderId);
        }
    }

    /**
     * 删除工单(仅待处理状态可删除)
     */
    @Transactional
    public void deleteOrder(Long orderId, Long userId) {
        RepairOrder order = orderMapper.selectById(orderId);
        if (order == null) {
            throw new BusinessException("工单不存在");
        }
        if (!order.getUserId().equals(userId)) {
            throw new BusinessException("只能删除自己的工单");
        }
        if (order.getStatus() != OrderStatus.PENDING.getCode()) {
            throw new BusinessException("只有待处理状态的工单可删除");
        }

        orderMapper.deleteById(orderId);
        log.info("工单已删除: orderId={}, userId={}", orderId, userId);
    }

    /**
     * 评价工单
     */
    @Transactional
    public void evaluateOrder(Long orderId, Long userId, Integer score, String comment) {
        RepairOrder order = orderMapper.selectById(orderId);
        if (order == null) {
            throw new BusinessException("工单不存在");
        }
        if (!order.getUserId().equals(userId)) {
            throw new BusinessException("只能评价自己的工单");
        }
        if (order.getStatus() != OrderStatus.COMPLETED.getCode()) {
            throw new BusinessException("只有已完成的工单可评价");
        }

        // 创建评价
        Rating rating = new Rating();
        rating.setOrderId(orderId);
        rating.setStudentId(userId);
        rating.setStaffId(order.getAssigneeId());
        rating.setScore(score);
        rating.setComment(comment);
        ratingMapper.insert(rating);

        // 更新工单状态和评价信息
        order.setStatus(OrderStatus.CLOSED.getCode());
        order.setRating(score);
        order.setFeedback(comment);
        orderMapper.updateById(order);
        log.info("工单已评价: orderId={}, score={}", orderId, score);

        // 创建评价记录
        createRecord(orderId, userId, "评价", "用户评价: " + score + "分");
    }

    /**
     * 获取用户各状态工单统计 - 使用SQL聚合
     */
    public Map<String, Integer> getUserOrderStats(Long userId) {
        Map<String, Integer> stats = orderMapper.countByStatus(userId);
        if (stats == null) {
            stats = new HashMap<>();
            stats.put("total", 0);
            stats.put("pending", 0);
            stats.put("processing", 0);
            stats.put("completed", 0);
            stats.put("closed", 0);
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