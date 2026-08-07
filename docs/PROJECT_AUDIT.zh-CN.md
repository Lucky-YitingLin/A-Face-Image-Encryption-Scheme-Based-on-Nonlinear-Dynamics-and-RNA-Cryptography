# 项目文件梳理记录

本记录说明本次仓库整理后的保留、替换与移除范围，避免将历史实验文件误认为当前实现。

| 原始内容 | 处理结果 | 原因 |
| --- | --- | --- |
| 根目录论文 PDF | 移至 `docs/paper/` | 将论文资源与代码、文档分层，并保留原文件。 |
| `code/main.m` | 替换为 `src/` 下模块化实现 | 原文件将脚本、重复局部函数和乱码注释混在一起，且实际调用二维映射，无法稳定解密。 |
| `code/main.asv` | 移除 | MATLAB 自动保存中间文件，不是可维护源码。 |
| `code/code.zip` | 移除 | 与源码树重复的压缩副本。 |
| `code/chaotic_2d.m` | 移除 | 未被论文 4D-NDS 方法使用，且函数输出数量与调用点不一致。 |
| `code/func_4D_Chaos.m` | 逻辑整合至 `src/private/derive_key_material.m` | 使用论文方程重新实现，并加入预分配、烧弃迭代和密钥材料校验。 |
| `code/hash.m` | 替换为 `src/private/sha256_image.m` | 旧文件是通用外部摘要帮助函数；当前实现只保留论文所需的 SHA-256，并明确字节序。 |
| `code/Face_recognition.m` | 移除 | 该形态学实验没有使用 MTCNN，也没有与加密流程相连，不能代表论文的人脸检测模块。 |
| `code/misc/` 的 77 张 TIFF | 移除；保留一张为 `assets/example-face.tiff` | 原始集合没有可复现实验清单和数据许可说明。保留的示例仅用于运行演示。 |
| 根目录 README | 重写，并新增 `README.zh-CN.md` | 提供安装、接口、数据、算法适配、安全边界、引用和许可证信息。 |

当前 MATLAB 源码只位于 `src/` 与 `src/private/`：

- `encrypt_face_image.m` 和 `decrypt_face_image.m` 是唯一公共 API。
- `derive_key_material.m` 实现明文摘要到 4D-NDS 序列的派生。
- 其余私有函数各自对应空间通道置换、单平面坐标变换、块置乱、值扩散、RNA 变换和比特扩散中的一个阶段。
- `examples/` 仅包含调用演示；`tests/` 仅包含可自动执行的往返正确性测试。

详见根目录 README、[算法说明](ALGORITHM.md)与[安全边界](SECURITY.md)。
