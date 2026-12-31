---
title: 博客开张：Hello World
date: 2026-12-31 12:30:00
tags:
  - 随笔
categories:
  - 起步
cover: https://bu.dusays.com/2022/12/14/639976387195d.jpg
---

博客正式开张。基于 Hexo + Butterfly 主题，托管在 GitHub Pages，写作流程是 Markdown 写完 push，GitHub Actions 自动构建发布。

## 这里会写什么

- 漏洞挖掘与渗透测试笔记
- 红队工具开发与自动化
- 安全 Agent / LLM 安全应用实践

## 博客框架

```bash
hexo new "post-name"   # 新建文章（文件名用英文，中文标题写在 front-matter 里）
hexo server            # 本地预览 http://localhost:4000
git push               # push 到 main 后自动部署
```

第一篇文章，测试一下渲染效果：**加粗**、*斜体*、`inline code`。

```python
def hello():
    print("Hello, GitHub Pages!")
```
