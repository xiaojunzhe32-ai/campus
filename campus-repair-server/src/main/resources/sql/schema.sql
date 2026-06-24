-- 校园报修系统数据库建表脚本
-- 符合课程要求：≥3张核心表、索引、知识库表

-- 1. 用户表 (sys_user)
CREATE TABLE IF NOT EXISTS sys_user (
    id BIGINT PRIMARY KEY AUTO_INCREMENT COMMENT '用户ID',
    username VARCHAR(50) UNIQUE NOT NULL COMMENT '用户名/学号/工号',
    password VARCHAR(255) NOT NULL COMMENT '密码(BCrypt加密)',
    real_name VARCHAR(50) COMMENT '真实姓名',
    phone VARCHAR(20) COMMENT '联系电话',
    role TINYINT DEFAULT 0 COMMENT '角色(0学生/1维修员/2管理员)',
    avatar_url VARCHAR(255) COMMENT '头像URL',
    dormitory VARCHAR(100) COMMENT '宿舍楼栋',
    room_number VARCHAR(20) COMMENT '房间号',
    status TINYINT DEFAULT 1 COMMENT '状态(0禁用/1正常)',
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    update_time DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    INDEX idx_username (username),
    INDEX idx_role (role)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='用户表';

-- 2. 报修分类表 (repair_category)
CREATE TABLE IF NOT EXISTS repair_category (
    id BIGINT PRIMARY KEY AUTO_INCREMENT COMMENT '分类ID',
    name VARCHAR(50) NOT NULL COMMENT '分类名称',
    description VARCHAR(200) COMMENT '分类描述',
    sort_order INT DEFAULT 0 COMMENT '排序',
    status TINYINT DEFAULT 1 COMMENT '状态(0禁用/1正常)',
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='报修分类表';

-- 3. 报修工单表 (repair_order) - 核心业务表A
CREATE TABLE IF NOT EXISTS repair_order (
    id BIGINT PRIMARY KEY AUTO_INCREMENT COMMENT '工单ID',
    order_no VARCHAR(32) UNIQUE NOT NULL COMMENT '工单编号',
    user_id BIGINT NOT NULL COMMENT '报修人ID',
    category_id BIGINT NOT NULL COMMENT '分类ID',
    dormitory VARCHAR(100) NOT NULL COMMENT '宿舍楼栋',
    room_number VARCHAR(20) NOT NULL COMMENT '房间号',
    contact_phone VARCHAR(20) NOT NULL COMMENT '联系电话',
    title VARCHAR(100) COMMENT '报修标题',
    description TEXT NOT NULL COMMENT '问题描述',
    images VARCHAR(1000) COMMENT '图片URL(JSON数组)',
    priority TINYINT DEFAULT 1 COMMENT '优先级(1低/2中/3高/4紧急)',
    status TINYINT DEFAULT 0 COMMENT '状态(0待处理/1已接单/2维修中/3已完成/4已关闭/5已驳回)',
    assignee_id BIGINT COMMENT '维修员ID',
    assign_time DATETIME COMMENT '接单时间',
    estimated_time DATETIME COMMENT '预计完成时间',
    complete_time DATETIME COMMENT '完成时间',
    repair_result TEXT COMMENT '维修结果说明',
    rejection_reason VARCHAR(500) COMMENT '驳回原因',
    rating TINYINT COMMENT '评价(1-5星)',
    feedback VARCHAR(500) COMMENT '用户反馈',
    is_deleted TINYINT DEFAULT 0 COMMENT '是否删除(0否/1是)',
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    update_time DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    INDEX idx_order_no (order_no),
    INDEX idx_user_id (user_id),
    INDEX idx_status (status),
    INDEX idx_assignee_id (assignee_id),
    INDEX idx_create_time (create_time)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='报修工单表';

-- 4. 维修记录表 (repair_record) - 核心业务表B
CREATE TABLE IF NOT EXISTS repair_record (
    id BIGINT PRIMARY KEY AUTO_INCREMENT COMMENT '记录ID',
    order_id BIGINT NOT NULL COMMENT '工单ID',
    operator_id BIGINT NOT NULL COMMENT '操作人ID',
    action VARCHAR(50) NOT NULL COMMENT '操作类型(接单/出发/到达/完成等)',
    content VARCHAR(500) COMMENT '操作说明',
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '操作时间',
    INDEX idx_order_id (order_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='维修记录表';

-- 5. 评价表 (repair_rating)
CREATE TABLE IF NOT EXISTS repair_rating (
    id BIGINT PRIMARY KEY AUTO_INCREMENT COMMENT '评价ID',
    order_id BIGINT NOT NULL COMMENT '工单ID',
    student_id BIGINT NOT NULL COMMENT '学生ID',
    staff_id BIGINT NOT NULL COMMENT '维修员ID',
    score TINYINT NOT NULL COMMENT '评分(1-5)',
    comment VARCHAR(1000) COMMENT '评价内容',
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '评价时间',
    INDEX idx_order_id (order_id),
    INDEX idx_staff_id (staff_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='评价表';

-- 6. 维修知识库表 (repair_knowledge) - AI知识库(课程评分项)
CREATE TABLE IF NOT EXISTS repair_knowledge (
    id BIGINT PRIMARY KEY AUTO_INCREMENT COMMENT '知识ID',
    category VARCHAR(50) NOT NULL COMMENT '分类(水电/门窗/网络等)',
    question VARCHAR(500) NOT NULL COMMENT '问题标题',
    answer TEXT NOT NULL COMMENT '解决方案',
    keywords VARCHAR(200) COMMENT '关键词(逗号分隔)',
    view_count INT DEFAULT 0 COMMENT '浏览次数',
    helpful_count INT DEFAULT 0 COMMENT '有用次数',
    status TINYINT DEFAULT 1 COMMENT '状态(0禁用/1正常)',
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    INDEX idx_category (category)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='维修知识库表';

-- 7. 通知消息表 (sys_notification) - 核心业务表B
CREATE TABLE IF NOT EXISTS sys_notification (
    id BIGINT PRIMARY KEY AUTO_INCREMENT COMMENT '通知ID',
    user_id BIGINT NOT NULL COMMENT '接收人ID',
    title VARCHAR(100) NOT NULL COMMENT '标题',
    content VARCHAR(500) NOT NULL COMMENT '内容',
    type TINYINT NOT NULL COMMENT '类型(1系统/2工单/3AI)',
    is_read TINYINT DEFAULT 0 COMMENT '是否已读(0未读/1已读)',
    related_id BIGINT COMMENT '关联业务ID',
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    INDEX idx_user_id (user_id),
    INDEX idx_is_read (is_read)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='通知消息表';

-- 8. 工单图片表 (repair_order_image)
CREATE TABLE IF NOT EXISTS repair_order_image (
    id BIGINT PRIMARY KEY AUTO_INCREMENT COMMENT '图片ID',
    order_id BIGINT NOT NULL COMMENT '工单ID',
    image_url VARCHAR(255) NOT NULL COMMENT '图片URL',
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '上传时间',
    INDEX idx_order_id (order_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='工单图片表';

-- 9. AI对话历史表 (ai_chat_history)
CREATE TABLE IF NOT EXISTS ai_chat_history (
    id BIGINT PRIMARY KEY AUTO_INCREMENT COMMENT '记录ID',
    session_id VARCHAR(50) NOT NULL COMMENT '会话ID',
    user_id BIGINT COMMENT '用户ID',
    question TEXT NOT NULL COMMENT '用户问题',
    answer TEXT NOT NULL COMMENT 'AI回答',
    intent_type VARCHAR(20) COMMENT '意图类型(repair/query/consult)',
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '对话时间',
    INDEX idx_session_id (session_id),
    INDEX idx_user_id (user_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='AI对话历史表';