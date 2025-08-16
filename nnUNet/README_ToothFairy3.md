# ToothFairy3 数据集处理指南

## 概述

本指南将帮助你在 nnU-Net v2 框架中处理 ToothFairy3 数据集，包括安装、数据准备、预处理和训练等完整流程。

## 1. 环境安装

### 1.1 安装 nnU-Net v2

```bash
cd nnUNet
pip install -e .
```

### 1.2 安装 wandb（可选，用于训练监控）

```bash
pip install wandb
```

### 1.3 设置环境变量

```bash
# 在 nnUNet 目录下设置环境变量
export nnUNet_raw=$(pwd)/data/nnUNet_raw
export nnUNet_preprocessed=$(pwd)/data/nnUNet_preprocessed
export nnUNet_results=$(pwd)/data/nnUNet_results
```

## 2. 数据集准备

### 2.1 下载数据集

从以下链接下载数据集：
- [ToothFairy3.zip]
- [Dataset532_TF532.zip](https://drive.google.com/file/d/1ezi-EmckBzzgSfoMPLZqdBoDdU93Mqad/view?usp=drive_link)

### 2.2 解压和整理数据

1. 解压两个压缩包
2. 将 `ToothFairy3` 的 `imagesTr` 子目录复制到 `Dataset532_TF532` 目录之下
3. 确保最终目录结构如下：

```
data/nnUNet_raw/Dataset532_TF532/
├── dataset.json
├── imagesTr
│   ├── la_003_0000.nii.gz
│   ├── la_004_0000.nii.gz
│   ├── ...
└── labelsTr
    ├── la_003.nii.gz
    ├── la_004.nii.gz
    ├── ...
```

## 3. 数据预处理

### 3.1 运行预处理命令

```bash
nnUNetv2_plan_and_preprocess -d 532 -c 3d_fullres
```

这个命令将：
- 分析数据集特征
- 生成实验计划
- 执行数据预处理
- 创建训练所需的文件

### 3.2 预处理输出

预处理完成后，你将在 `nnUNet_preprocessed` 目录下看到：
- `Dataset532_TF532` 文件夹
- 包含预处理后的图像和标签
- 实验计划文件

## 4. 训练配置

### 4.1 使用训练脚本

我们提供了一个训练脚本 `train.sh` 来简化训练过程：

```bash
# 给脚本添加执行权限
chmod +x train.sh

# 运行训练脚本
./train.sh
```

### 4.2 训练脚本说明

`train.sh` 脚本内容：

```bash
CUDA_VISIBLE_DEVICES=0 nnUNetv2_train 532 3d_fullres 0 &
CUDA_VISIBLE_DEVICES=1 nnUNetv2_train 532 3d_fullres 1 &
CUDA_VISIBLE_DEVICES=2 nnUNetv2_train 532 3d_fullres 2 &
CUDA_VISIBLE_DEVICES=3 nnUNetv2_train 532 3d_fullres 3 &
CUDA_VISIBLE_DEVICES=4 nnUNetv2_train 532 3d_fullres 4 &
wait
```

**关键参数说明：**
- `532`: 数据集ID (Dataset532_TF532)
- `3d_fullres`: 配置名称 (3D全分辨率)
- `0,1,2,3,4`: 5折交叉验证的折数
- `CUDA_VISIBLE_DEVICES=X`: 指定使用的GPU设备
- `&`: 后台运行
- `wait`: 等待所有训练进程完成

**训练策略：**
- 同时训练5个模型（5折交叉验证）
- 每个模型使用不同的GPU设备
- 所有模型训练完成后自动结束

## 5. 训练监控（可选）

### 5.1 安装和登录 wandb

如果安装了 wandb，训练过程将自动同步到 Weights & Biases 平台：

```bash
# 安装 wandb
pip install wandb

# 登录到你的 wandb 账户
wandb login
```

### 5.2 自动记录的指标

训练过程中你将看到以下指标实时同步到 wandb 平台：

**训练指标：**
- `train_losses`: 训练损失
- `val_losses`: 验证损失
- `mean_fg_dice`: 平均前景 Dice 分数
- `ema_fg_dice`: 指数移动平均 Dice 分数
- `dice_per_class_or_region`: 每个类别/区域的 Dice 分数
- `lrs`: 学习率
- `epoch_time_seconds`: 每轮训练时间

**配置信息：**
- 数据集名称和配置
- 网络架构参数
- 训练超参数
- 设备信息
- 网络参数数量统计

**验证指标：**
- 验证完成状态
- 平均验证 Dice 分数

### 5.3 环境变量设置（可选）

你可以设置以下环境变量来自定义 wandb 行为：

```bash
export WANDB_PROJECT="your_project_name"  # 设置项目名称
export WANDB_ENTITY="your_username"       # 设置用户名/团队名
export WANDB_MODE="online"                # 设置模式（online/offline）
```


---

**注意**: 本指南基于 nnU-Net v2 框架，确保使用最新版本以获得最佳性能和功能支持。
