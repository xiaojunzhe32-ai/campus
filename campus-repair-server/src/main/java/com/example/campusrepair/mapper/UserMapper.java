package com.example.campusrepair.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.example.campusrepair.entity.User;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;
import org.apache.ibatis.annotations.Select;

/**
 * 用户Mapper接口
 */
@Mapper
public interface UserMapper extends BaseMapper<User> {

    @Select("SELECT * FROM sys_user WHERE username = #{username}")
    User findByUsername(@Param("username") String username);

    @Select("SELECT * FROM sys_user WHERE role = #{role}")
    java.util.List<User> findByRole(@Param("role") Integer role);

    @Select("SELECT COUNT(*) FROM sys_user WHERE role = #{role}")
    Integer countByRole(@Param("role") Integer role);
}