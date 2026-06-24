package com.example.campusrepair.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.example.campusrepair.entity.Rating;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;
import org.apache.ibatis.annotations.Select;

/**
 * 评价Mapper接口
 */
@Mapper
public interface RatingMapper extends BaseMapper<Rating> {

    @Select("SELECT * FROM repair_rating WHERE order_id = #{orderId}")
    Rating findByOrderId(@Param("orderId") Long orderId);

    @Select("SELECT AVG(score) FROM repair_rating WHERE staff_id = #{staffId}")
    Double getAverageScoreByStaffId(@Param("staffId") Long staffId);
}