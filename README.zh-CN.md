# 基于非线性动力学与 RNA 密码学的人脸图像加密方案

[English](README.md) | [论文 PDF](docs/paper/A%20Face%20Image%20Encryption%20Scheme%20Based%20on%20Nonlinear%20Dynamics%20and%20RNA%20Cryptography.pdf) | [算法说明](docs/ALGORITHM.md) | [安全边界](docs/SECURITY.md) | [文件梳理](docs/PROJECT_AUDIT.zh-CN.md)

本仓库是论文 *A Face Image Encryption Scheme Based on Nonlinear Dynamics and RNA Cryptography*（Cryptography, 2025, 9(3), 57）的 MATLAB 研究实现。它针对已裁剪的人脸 RGB 区域，采用明文相关的四维非退化离散时间混沌系统（4D-NDS）、混沌控制的块置乱、动态 RNA 编码与运算，以及比特平面扩散完成加密。

> 本项目用于论文复现与密码分析研究，不能替代经过审查的、带认证的生产级加密方案。

## 项目内容

- 按论文四个加密阶段实现的模块化、可逆 MATLAB 代码。
- 带输入校验的加密/解密接口，以及稳定的密钥材料元数据。
- 无外部数据依赖的往返正确性测试和可视化示例。
- 随附论文 PDF、引用元数据、算法适配说明和明确的安全边界文档。

论文使用 MTCNN 检测人脸，但原始仓库并未提供检测器代码、模型权重或推理依赖。因此，本项目仅接收已经裁剪好的人脸 ROI。请在你的应用中使用 MTCNN 或其他检测器获得 ROI，并保证其高和宽均能被 4 整除。

## 运行环境

- 需启用 Java 虚拟机的 MATLAB，建议 MATLAB R2022b 或更高版本。
- 加密核心与测试无需额外 MATLAB 工具箱。
- 示例使用 `imshow` 展示图像；图像处理工具箱有助于显示，但非加密/解密必需。

## 快速开始

克隆或下载仓库后，在 MATLAB 中运行以下测试：

```matlab
cd('A-Face-Image-Encryption-Scheme-Based-on-Nonlinear-Dynamics-and-RNA-Cryptography')
run('tests/test_round_trip.m')
```

对人脸 ROI 加密并立即验证恢复结果：

```matlab
addpath('src')
faceRoi = imread('assets/example-face.tiff');

[cipherImage, keyMaterial] = encrypt_face_image(faceRoi);
recoveredFace = decrypt_face_image(cipherImage, keyMaterial);

assert(isequal(faceRoi, recoveredFace));
imwrite(cipherImage, 'cipher-face.png');
save('face-key-material.mat', 'keyMaterial');  % 请独立保存并妥善保护。
```

后续解密时，载入与本次加密匹配的 `keyMaterial`，并使用没有经过格式转换的密文图像：

```matlab
load('face-key-material.mat', 'keyMaterial');
cipherImage = imread('cipher-face.png');
faceRoi = decrypt_face_image(cipherImage, keyMaterial);
```

请仅使用无损图像格式。JPEG 压缩会改变像素字节，导致无法精确解密。

## 接口说明

| 函数 | 用途 |
| --- | --- |
| `encrypt_face_image(faceImage, blockSize)` | 加密 `H x W x 3` 的 `uint8` 人脸 ROI。默认块大小为 `4`，返回密文和解密必需的 `keyMaterial` 结构体。 |
| `decrypt_face_image(cipherImage, keyMaterial)` | 逆转全部流程并恢复原始 RGB 字节。元数据必须与对应加密调用一致。 |
| `tests/test_round_trip` | 生成确定性的 RGB 测试数据，并验证加密/解密后的字节完全一致。 |
| `examples/demo_round_trip` | 展示仓库内示例人脸 ROI、密文和恢复图像。 |

`keyMaterial` 包含明文相关的 SHA-256 摘要、图像尺寸、算法版本和块大小。解密时必须用它重新生成混沌序列。请将其视为敏感密钥材料，不要与未受保护的密文放在一起。

## 目录结构

```text
src/                         公共 MATLAB 接口
src/private/                 四阶段加密实现与辅助函数
examples/demo_round_trip.m   可视化调用示例
tests/test_round_trip.m      独立的正确性测试
assets/                      一张历史示例人脸 ROI
docs/                        算法说明、安全边界和论文 PDF
CITATION.cff                 机器可读的论文引用信息
```

原有 `code/` 目录包含一个巨型脚本、编辑器备份、重复压缩包、未使用的二维混沌映射、未接入加密流程的启发式人脸检测实验，以及 77 张没有可复现实验清单的测试图。现已清理或缩减为一张有说明的示例图，并以维护中的源码目录替代。论文说明其实验图像来自 USC-SIPI 图像数据库；如需完整评测数据集，请从其权威来源下载，并在再分发前核验对应条款。

## 算法与修正

维护后的代码采用论文中的 4D-NDS 构造，而不是旧脚本中未接入论文流程的二维映射。实现还修正了 RNA 运算规则的索引遗漏、单平面变换缺失的显式逆操作、存在碰撞的块控制索引，并将最后阶段不能保证双射的取模位置映射替换为排序后的混沌置换。这些调整保留了原方案的核心阶段，同时使流程可审计、可验证并能精确逆转。具体兼容性决定见[算法说明](docs/ALGORITHM.md)。

## 安全与负责任使用

往返测试仅能说明功能正确，不能证明该方案能够抵抗已知明文、选择明文、统计或实现攻击，也不能证明其密码学安全性。该方案未提供认证、随机数/nonce 协议、密钥交换或独立安全审计。请勿用于生产环境中的生物特征、医疗、金融或身份数据；应使用经充分审查的 AEAD 实现，例如 AES-GCM 或 ChaCha20-Poly1305。完整说明请见[安全边界](docs/SECURITY.md)。

## 引用

如果本实现或随附方法对你的研究有帮助，请引用：

```bibtex
@article{cheng2025face,
  title   = {A Face Image Encryption Scheme Based on Nonlinear Dynamics and RNA Cryptography},
  author  = {Cheng, Xiyuan and Cheng, Tiancong and Yang, Xinyu and Cheng, Wenbin and Lin, Yiting},
  journal = {Cryptography},
  volume  = {9},
  number  = {3},
  pages   = {57},
  year    = {2025},
  doi     = {10.3390/cryptography9030057}
}
```

## 许可证

源代码采用 [Apache License 2.0](LICENSE)。仓库内论文为作者开放获取文章，按其注明的 CC BY 4.0 条款分发。向派生项目添加任何外部图像或模型前，请先核验其许可证。

## 版本说明

本开源代码受人员变动、实验室搬迁、设备损坏等多种因素影响，代码版本可能存在细微差异，代码可能为早期 Demo 版本或迭代修复过程中的中间版本，但项目对应的核心思想与实现方法保持一致。
