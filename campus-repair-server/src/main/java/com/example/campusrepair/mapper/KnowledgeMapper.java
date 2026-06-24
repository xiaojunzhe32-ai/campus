package com.example.campusrepair.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.example.campusrepair.entity.Knowledge;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;
import org.apache.ibatis.annotations.Select;
import org.apache.ibatis.annotations.Update;
import java.util.List;

/**
 * 知识库Mapper接口 - AI知识库检索
 */
@Mapper
public interface KnowledgeMapper extends BaseMapper<Knowledge> {

    /**
     * 根据分类查询知识
     */
    @Select("SELECT * FROM repair_knowledge WHERE category = #{category} AND status = 1")
    List<Knowledge> findByCategory(@Param("category") String category);

    /**
     * 根据关键词模糊搜索
     */
    List<Knowledge> searchByKeyword(@Param("keyword") String keyword);

    /**
     * 增加浏览次数
     */
    @Update("UPDATE repair_knowledge SET view_count = view_count + 1 WHERE id = #{id}")
    void incrementViewCount(@Param("id") Long id);

    /**
     * 增加有用次数
     */
    @Update("UPDATE repair_knowledge SET helpful_count = helpful_count + 1 WHERE id = #{id}")
    void incrementHelpfulCount(@Param("id") Long id);
}