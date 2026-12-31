# 主题
{: #themes}

在“全局搜索”中选“更换主题…”，浏览列表时会即时显示每个主题。Enter 保留它，Esc 回到之前的主题。

![主题列表：Dark、Light、Harbor、Dracula、Nord、Gruvbox Dark 等。](../assets/manual/themes-light.webp "“更换主题…”列出内置主题，你自己的也在其中。")

共有 15 个：Dark、Light、Harbor、Dracula、Nord、Gruvbox Dark、One Dark Pro、One Light、Catppuccin Mocha、Catppuccin Latte、Rosé Pine、Rosé Pine Dawn、Tokyo Night、JetBrains Dark 和 JetBrains Light。

## 白天浅色，晚上深色
{: #light-by-day-dark-by-night}

在设置的“外观”页打开“跟随系统的浅色与深色设置”，并为两者各选一个主题。桌面切换时，ttb 也跟着切换。打开之后，“更换主题…”设置的是当前模式的主题。

## 你自己的主题
{: #your-own-theme}

把这样的文件放到 `~/.config/ttb/themes/mine.yaml`，再用“更换主题…”选择它：

```yaml
name: "Mine"
background: "#101418"
foreground: "#d8dee9"
accent: "#88c0d0"
cursor: "#88c0d0"
ansi:
  normal: ["#2e3440", "#bf616a", "#a3be8c", "#ebcb8b", "#81a1c1", "#b48ead", "#88c0d0", "#e5e9f0"]
  bright: ["#4c566a", "#d08770", "#b5d19c", "#f0d99b", "#93b3d3", "#c6a0bf", "#9ad2e2", "#eceff4"]
```

以下是可选的：

```yaml
background: { top: "#0d1117", bottom: "#161b22" }   # 或 left 和 right
selection: "#264f78"
frame: "#26282b"       # 终端周围
marked: "#43454a"      # 列表中选中的行
lines: "#393b41"       # 分隔线
# 关键字、字符串、注释、数字、类型、函数、属性
code: ["#cf8e6d", "#6aab73", "#7a7e85", "#2aacb8", "#a6bb77", "#6aa2d7", "#c77dbb"]
opacity: 0.95
background_image:
  path: "~/Pictures/wall.jpg"
  opacity: 0.25
```

“编辑主题颜色…”逐个更改主题的颜色并写入文件。内置主题会先复制一份。该文件夹里的 `.itermcolors` 文件也是主题。无法使用的文件列在主题列表末尾，并注明原因。渐变、图片和选区颜色只在窗口中显示，在终端里不显示。

## 只改一两种颜色
{: #only-a-color-or-two}

`ansi_colors` 更改十六种颜色中的个别几种，与主题无关：

```json
{ "ansi_colors": { "color1": "#ff5555", "color4": "#6ea3e0" } }
```

## 程序的颜色
{: #the-colors-of-programs}

程序大多按编号指定颜色。前 16 色来自主题，其余 240 色由它们混合而成，因此提示符、差异和全屏程序也与主题相配。关闭“完整颜色”后使用通常的颜色。

“保持彩色文字可读”会让与背景过于接近的文字更清晰，并保留色调。线条、色块，以及程序准确给出两种颜色的文字保持不变。

以上两项只用于窗口。ttb 在其他终端中运行时，编号颜色由该终端自己的调色板决定，文字也不会调整。不过，该终端需要能显示 24 位色。如果它没有说明，ttb 会在打开会话时询问一次；如果不支持，则建议“使用有限颜色”。该选择会为此终端保存，可用“此终端中的颜色…”更改。
