# 星落千樱 · Sakura Realm

**WHEN STARS FALL INTO BLOOM** · 千年樱境 · Godot 4.7.2 · Forward+ · GDScript

[![春日绮梦 · 蓝色花径通向盛开的千年古樱 / A path through blue flowers leads to the ancient cherry tree in full bloom](images/spring.webp)](images/spring.webp)

| 我想做什么 | 从这里开始 |
| --- | --- |
| 直接看风景 | 导入 [project.godot](project.godot)，按 **F5** 运行，进入游戏后按 **F9** 观星、**F10** 看湖中倒影 |
| 在其他项目中使用完整场景 | 将 [sakura/](sakura/) 复制到自己的项目，参考 [Godot 游戏示例](#landscape) 加载场景 |
| 只使用古樱 | 参考[单树示例](#cherry)，在检查器里调整风力、夜色和花簇细节 |

[运行与配置](#setup) · [场景与功能](#features) · [漫游指南](#controls) · [技术架构](#modules) · [场景复用与扩展](#integration) · [常见问题](#faq) · [授权](#licenses) · [English quick start](#english)

<a id="setup"></a>
## 运行与配置

项目启动后由 Godot 实时生成和渲染场景。游戏内提示为中文，默认无声。运行场景只需下方的引擎和仓库文件。

| 项目 | 建议配置 |
| --- | --- |
| 引擎 | 使用 [Godot 4.7.2](https://godotengine.org/download/archive/) 标准版，支持 GDScript 即可 |
| 渲染 | 桌面 Forward+，推荐支持 Vulkan 的独立显卡及最新可用的显卡驱动 |
| 运行环境 | 已在 Windows、NVIDIA GeForce RTX 4060 Laptop GPU 上验证。其他平台和显卡尚未系统测试 |
| 初始画面 | 1600 × 900 窗口，垂直同步开启，FXAA，原生 3D 分辨率 |
| 依赖 | 无需插件、.NET、Blender、FFmpeg 或外部资源包。下载完成后可离线运行 |

### 使用 Godot 编辑器

1. 下载仓库 ZIP 并完整解压，或运行下面的 Git 命令。
2. 在 Godot 项目管理器中选择 **导入**，打开包含 [project.godot](project.godot) 的目录。
3. 等待首次资源导入完成，按 **F5 运行项目**。主场景由脚本在运行时构建，编辑器里只看到根节点是正常现象。
4. 进入游戏窗口后按 **F9** 看星河，按 **F10** 从湖对岸看。按 **F2** 回到白昼，按 **T** 恢复昼夜流转。

```sh
git clone https://github.com/Lelov093/Sakura-Realm.git
cd Sakura-Realm
```

### 使用命令行

在仓库根目录运行。下列命令假设 `godot` 可从 PATH 调用，也可以直接使用引擎可执行文件的完整路径。第一次使用命令行时先完成导入。

```sh
godot --headless --path . --import
godot --path .
godot --path . -- star_start
godot --path . -- lake_start
```

后三行分别启动白昼花丘、夜樱演出和湖畔夕照，任选一行。`--` 后面是传给场景的参数。

### Windows 启动器

Windows 也可使用 [Play.cmd](Play.cmd)、[Stars.cmd](Stars.cmd) 或 [Lake.cmd](Lake.cmd)。启动器优先读取 `GODOT_EXE`，未配置时查找 PATH 里的 `godot.exe`。若下载的程序带版本号，在 PowerShell 中这样启动，路径改成你的实际安装位置。

```powershell
$env:GODOT_EXE = 'C:\Tools\Godot\Godot_v4.7.2-stable_win64.exe'
.\Stars.cmd
```

以上设置只在当前 PowerShell 会话生效。要从资源管理器直接双击启动器，可在 Windows 的“编辑账户的环境变量”中新增用户变量 `GODOT_EXE`，值填入实际的 Godot 可执行文件完整路径。重新打开终端后，可用以下命令检查配置。

```powershell
# 使用 GODOT_EXE 时，第一条命令应返回 True
Test-Path -LiteralPath $env:GODOT_EXE -PathType Leaf
& $env:GODOT_EXE --version
```

如果选择通过 PATH 启动，运行 `Get-Command godot.exe` 确认命中的文件位置即可。已设置的 `GODOT_EXE` 优先级更高，路径失效时需要修正或移除该变量。只用编辑器时可跳过本节。

<a id="features"></a>
## 场景与功能

以下画面均在本工程中以原生 4K 采集，缩小后以 WebP 展示。点击图片可放大查看，游戏内按图注中的快捷键可前往相应机位。

<table>
  <tr>
    <td width="50%" align="center">
      <a href="images/meadow.webp"><img src="images/meadow.webp" alt="春风拂樱 · 一片粉色樱花瓣落在蓝花上 / A pink cherry petal rests on a blue flower"></a><br>
      <strong>春风拂樱</strong> · <kbd>F3</kbd>
    </td>
    <td width="50%" align="center">
      <a href="images/shrine.webp"><img src="images/shrine.webp" alt="朱樱铃社 · 古樱树下的朱红木构、青瓦与灯笼 / A vermilion shrine with a tiled roof and lanterns beneath the cherry tree"></a><br>
      <strong>朱樱铃社</strong> · <kbd>F4</kbd>
    </td>
  </tr>
  <tr>
    <td width="50%" align="center">
      <a href="images/reflection.webp"><img src="images/reflection.webp" alt="湖光映樱 · 夕霞中的古樱与湖面倒影 / The cherry tree and its reflection at sunset"></a><br>
      <strong>湖光映樱</strong> · <kbd>F6</kbd>
    </td>
    <td width="50%" align="center">
      <a href="images/starfall.webp"><img src="images/starfall.webp" alt="星照千樱 · 彩色彗星穿过极光，照亮夜樱 / Comets cross the aurora and light up the cherry blossoms"></a><br>
      <strong>星照千樱</strong> · <kbd>F9</kbd>
    </td>
  </tr>
</table>

| 景观 | 可以观察的细节 |
| --- | --- |
| 千年古樱 | 从花丘远望树冠，再走到树下看树皮的沟壑、交错的枝干和透过花簇的碎光 |
| 春日花海 | 蓝色花丛、枝梢和空中落樱响应同一阵风。靠近花径可看到花瓣的透光和花蕊的摆动 |
| 朱樱铃社 | 沿花径到达树下的小祠。傍晚看屋檐与立柱的受光变化，入夜看纸灯笼与窗内暖光 |
| 湖光映樱 | 从湖畔看古樱的实时倒影，在水边观察花瓣触水时的涟漪，或飞往花待渡近看亭台 |
| 朝暮流转 | 观察不同太阳高度下的天空色彩、山间雾气、树影和水面反光 |
| 星照千樱 | 在极光下看彗星与流星雨掠过，彗尾散开后逐渐显出银河。可从花丘、湖畔或当前位置观看 |

[![星河映湖 · 银河、极光和夜樱倒映在湖中 / The Milky Way, aurora and flowering cherry tree reflected in the lake](images/galaxy.webp)](images/galaxy.webp)

**星河映湖** · <kbd>F10</kbd>　从湖畔观星，约 10 秒后可以看到银河在水中展开。

<a id="controls"></a>
## 漫游指南

### 第一次来樱境

| 想去哪里 | 游戏内操作 |
| --- | --- |
| 春日花丘 | **F2** 看巨樱全景，**F3** 看花海，**F4** 到朱樱铃社，**F5** 在树下仰望 |
| 湖光映樱 | **F6** 看巨樱倒影，**F7** 近看花瓣触水，再按一次重播，**F8** 远望花待渡 |
| 星照千樱 | **F9** 花丘观星，**F10** 湖畔观星，**Shift + F9** 沿当前水平朝向原地触发 |

观星开始后约第 5 秒，留意树冠两侧的冷暖变化。第 8 至 11 秒，彗尾逐渐散成银河。第 16 至 19 秒回到普通星夜。演出不会自动循环。按 **Z** 暂停后仍可移动相机，观察树冠与湖中倒影。夜樱启动入口默认隐藏界面，按 **H** 显示。

### 千年樱境常用按键

| 按键 | 功能 |
| --- | --- |
| WASD / Shift / 空格 | 移动、加速、步行时跳跃 |
| 鼠标 / 滚轮 | 环顾、变焦。Esc 释放鼠标，单击画面重新捕获 |
| F / 空格 / Ctrl | 切换步行与飞行，飞行时上升、下降，也可用 E / Q 升降。水面上空需先飞回可落脚区域 |
| Home / V / M / J | 返回花丘机位、切换机位、切换预设风景、轮换近景 |
| 1 / 2 / 3 / 4 | 朝雾、晴昼、夕照、星夜 |
| [ 和 ] / T / Z | 手调时刻、切换昼夜流转、冻结或恢复环境动画 |
| G / B / Y | 触发花吹雪、调整花瓣疏密、切换花瓣浮游 |
| K / Ctrl + K | 从花丘机位播放自然余辉或银河渐生。按住 Shift 可保留当前位置，沿当前朝向观星请使用 Shift + F9 |
| P / F11 | 切换高画质与流畅档、切换全屏 |
| H / F1 | 切换界面、打开或收起操作指南 |

**F2 至 F10** 会固定时刻。**T** 只控制昼夜流转，**Z** 也会暂停风、水波和星河。**Home** 只换机位，想恢复白天请按 **F2**。

### 画质选择

优先用默认窗口体验。高分辨率全屏或湖边横移时，如果画面不够流畅，在游戏里按 **P** 切换画质。界面显示“流畅”时已经生效，再按一次可恢复高画质。

| 千年樱境的渲染设置 | 高画质（默认） | 流畅 |
| --- | --- | --- |
| 主视口 3D 渲染宽高 | 窗口的 100% | 窗口的 73% |
| 常规湖面倒影视口宽高 | 主视口的 8/15 | 主视口的 32% |
| 平行光最大投影距离 | 181 个场景单位 | 93 个场景单位 |
| 屏幕空间环境光遮蔽、体积雾 | 开启 | 关闭 |
| 花丛、镜头与天象 | 保留近景细节和景深 | 精简花丛与景深，保留完整天象时序 |

站在花丘时，湖面占比可能很小，系统会按相机位置和朝向降低实时镜像的权重，必要时暂停镜像视口更新。想比较两档的倒影清晰度，请先按 **F6** 进入湖畔，再按 **P**。

<a id="modules"></a>
## 技术架构与模块设计

主场景由 [realm.gd](sakura/realm/realm.gd) 组装。每次更新先读取时刻与相机位置，再推进风场、天象与材质受光，最后更新水面和镜头效果。Godot 的 SubViewport 负责树冠遮挡与湖面镜像。花海和飘落花瓣通过实例化绘制和 Shader 动画表现。

| 目录 | 主要职责 |
| --- | --- |
| [realm](sakura/realm/) | 地形、天空、昼夜、相机、输入与场景调度 |
| [ancient](sakura/ancient/) | 古樱网格、树皮、树冠、细枝与根部积花 |
| [spring](sakura/spring/) | 共享风场、树冠遮挡、动态碎光和材质 |
| [meadow](sakura/meadow/) · [field](sakura/field/) | 程序化花朵、花丛、远近细节与植被 |
| [squall](sakura/squall/) | 落樱、花吹雪、漂浮花瓣和近景花瓣 |
| [shrine](sakura/shrine/) · [lake](sakura/lake/) | 朱樱铃社、花待渡、近水落樱与波纹 |
| [stars](sakura/stars/) | 星光受色、演出风场和落樱。天体轨迹与银河生成见 [starfall.gdshaderinc](sakura/realm/starfall.gdshaderinc) |
| [trees](sakura/trees/) | 远景山林的贴图，林带网格由 [island.gd](sakura/realm/island.gd) 生成 |

<a id="integration"></a>
## 场景复用与扩展

如果希望将千年樱境应用到其他场景，可以按用途选择复用方式。

- [完整场景](#landscape)适合游戏地图、主菜单背景和剧情演出。
- [独立古樱](#cherry)适合已有地形、天空与角色的场景。
- [渲染效果](#effects)可以按模块研究风场、光照、落樱与倒影。
- [其他创作工具](#tools)可以从通用格式的模型和贴图入手。

### 在 Godot 中准备资源

先将整个 [sakura/](sakura/) 复制到目标项目的 `res://sakura/`，包括 `.uid` 和 `.import` 文件，等待 Godot 导入。保留目录名与大小写，代码中含有 `res://sakura/` 绝对资源路径。若目标项目已有同名目录，先在项目副本中解决路径冲突。无需复制 `.godot/`、覆盖宿主的 `project.godot`、注册全局单例或添加输入映射。

| 场景入口 | 适用方式 | 相机与输入 |
| --- | --- | --- |
| [realm.tscn](sakura/realm/realm.tscn) | 完整漫游和摄影 | 自带相机、键盘鼠标控制、调色与界面 |
| [landscape.tscn](sakura/realm/landscape.tscn) | 将完整景观放入现有场景 | 跟随宿主当前相机，默认关闭漫游输入、界面和全屏调色 |
| [cherry.tscn](sakura/ancient/cherry.tscn) | 只放置一棵古樱 | 由宿主提供相机与光照，可单独调整树的参数 |

<a id="landscape"></a>
### 1. 复用完整场景

#### 示例 · 在 Godot 游戏中加载千年樱境

下面演示如何让宿主游戏控制相机，从剧情事件触发观星。菜单背景或过场镜头也可以沿用同一个入口。

1. 在目标工程创建一个 Node3D 场景，根节点保持世界原点、无旋转、单位缩放。把下方脚本挂在根节点上。
2. 已有玩家相机时，请将它设为当前透视相机。下面的代码只在视口里没有活动相机时创建一个固定的花丘观察机位。
3. 按 **F6** 在编辑器里运行当前场景。预期能看见白昼花丘。示例保留樱境自带的天空和主光，请避免同时启用两套环境与太阳。

场景接入后由你的游戏处理键盘、鼠标和角色移动。漫游版的 F9 等快捷键在这个入口默认关闭。

```gdscript
extends Node3D

const Landscape = preload("res://sakura/realm/landscape.tscn")
var grove

func _ready() -> void:
    if get_viewport().get_camera_3d() == null:
        var camera := Camera3D.new()
        add_child(camera)
        camera.look_at_from_position(Vector3(6, 1.24, 104), Vector3(6, 24, 0))
        camera.fov = 42.0
        camera.far = 1500.0
        camera.make_current()

    grove = Landscape.instantiate()
    grove.hour = 10.5  # 10:30
    grove.moving_time = false
    add_child(grove)

func watch_stars() -> void:
    # 等相机生效且场景至少更新过一帧，再从剧情事件调用
    grove.star_view(false, true)

func resume_day_cycle() -> void:
    grove.frozen = false
    grove.moving_time = true
```

要测试原地观星，可将自己的按钮 `pressed` 信号连接到根节点的 `watch_stars()`。开始后，转动相机不会改变彗星的轨迹。等星河淡去后，调用 `resume_day_cycle()` 可从夜晚继续推进时刻。正常运行时，每 40 秒经过一个游戏小时。

使用自己的相机时，建议远裁面至少设为 1480，开启可视层 1、2、3。第 4 层参与花海倒影。若其他对象意外出现在湖里，先核对它们的可视层，再检查 [light.gd](sakura/realm/light.gd) 中的 `mirror.cull_mask`。

| 想调整的内容 | 设置与注意事项 |
| --- | --- |
| 使用游戏自己的环境和太阳 | 在 `add_child` 前设置 `grove.use_environment = false` 和 `grove.use_sun = false`。这会影响天空与光照表现，完整星河需要樱境天空 |
| 防止光照影响其他物体 | `use_sun` 只控制主光。彗星附加方向光与局部灯仍可能照到宿主物体。需要完全隔离时可使用带独立 World3D 的 SubViewport |
| 使用漫游版调色 | 在 `add_child` 前设置 `grove.use_grade = true`。调色覆盖视口，宿主 HUD 宜放在更高的 CanvasLayer |
| 调整时间 | `grove.hour` 使用十进制小时。`grove.moving_time` 控制昼夜，`grove.frozen` 控制环境暂停。观星会固定 22 时，结束后可手动恢复 |
| 角色与地形 | 场景就绪后用 `grove.land.ground(x, z)` 查询地形高度。台阶、桥面等独立建筑不包含在地形高度内 |

**集成边界**　整片场景依赖世界原点、Y 轴向上和单位变换。任意平移、旋转或缩放可能使风、光照和湖面错位。漫游器使用地形高度与区域规则约束角色，没有为外部角色提供完整物理碰撞、导航网格或多相机同步。接入 CharacterBody3D 时需要按自己的玩法处理碰撞。

<a id="cherry"></a>
### 2. 复用独立模型

#### 示例 · 在 Godot 场景中放置一棵古樱

也可以把 `cherry.tscn` 直接拖入场景树，在检查器中设置参数。若用代码生成，可将下面的脚本挂到一个 Node3D 上。

```gdscript
extends Node3D

const Cherry = preload("res://sakura/ancient/cherry.tscn")

func _ready() -> void:
    var tree = Cherry.instantiate()
    tree.wind = 0.4
    tree.night_amount = 0.0
    tree.petal_detail = true
    tree.sun_direction = Vector3(-0.75, 0.79, -0.78).normalized()
    add_child(tree)
```

`wind` 与 `night_amount` 取 0 到 1。`sun_direction` 为指向光源的世界方向，由宿主同步。`petal_detail` 在初始化时决定是否生成额外花簇。仅需古樱时也应保留其依赖的网格、贴图、脚本和 Shader。

<a id="effects"></a>
### 3. 参考与复用渲染效果

建议从效果的控制脚本开始，找到它向材质传入的参数，再阅读 Shader。以下是几个具体入口。

| 想研究的效果 | 建议阅读顺序 |
| --- | --- |
| 风吹花海 | [breeze.gd](sakura/spring/breeze.gd) 更新风的时序，[wind.gdshaderinc](sakura/spring/wind.gdshaderinc) 计算不同位置的延迟，[flowers.gdshader](sakura/spring/flowers.gdshader) 驱动花朵 |
| 落樱与花吹雪 | [squall.gd](sakura/squall/squall.gd) 分配实例与随机种子，[flight.gdshaderinc](sakura/spring/flight.gdshaderinc) 根据时间、风和地形计算运动 |
| 树影与湖面倒影 | [shadow_field.gd](sakura/spring/shadow_field.gd) 生成树冠遮挡图，[light.gd](sakura/realm/light.gd) 同步镜像相机，[lake.gdshader](sakura/realm/lake.gdshader) 采样反射纹理 |
| 彗尾与银河 | [light.gd](sakura/realm/light.gd) 推进天象时钟，[heavens.gdshader](sakura/realm/heavens.gdshader) 合成天空，[starlight.gd](sakura/stars/starlight.gd) 将星光传给地景 |

单独移植效果时，请一并检查 `#include`、材质参数、实例数据和 SubViewport 纹理。部分纹理在运行时生成。若只复制一个 Shader 文件，材质可能缺少驱动动画或计算遮挡所需的数据。

<a id="tools"></a>
### 4. 在其他引擎或创作工具中使用资源

可尝试将 [haru.glb](sakura/ancient/haru.glb) 导入 Blender 等支持 glTF 2.0 的工具，配合[树皮贴图](sakura/ancient/rind.png)和[花簇贴图](sakura/ancient/buds.png)重新设置材质。GLB 包含古樱的基础几何。地形、花海、小祠、湖面与动态天象由 Godot 组合生成，无法通过这个模型一并导入。跨引擎使用时需自行适配着色、动画和光照。

<a id="faq"></a>
## 常见问题

- **鼠标或功能键没有响应。** 单击游戏窗口重新获得焦点。若编辑器截获快捷键，可用命令行或启动器单独运行。嵌入游戏时，`landscape.tscn` 的输入由宿主负责。
- **场景打开后是空的。** 在编辑器中按 F5 运行整个项目。若嵌入自己的项目，请检查当前相机的位置、裁剪距离和可视层。
- **提示找不到模型或 Shader。** 确认完整解压，资源目录是 `res://sakura/`，没有多嵌套一层。等待 Godot 导入完成后再运行。
- **双击脚本找不到 Godot。** 在 PowerShell 中用 `Test-Path -LiteralPath $env:GODOT_EXE` 检查已设置的文件路径。变量应指向可执行文件，路径值本身不包含额外引号。
- **星河没出现在眼前。** 在千年樱境按 F9 回到花丘，或按 Shift + F9 按当前朝向重新触发。演出开始后天体固定在世界中，转头可能错过彗星。
- **界面文字显示方框。** 游戏使用系统字体，请确认系统有支持简体中文的字体。按 H 可隐藏界面。

<a id="licenses"></a>
## 使用与署名

| 内容 | 许可 |
| --- | --- |
| GDScript、Shader、场景定义、启动脚本、项目配置与说明 | [MIT](LICENSE) |
| `sakura/` 内的 GLB 模型、内嵌美术资源与 PNG 贴图 | [CC BY 4.0](ASSET_LICENSE.md) |

允许在商业游戏中使用。分发时保留适用的 MIT 声明，并按[美术资源许可与署名示例](ASSET_LICENSE.md)注明作者、来源、许可及修改情况。影片、音乐和海报不在本仓库授权范围内。

<a id="english"></a>
## English quick start

**Sakura Realm** is an explorable 3D cherry grove built with Godot 4.7.2, Forward+ and GDScript. Walk or fly through a field of blue flowers, watch petals touch the lake, or follow a comet trail as it opens into the Milky Way. The project is silent and the in-game hints are in Chinese.

1. Open [project.godot](project.godot) in Godot, wait for the first import and press **F5**. Geometry is assembled at runtime. No plug-ins or external art tools are required.
2. Use **WASD** and the mouse, **Shift** to run, **Space** to jump, **F** to fly, **Space/Ctrl** to ascend or descend, and **Esc** to release the mouse. Click to recapture it.
3. Press **F2** for daylight, **F6** for the lake, **F9** for the star sequence or **F10** for its reflection. **Shift + F9** triggers the sequence in your current direction. **T** toggles the day cycle, **Z** pauses the environment, **P** toggles quality, and **H** hides the HUD.
4. To reuse the scene, copy all of `sakura/` to `res://sakura/`. See [scene reuse and examples](#integration). Use `landscape.tscn` at the world origin with an identity transform and an active perspective camera, or place `cherry.tscn` for a standalone tree. Provide your own character collisions and navigation. Disabling the main sun leaves the comet lights active.

Code and shaders use the [MIT License](LICENSE). Models and textures use [CC BY 4.0](ASSET_LICENSE.md). Both permit commercial use under their respective terms.
