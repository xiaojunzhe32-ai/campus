package com.example.campusrepair.controller;

import com.example.campusrepair.dto.response.Result;
import io.swagger.annotations.Api;
import io.swagger.annotations.ApiOperation;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;

import java.io.File;
import java.io.IOException;
import java.time.LocalDate;
import java.time.format.DateTimeFormatter;
import java.util.UUID;

/**
 * 文件上传控制器 - 核心业务模块B
 */
@Api(tags = "文件上传接口")
@RestController
@RequestMapping("/file")
public class FileController {

    @Value("${file.upload-path:./uploads/}")
    private String uploadPath;

    @Value("${file.image-url-prefix:/uploads/}")
    private String imageUrlPrefix;

    /**
     * 上传图片
     */
    @ApiOperation("上传图片")
    @PostMapping("/upload")
    public Result<String> uploadImage(@RequestParam("file") MultipartFile file) {
        if (file == null || file.isEmpty()) {
            return Result.error("请选择要上传的文件");
        }

        // 检查文件类型
        String contentType = file.getContentType();
        if (contentType == null || !contentType.startsWith("image/")) {
            return Result.error("只能上传图片文件");
        }

        // 检查文件大小 (最大10MB)
        if (file.getSize() > 10 * 1024 * 1024) {
            return Result.error("图片大小不能超过10MB");
        }

        // 生成文件名
        String originalFilename = file.getOriginalFilename();
        String extension = originalFilename != null && originalFilename.contains(".")
                ? originalFilename.substring(originalFilename.lastIndexOf("."))
                : ".jpg";
        String newFilename = UUID.randomUUID().toString().replace("-", "") + extension;

        // 按日期创建目录
        String datePath = LocalDate.now().format(DateTimeFormatter.ofPattern("yyyy/MM/dd"));
        String targetDir = uploadPath + datePath + "/";

        // 创建目录
        File dir = new File(targetDir);
        if (!dir.exists()) {
            dir.mkdirs();
        }

        // 保存文件
        File targetFile = new File(targetDir + newFilename);
        try {
            file.transferTo(targetFile);
        } catch (IOException e) {
            return Result.error("文件上传失败: " + e.getMessage());
        }

        // 返回URL
        String imageUrl = imageUrlPrefix + datePath + "/" + newFilename;
        return Result.success("上传成功", imageUrl);
    }
}