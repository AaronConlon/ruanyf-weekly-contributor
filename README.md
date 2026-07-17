# ruanyf-weekly-contributor

![ruanyf-weekly-contributor OG image](assets/og-image.png)

一个面向 Codex/Claude 的 Skill，用于准备并投稿到 [阮一峰的网络日志周刊](https://github.com/ruanyf/weekly) 的 GitHub Issues。

它覆盖从“参考近期标题风格”到“用户审核后使用 `gh` 创建公开 Issue”的完整流程，适用于开源项目、工具、网站、文章等类型的投稿。

## 特点

- 使用用户客户端上的 GitHub CLI：`gh`
- 通过 `gh issue list` 读取近期 Issue，参考真实标题风格
- 输出适合 `ruanyf/weekly` 的中文标题和 Markdown 正文
- 提供可复用的投稿格式模板
- 强制将“草稿审核”和“公开发布”分成两个阶段
- 只有用户明确批准后才允许运行 `gh issue create`
- 提供命令级 `--confirm` 安全门槛，降低误发风险
- 失败时保留草稿，不自动重试，避免重复投稿

## 目录结构

```text
.
├── SKILL.md                      # Skill 主指令
├── README.md                     # 项目说明
├── assets/
│   └── og-image.png              # GitHub/Open Graph 预览图（1200×630）
├── templates/
│   └── issue-template.md         # 投稿模板
├── scripts/
│   └── submit_issue.sh           # gh 投稿脚本
├── examples/
│   └── codia.md                  # 完整示例
└── evals/
    └── evals.json                # Skill 测试用例
```

## 环境要求

- macOS、Linux 或 Windows
- [GitHub CLI](https://cli.github.com/) `gh`
- 已登录 GitHub CLI：

```bash
gh auth login
gh auth status --hostname github.com
```

当前 Skill 只允许投稿到 `ruanyf/weekly`，避免误把投稿发到其他仓库。

## 安装 Skill

### 作为本地 Skill 使用

将本仓库目录复制到客户端的 Skill 目录，并保留目录名：

```bash
mkdir -p "$CODEX_HOME/skills"
cp -R /Users/aaron/repos/ruanyf-weekly-contributor \
  "$CODEX_HOME/skills/ruanyf-weekly-contributor"
```

如果使用 Claude Code，也可以把同一个目录放到项目的 `.claude/skills/` 下：

```bash
mkdir -p .claude/skills
cp -R /Users/aaron/repos/ruanyf-weekly-contributor \
  .claude/skills/ruanyf-weekly-contributor
```

安装后，用户可以直接说“给阮一峰周刊投稿”“写一个开源自荐 Issue”等自然语言请求触发 Skill。

## 标准工作流

### 1. 读取近期标题

```bash
gh issue list \
  --repo ruanyf/weekly \
  --state open \
  --limit 30 \
  --json number,title,url,author,createdAt \
  --jq '.[] | "#\(.number) \(.title) — \(.url)"'
```

Skill 会根据近期 Issue 选择合适的前缀，例如：

- `【开源自荐】`
- `【工具自荐】`
- `【网站自荐】`
- `【文章自荐】`

### 2. 生成投稿草稿

草稿通常包含：

1. 一句话项目定位
2. GitHub 仓库、官网或文章链接
3. 2–6 个真实特点
4. 适用人群或使用场景
5. 简短收尾

Skill 不会编造 Star 数、用户数、性能、奖项等未确认事实。

### 3. 用户审核

Skill 会先展示完整标题和正文。此时不会创建 Issue。

只有用户明确回复“确认提交”“批准发布”“可以发了”等同义表达后，才进入下一步。用户提出修改意见时，Skill 必须重新展示最终稿并等待确认。

### 4. 使用 gh 投稿

```bash
scripts/submit_issue.sh \
  --repo ruanyf/weekly \
  --title '【开源自荐】示例项目：一句话说明核心能力' \
  --body-file /tmp/ruanyf-weekly-body.md \
  --confirm
```

脚本底层执行：

```bash
gh issue create \
  --repo ruanyf/weekly \
  --title '...' \
  --body-file /tmp/ruanyf-weekly-body.md
```

`--confirm` 是脚本级保护，不代表用户已经批准。调用者仍必须先完成审核流程。

### 只做检查，不发布

```bash
scripts/submit_issue.sh \
  --repo ruanyf/weekly \
  --title '测试标题' \
  --body-file /tmp/body.md \
  --dry-run
```

`--dry-run` 只检查依赖和参数，不创建 Issue。

## 投稿模板

完整模板见 [`templates/issue-template.md`](templates/issue-template.md)。核心结构如下：

```markdown
推荐一个我开源的项目：{{项目名}}。

{{项目简介和核心价值。}}

项目地址：

- GitHub：{{链接}}
- 在线体验/官网：{{链接}}
- 文档：{{链接，可选}}

主要特点：

- {{真实特点 1}}
- {{真实特点 2}}
- {{真实特点 3}}

{{适用场景和简短收尾。}}
```

## 示例

Codia 的完整示例见 [`examples/codia.md`](examples/codia.md)。它展示了如何突出项目的 `llms.txt`、浏览器 playground、Render API 和自托管能力。

## 安全与隐私

- 不在文件、命令参数或输出中保存 GitHub Token、密码或 OTP。
- 不要求用户把凭据粘贴给 Skill。
- 不在审核前运行 `gh issue create`。
- 不自动接受用户未确认的标题、正文或链接变更。
- 不自动重试创建操作，避免重复公开 Issue。
- 投稿前检查链接和事实；Issue 发布后内容会对 GitHub 公开可见。

## 开发与验证

检查 Shell 脚本语法：

```bash
bash -n scripts/submit_issue.sh
```

检查脚本帮助：

```bash
scripts/submit_issue.sh --help
```

检查 Skill 元数据和测试用例：

```bash
sed -n '1,30p' SKILL.md
python3 -m json.tool evals/evals.json >/dev/null
```

测试用例位于 [`evals/evals.json`](evals/evals.json)，覆盖草稿生成、审核门槛和批准后的正式提交三个阶段。

## License

本仓库未附带额外许可证。若要公开发布或分发，请根据你的使用场景补充 License。
