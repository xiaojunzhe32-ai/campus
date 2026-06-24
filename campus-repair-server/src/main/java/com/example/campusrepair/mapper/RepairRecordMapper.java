package com.example.campusrepair.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.example.campusrepair.entity.RepairRecord;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;
import org.apache.ibatis.annotations.Select;
import java.util.List;

/**
 * 维修记录Mapper接口
 */
@Mapper
public interface RepairRecordMapper extends BaseMapper<RepairRecord> {

    @Select("SELECT * FROM repair_record WHERE order_id = #{orderId} ORDER BY create_time")
    List<RepairRecord> findByOrderId(@Param("orderId") Long orderId);
}