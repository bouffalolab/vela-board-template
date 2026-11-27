# BL Vela SDK 客户板级仓库模板

用这个模板新建客户自己的板级仓库。板级代码留在客户仓库里，不需要提交到 `vela-vendor-bouffalolab`。仓库用 repo 挂到 BL Vela SDK 树的 `vendor/<客户名>/` 下，复用 SDK 的芯片层、板级公共代码、链接脚本和固件后处理，这些都不复制。

示例板 `acme-kit` 是一块最小的 BL616CL 板，只有 UART0 控制台和 nsh。

完整的接入说明见 SDK 文档《[BL616CL 客户板级仓库接入](https://github.com/bouffalolab/vela-vendor-bouffalolab/blob/trunk/docs/bl616cl-customer-board.md)》。

## 目录

```
boards/bl616cl/acme-kit/            示例板
examples/product-manifest/          客户 manifest 仓库示例：default.xml、acme.xml
examples/local_manifests-acme.xml   在已有的 SDK 工作区里联调用
rename-board.sh                     把示例板改成自己的客户名和板名
```

## 1. 新建仓库并改名

在 GitHub 上点 **Use this template** 新建仓库，克隆到本地后执行：

```bash
./rename-board.sh foo foo-evb
```

脚本会把 `vendor/acme` 换成 `vendor/foo`，把板目录、源文件名、Kconfig 符号 `ARCH_BOARD_ACME_KIT`、固件头符号 `g_acme_kit_fw_header`，以及 defconfig 里的板路径和板名一起改掉。客户名只能用小写字母、数字和 `-`。板名也一样，而且要以小写字母开头，因为它会成为文件名和 C 标识符的一部分。只改客户名、保留板名时，板名写 `acme-kit`，即 `./rename-board.sh foo acme-kit`。改完用 `git status` 检查一遍。脚本只能在没改过名的模板上运行，再运行一次会报错退出、不改文件；要换名字，先用 git 把仓库恢复到模板原样。

板名在整个 SDK 树里要唯一。同名的板会共用 `cmake_out/<板名>_<配置>`。

## 2. 按硬件修改

| 文件 | 要改什么 |
|---|---|
| `src/<板>_board.c` | 在 `bl616cl_board_initialize()` 里注册本板接线相关的外设。只用 UART0 控制台时，这个函数可以为空。 |
| `src/<板>_fw_header.c` | 固件头里的 flash 和时钟参数，要和实际硬件一致。 |
| `config/` | boot2、分区表和 factory dts。文件要求见 SDK 文档第 2 节；SDK 更新 boot2 后，从 SDK 的板级 `config/` 同步过来。 |
| `configs/nsh/defconfig` | 不要手改，用 `./vela menuconfig <板>/nsh` 修改。 |

## 3. 挂进 SDK 树

推荐建一个客户自己的 manifest 仓库，示例在 `examples/product-manifest/`：
- `default.xml` 先 include SDK 锁文件，再 include `acme.xml`；
- `acme.xml` 声明客户的 remote 和本仓库：`path` 写 `vendor/<客户名>`，`revision` 写完整 SHA；
- SDK 锁文件 `sdk/bl-vela-sdk-linux.lock.xml` 不在模板里，要按 SDK 文档 4.1 节从对应版本的 SDK 导出。

只想在已有的 SDK 工作区里试一下时，把 `examples/local_manifests-acme.xml` 按自己的仓库改好，放进 `.repo/local_manifests/`，再执行 `repo sync`。

## 4. 构建和烧录

```bash
./vela build foo-evb/nsh
./vela flash foo-evb/nsh --port /dev/ttyUSB0
```

SDK 的 `vela-vendor-bouffalolab` 里要有 `cmake/bl616cl_board.cmake`。

## 已验证的范围

- 主机：Linux x86_64；
- 配置：`nsh`；
- 硬件：Ai-M64P-32S-Kit。

Wi-Fi、BLE 和其他外设需要自己在板上验证。

## 许可

Apache-2.0，见 `LICENSE`。

`config/boot2_bl616cl_isp_release_v8.2.2.bin` 取自 [bouffalo_sdk](https://github.com/bouffalolab/bouffalo_sdk) v2.3.39 的 `bsp/board/bl616cldk/config/`，和 BL Vela SDK 两块板用的是同一个文件，按 bouffalo_sdk 的 Apache-2.0 许可再分发。
