package com.example.campusrepair.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.example.campusrepair.entity.Notification;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;
import org.apache.ibatis.annotations.Select;
import org.apache.ibatis.annotations.Update;
import java.util.List;

/**
 * 通知Mapper接口
 */
@Mapper
public interface NotificationMapper extends BaseMapper<Notification> {

    @Select("SELECT * FROM sys_notification WHERE user_id = #{userId} ORDER BY create_time DESC")
    List<Notification> findByUserId(@Param("userId") Long userId);

    @Select("SELECT COUNT(*) FROM sys_notification WHERE user_id = #{userId} AND is_read = 0")
    Integer countUnread(@Param("userId") Long userId);

    @Update("UPDATE sys_notification SET is_read = 1 WHERE id = #{id}")
    void markAsRead(@Param("id") Long id);

    /**
     * 批量标记已读 - 优化性能
     */
    @Update("UPDATE sys_notification SET is_read = 1 WHERE user_id = #{userId} AND is_read = 0")
    void markAllAsReadByUserId(@Param("userId") Long userId);

    /**
     * 检查通知是否属于用户 - 权限校验
     */
    @Select("SELECT COUNT(*) FROM sys_notification WHERE id = #{id} AND user_id = #{userId}")
    Integer checkOwnership(@Param("id") Long id, @Param("userId") Long userId);
}