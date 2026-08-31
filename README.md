<div align="center">

# MATLAB Image Studio

### MATLAB 图像处理工作台

**Interactive Image Processing GUI**

![MATLAB](https://img.shields.io/badge/MATLAB-App-E16737?logo=mathworks&logoColor=white)
![GUI](https://img.shields.io/badge/interface-desktop%20GUI-2563EB)
![Image Processing](https://img.shields.io/badge/domain-image%20processing-7C3AED)
![Local](https://img.shields.io/badge/runtime-local-0A7B83)

集图像变换、增强、滤波、边缘检测、形态学与阈值分割于一体的交互式桌面程序。

[文件说明](#文件) · [运行方法](#运行方法) · [功能概览](#已做功能) · [使用备注](#备注)

</div>

一个用 MATLAB 写的图像处理小程序，界面里可以打开图片、查看原图和处理结果，并对当前结果继续做处理。

## 文件

- `StartImageLab.m`：启动入口
- `ImageProcessingSystem.m`：主界面和主要回调函数
- `qtsu.m`：最大类间方差阈值分割函数

## 运行方法

把 MATLAB 当前文件夹切到本目录，然后运行：

```matlab
StartImageLab
```

## 已做功能

- 打开图片、保存结果、保存对比图
- 撤销、重做、恢复原图、把结果设为新的原图
- 旋转、缩放、镜像、裁剪
- 灰度化、反色、亮度调整、Gamma 校正、直方图均衡
- 添加噪声和常用滤波
- 边缘检测、形态学处理
- 自动阈值分割和手动阈值分割
- 直方图、通道查看、差异图、区域统计

## 备注

界面顶部放了常用按钮，切换左侧功能页时也可以直接保存、撤销和恢复。
