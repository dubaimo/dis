# discourse-auto-suite

一个将以下功能整合在一起的 Discourse 插件：

- 新用户自动激活（无需邮箱验证）
- 新主题自动回复（固定账号池随机回复）
- 自动浏览量（首发浏览量 + 回复增量 + 定时自然增长）

## 安装

SSH 进入 Discourse 服务器，编辑 `app.yml`，在 `hooks: after_code:` 里添加：

```yml
  - exec:
      cd: $home/plugins
      cmd:
        - git clone https://github.com/yourname/discourse-auto-suite.git
```

然后重建：

```bash
cd /var/discourse
./launcher rebuild app
```

或本地开发时直接拷贝到：

```bash
/var/www/discourse/plugins/discourse-auto-suite
```

并重启容器。

## 管理后台设置

后台路径：`/admin/site_settings/category/plugins`

关键开关与参数：

- `auto_suite_enabled`：总开关
- `auto_suite_enable_auto_reply`：是否启用自动回复
- `auto_suite_first_delay`：新主题后首次自动回复延迟（秒）
- `auto_suite_reply_min` / `auto_suite_reply_max`：每个主题最少 / 最多回复数
- `auto_suite_reply_delay_min` / `auto_suite_reply_delay_max`：单条回复随机延迟区间（秒）
- `auto_suite_enable_auto_views`：是否启用自动浏览量
- `auto_suite_views_initial_delay`：新主题设置首发浏览量的延迟（秒）
- `auto_suite_hourly_*`：定时自然增长参数
