# OpenClaw + OpenViking ContextEngine 预配置 ZIP 仓库

这个仓库是一个**可直接解压使用的预配置工作区**，目标是把 OpenViking 插件挂到 OpenClaw 的 `plugins.slots.contextEngine` 上。

## 这个 ZIP 里已经放好的东西

- `/.openclaw/extensions/openviking/`
  - 已经 vendored 进去的 OpenViking OpenClaw context-engine 插件源码。
  - 你可以用 `openclaw plugins install -l` 直接把它挂到 OpenClaw。
- `/.openviking/ov.conf.example.json`
  - 本地模式的 OpenViking 服务端配置模板。
- `/scripts/activate-local.sh`
  - 本地模式一键挂载脚本。
- `/scripts/activate-remote.sh`
  - 远程模式一键挂载脚本。
- `/scripts/render-ov-conf.py`
  - 用环境变量生成 `~/.openviking/ov.conf` 的脚本。
- `/scripts/install-openclaw-latest.sh`
  - 安装 OpenClaw 最新 stable 的辅助脚本。
- `/scripts/verify.sh`
  - 快速验证当前 slot 和插件状态。

## 你还需要自己提供的东西

这个 ZIP **不能替你内置以下内容**：

- 你的 Node / Python 运行环境
- 你的 OpenClaw 全局安装
- 你的 OpenViking 模型配置
- 你的 API Key / base URL / model 名称

这是因为这些内容跟你的机器、平台和供应商账号强绑定，不适合做成静态 ZIP 直接分发。

## 最快用法

### 方案 A：挂到本地 OpenViking

1. 进入仓库目录
2. 按需先安装 OpenClaw
3. 导出你自己的 VLM / Embedding 环境变量
4. 执行本地模式脚本

```bash
cd /path/to/this-repo
bash scripts/install-openclaw-latest.sh
# 如需 beta：OPENCLAW_CHANNEL=beta bash scripts/install-openclaw-latest.sh

export OPENVIKING_VLM_PROVIDER=openai
export OPENVIKING_VLM_API_KEY='你的VLM_KEY'
export OPENVIKING_VLM_API_BASE='https://api.openai.com/v1'
export OPENVIKING_VLM_MODEL='gpt-4.1-mini'

export OPENVIKING_EMBED_PROVIDER=openai
export OPENVIKING_EMBED_API_KEY='你的EMBED_KEY'
export OPENVIKING_EMBED_API_BASE='https://api.openai.com/v1'
export OPENVIKING_EMBED_MODEL='text-embedding-3-large'
export OPENVIKING_EMBED_DIMENSION='3072'

bash scripts/activate-local.sh
```

### 方案 B：挂到远端 OpenViking

```bash
cd /path/to/this-repo
bash scripts/install-openclaw-latest.sh
# 如需 beta：OPENCLAW_CHANNEL=beta bash scripts/install-openclaw-latest.sh

export OPENVIKING_BASE_URL='http://your-server:1933'
export OPENVIKING_API_KEY='你的OpenViking服务Key'
export OPENVIKING_AGENT_ID='default'

bash scripts/activate-remote.sh
```

## 激活成功后的期望结果

```bash
openclaw config get plugins.slots.contextEngine
```

输出应为：

```text
openviking
```

再执行：

```bash
bash scripts/verify.sh
```

## 常见路径

- 插件源码：`.openclaw/extensions/openviking`
- OpenViking 本地配置：`~/.openviking/ov.conf`
- OpenViking 本地日志：`~/.openviking/data/log/openviking.log`

## 备注

- 这个 ZIP 采用的是 **source-linked** 方式，不是把 ClawHub 下载产物原封不动塞进来。
- 插件源码已经 vendored 到仓库里，便于你审计、修改和二次开发。
- 如果你要完全走官方在线安装器路线，可以参考 OpenViking 仓库的 `ov-install` 流程；这个 ZIP 的目标是给你一个**离线可审计的本地源码工作区**。
