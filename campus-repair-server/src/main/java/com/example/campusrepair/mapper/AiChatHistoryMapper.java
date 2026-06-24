package com.example.campusrepair.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.example.campusrepair.entity.AiChatHistory;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;
import org.apache.ibatis.annotations.Select;

import java.util.List;

/**
 * AI对话历史Mapper接口
 */
@Mapper
public interface AiChatHistoryMapper extends BaseMapper<AiChatHistory> {

    /**
     * 根据会话ID查询对话历史(按时间升序)
     */
    @Select("SELECT * FROM ai_chat_history WHERE session_id = #{sessionId} ORDER BY create_time ASC")
    List<AiChatHistory> findBySessionId(@Param("sessionId") String sessionId);

    /**
     * 根据用户ID查询最近的对话历史
     */
    @Select("SELECT * FROM ai_chat_history WHERE user_id = #{userId} ORDER BY create_time DESC LIMIT #{limit}")
    List<AiChatHistory> findRecentByUserId(@Param("userId") Long userId, @Param("limit") int limit);
}