package com.example.campusrepair.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.example.campusrepair.entity.RepairOrder;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;

import java.util.Map;

/**
 * 报修工单Mapper接口
 */
@Mapper
public interface RepairOrderMapper extends BaseMapper<RepairOrder> {

    /**
     * 分页查询用户的报修单
     */
    IPage<RepairOrder> findUserOrders(
            Page<RepairOrder> page,
            @Param("userId") Long userId,
            @Param("status") Integer status
    );

    /**
     * 分页查询维修员的任务
     */
    IPage<RepairOrder> findStaffTasks(
            Page<RepairOrder> page,
            @Param("assigneeId") Long assigneeId,
            @Param("status") Integer status
    );

    /**
     * 统计用户各状态工单数量 - SQL聚合优化
     */
    Map<String, Integer> countByStatus(@Param("userId") Long userId);

    /**
     * 统计维修员各状态任务数量 - SQL聚合优化
     */
    Map<String, Integer> countByStatusForStaff(@Param("staffId") Long staffId);

    /**
     * 查询工单详情（关联查询优化N+1问题）
     */
    Map<String, Object> selectOrderDetailById(@Param("orderId") Long orderId);

    /**
     * 统计各分类工单数量
     */
    java.util.List<java.util.Map<String, Object>> countByCategory();

    /**
     * 统计各位置工单数量
     */
    java.util.List<java.util.Map<String, Object>> countByLocation();

    /**
     * 分页查询所有工单(管理员)
     */
    Page<java.util.Map<String, Object>> findAllOrders(
            Page<java.util.Map<String, Object>> page,
            @Param("status") Integer status,
            @Param("categoryId") Long categoryId
    );

    /**
     * 统计所有工单各状态数量(管理员)
     */
    Map<String, Integer> countAllByStatus();
}