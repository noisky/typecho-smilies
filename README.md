# Typecho Smilies：百度贴吧泡泡表情插件

面向 Typecho 的百度贴吧泡泡表情插件（精简优化版），内置 60 个经典贴吧泡泡表情。

## 特性

- **表情面板单请求渲染**：默认展开，60 个表情离线合成 1 张 `10×6` 高清 WebP 雪碧图（`paopao/sprite@2x.webp`），通过 `IntersectionObserver` 在评论框接近视口时仅发起 1 次请求。
- **行内表情轻量化**：自动解析评论、文章/独立页正文及摘要中的表情代码，输出 60 张 `30×30` WebP（带 `loading="lazy"` 与固定尺寸，兼容 RSS 与评论白名单）。
- **零 jQuery 依赖**：插入与加载逻辑均使用原生 JavaScript，插入后保持编辑框与页面滚动位置不跳动。
- **支持 CDN 与后台编辑器**：支持自定义表情图片 CDN 根地址；开启“正文使用表情”后，后台文章/页面编辑器同步提供表情面板。

## 安装与主题接入

1. 将插件目录放到 `usr/plugins/Smilies/`（目录名必须为 `Smilies`），在 Typecho 后台启用插件。
2. **引入样式**（在主题 `header.php` 的 `<head>` 中加入）：

~~~php
<link rel="stylesheet" href="<?php $this->options->pluginUrl('Smilies/smilies.css'); ?>">
~~~

> 后台编辑器会自动加载该样式；若前台主题（如 Material 主题）已内置 `#smiliesbox`、`.face` 与 `.face .face-sprite` 样式，可不重复引入。自定义主题自写样式时需包含：
>
> ~~~css
> .face .face-sprite {
>     display: block;
>     width: 30px;
>     height: 30px;
>     margin: 2px;
>     background-image: var(--smilies-sprite-url);
>     background-repeat: no-repeat;
>     background-size: 300px 180px;
> }
> ~~~

3. **输出表情面板**（在主题 `comments.php` 的评论 `textarea` 后加入）：

~~~php
<?php if (\Typecho\Plugin::exists('Smilies') && class_exists('Smilies_Plugin')): ?>
    <?php Smilies_Plugin::output(); ?>
<?php endif; ?>
~~~

4. **确认页脚钩子**：确保主题 `footer.php` 保留 `<?php $this->footer(); ?>`，用于输出表情插入与雪碧图按需加载脚本。

## 配置说明

| 配置项 | 说明 |
| --- | --- |
| 表情图片 CDN 地址 | 留空使用插件本地 `/usr/plugins/Smilies/paopao/`。填写 CDN 上 `paopao` 目录的**上一级地址**（**不要包含 `paopao/`**，末尾斜杠可省略），插件会自动拼接 `paopao/`；`smilies.css` 始终走本地站点加载。 |
| 指定评论框 ID | 默认“一般无需填写”（单页自动匹配首个 `textarea`，列表页匹配 `#text`）；仅当页面有多个 `textarea` 且点击无法插入时填写目标 ID。 |
| 正文使用表情 | 默认开启；关闭后仅处理评论区，不再解析文章正文，也不在后台编辑器显示表情面板。 |

CDN 配置示例（把本地 `paopao/` 整个目录上传到 CDN 后，填它的上一级地址即可；保留 UTF-8 中文文件名，历史 `.png` 可按需保留作旧缓存兜底）：

~~~text
后台填写：https://cdn.example.com/img
实际请求：https://cdn.example.com/img/paopao/sprite@2x.webp?v=2.1.0   # 表情面板雪碧图
          https://cdn.example.com/img/paopao/呵呵.webp                # 60 张行内表情 WebP
~~~

## 表情代码

~~~text
@(呵呵)     @(哈哈)     @(吐舌)     @(太开心)   @(笑眼)
@(花心)     @(小乖)     @(乖)       @(捂嘴笑)   @(滑稽)
@(你懂的)   @(不高兴)   @(怒)       @(汗)       @(黑线)
@(泪)       @(真棒)     @(喷)       @(惊哭)     @(阴险)
@(鄙视)     @(酷)       @(啊)       @(狂汗)     @(what)
@(疑问)     @(酸爽)     @(呀咩爹)   @(委屈)     @(惊讶)
@(睡觉)     @(笑尿)     @(挖鼻)     @(吐)       @(犀利)
@(小红脸)   @(懒得理)   @(勉强)     @(爱心)     @(心碎)
@(玫瑰)     @(礼物)     @(彩虹)     @(太阳)     @(星星月亮)
@(钱币)     @(茶杯)     @(蛋糕)     @(大拇指)   @(胜利)
@(OK)       @(沙发)     @(手纸)     @(香蕉)     @(便便)
@(药丸)     @(红领巾)   @(蜡烛)     @(音乐)     @(灯泡)
~~~

## 常见问题

- **表情面板空白或无样式**：确认主题已引入 `smilies.css`（或自写 `.face .face-sprite` 规则）并保留了 `$this->footer()`。
- **点击表情无法插入**：检查是否调用了 `$this->footer()`，并在插件设置中核对「指定评论框 ID」是否与评论框 `textarea` 一致。
- **图片 404**：确认 CDN 根地址路径层级正确，且 `paopao/sprite@2x.webp` 与 60 张行内 `paopao/*.webp`（含中文文件名）已同步至 CDN。

## 目录结构与资源构建

~~~text
Smilies/
├── Plugin.php               插件逻辑、表情映射与 Typecho 钩子
├── smilies.css              表情面板默认样式
├── README.md                使用说明
├── paopao/                  sprite@2x.webp、60 张行内 WebP 及原始 PNG
└── tools/
    ├── build-sprite.ps1     从 *@2x.png 离线合成 paopao/sprite@2x.webp
    └── build-webp.ps1       将 60 张 1x PNG 批量转为行内 WebP
~~~

如调整表情图片，需本机安装 `ffmpeg`（带 `libwebp`），运行对应 PowerShell 脚本即可重新生成：

~~~powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/build-sprite.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File tools/build-webp.ps1
~~~

## 致谢

基于原版 Typecho Smilies 插件改造，参考项目：[Typecho 表情插件](https://github.com/jzwalk/Smilies)。
