---
name: ruanyf-weekly-contributor
description: Prepare and submit open-source, tool, website, article, or project recommendations to ruanyf/weekly GitHub Issues. Use this skill whenever the user asks to投稿、推荐项目、写开源自荐、提交阮一峰周刊 Issue，或需要参考 weekly Issue 标题格式；inspect recent issue titles with the client-side gh CLI, produce a polished Chinese Markdown draft, wait for explicit user approval, and only then create the public Issue with gh.
compatibility: Requires the GitHub CLI (gh) installed on the user's client and an authenticated GitHub account with permission to create Issues in ruanyf/weekly.
---

# ruanyf Weekly Contributor

帮助用户准备并投稿到 [ruanyf/weekly Issues](https://github.com/ruanyf/weekly/issues)。这个 Skill 的核心是把“写得像周刊投稿”与“受控地公开发布”分成两个阶段：先生成可审核的草稿，用户明确批准后再执行 `gh issue create`。

## 适用场景

当用户提到以下任一需求时使用本 Skill：

- 给阮一峰周刊投稿
- 写一个开源自荐、工具自荐、网站自荐或文章自荐 Issue
- 参考 `ruanyf/weekly` 的标题格式
- 使用 `gh` 向 `ruanyf/weekly` 创建 Issue
- 审核投稿文案后再发布

## 重要边界

投稿 Issue 是公开的、代表用户发言的外部操作。始终遵守以下顺序：

1. 先查看近期 Issue 的标题风格。
2. 再向用户收集或确认项目事实，并生成标题与正文草稿。
3. 把完整草稿展示给用户，明确等待审核。
4. 只有用户明确表示“批准发布”“确认提交”“可以发了”等同义意思后，才运行 `gh issue create`。
5. 如果用户修改了标题或正文，必须重新展示最终稿，并重新获得明确批准。

“帮我写”“准备一下”“看看效果”不等于批准发布。不要在用户审核前运行任何会创建公开 Issue 的命令。

## 工具要求

所有 GitHub 操作使用用户客户端上的 `gh`，不要改用浏览器自动化或未授权的 HTTP API。

先检查：

```bash
command -v gh
gh --version
gh auth status --hostname github.com
```

如果 `gh` 未安装或未登录，停止在“草稿阶段”，告诉用户如何处理；不要尝试保存、索取或猜测密码、Token、OTP 等凭据。

## 工作流

### 1. 读取近期标题风格

使用 `gh issue list` 读取公开的近期 Issue，重点观察标题前缀、项目名位置、破折号/冒号用法和一句话卖点长度：

```bash
gh issue list \
  --repo ruanyf/weekly \
  --state open \
  --limit 30 \
  --json number,title,url,author,createdAt \
  --jq '.[] | "#\(.number) \(.title) — \(.url)"'
```

标题应简洁、具体、可扫描。优先使用近期实际存在的前缀，例如：

- `【开源自荐】项目名：一句话说明核心能力`
- `【工具自荐】工具名：一句话说明使用场景`
- `【网站自荐】网站名：一句话说明解决的问题`
- `【文章自荐】文章标题：一句话说明主题`

不要机械复制单个 Issue 的标点；以最近一批标题的共同风格为准。

### 2. 收集事实

优先使用用户直接提供的信息。至少确认：

- 项目或文章名称
- GitHub、官网或文章链接
- 一句话定位
- 2–6 个真实亮点
- 目标用户或典型使用场景
- 开源协议、部署方式或技术栈（只有用户确认或公开资料明确写出时才填写）

不要杜撰 Star 数、用户数、性能、奖项、融资、媒体报道或“最强/唯一”等无法核实的宣传性结论。可以建议用户补充缺失事实，但不应为了完整而编造。

### 3. 生成审核稿

使用 `templates/issue-template.md` 作为结构参考。默认输出：

1. 推荐标题
2. 完整 Markdown 正文
3. 需要用户确认或补充的事实清单（如有）
4. 预计提交的目标仓库：`ruanyf/weekly`

推荐正文保持短小，通常包括：项目简介、项目链接、在线体验/文章链接、主要特点、适用场景和礼貌收尾。不要添加与项目无关的长篇背景。

### 4. 等待明确批准

向用户展示最终标题和正文，并明确说明：提交后内容会公开出现在 GitHub `ruanyf/weekly` Issue 列表中。

只有收到明确批准后才能继续，例如：

- “确认提交”
- “批准发布”
- “可以发了”
- “按这个投稿”

如果用户只提出修改意见，先修改并重新展示完整最终稿。

### 5. 使用 `gh` 创建 Issue

将正文写入临时 Markdown 文件，然后调用配套脚本。脚本还会再次要求 `--confirm`，形成命令层面的最后一道保护：

```bash
scripts/submit_issue.sh \
  --repo ruanyf/weekly \
  --title '【开源自荐】示例项目：一句话说明核心能力' \
  --body-file /path/to/approved-body.md \
  --confirm
```

如果需要只检查参数而不发帖：

```bash
scripts/submit_issue.sh \
  --repo ruanyf/weekly \
  --title '测试标题' \
  --body-file /path/to/body.md \
  --dry-run
```

不要使用 `--confirm` 代替用户审核。`--confirm` 只能在用户已经明确批准最终稿后使用。

### 6. 回报结果

成功后向用户返回：

- 已提交说明
- Issue URL
- 实际标题
- 如有必要，提醒用户可以继续关注评论或编辑内容

如果命令失败，说明失败原因并保留草稿；不要自动重试创建 Issue，以免产生重复投稿。

## 推荐输出格式

审核阶段可以使用下面的结构：

```markdown
## 投稿标题

【开源自荐】项目名：一句话说明核心能力

## 投稿正文

完整 Markdown 正文……

## 提交前确认

- 目标仓库：`ruanyf/weekly`
- 发布后公开：是
- 等待用户确认：是
```

## 资源

- 投稿模板：`templates/issue-template.md`
- 投稿脚本：`scripts/submit_issue.sh`
- 示例草稿：`examples/codia.md`
- 测试用例：`evals/evals.json`
