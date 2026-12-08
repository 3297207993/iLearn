# 学在吉大（iLearn 第三方客户端）

**为了解决学在吉大网页版对移动端支持不足的问题，故开发了本项目，可用来在手机上看学在吉大课程，项目正在开发中，会持续更新**

> ⚠️ **非官方声明**：本项目是**个人开发的非官方第三方客户端**，与吉林大学及其 iLearn 平台（学在吉大）**没有任何官方关系**，未获得校方或平台方的授权、认可或支持。

一个使用 Flutter 开发的吉林大学 iLearn 在线教学平台的第三方移动端客户端，目前支持 Android，iOS 适配中。

## 软件下载

👉 **[点击前往 GitHub Releases 页面下载最新版 APK](../../releases/latest)**   
   也可以进入 [GitHub Releases 页面](../../releases) 查看全部历史版本。

> 目前仅提供 Android APK，iOS 版本仍在适配中。
> 以上链接只在 GitHub 上点击有效，在本地编辑器中打开无效。

## 基本功能

- **统一身份认证登录**：使用校园网统一身份认证账号登录，即可同步登录 iLearn 平台，无需额外操作。
- **周课表**：主界面通过底部导航在「课表 / 课程回放」间切换；课表以「节次 × 星期」网格展示一周课程，支持左右滑动或按钮切换周次、回到本周、下拉刷新；点击课程可查看教师、时间、地点等详情，有录播资源时可直接进入回放。
- **课程列表**：按学期展示我的课程，支持学期切换；课程卡片展示封面、课程名、授课教师、课程状态（进行中 / 已结束）及课程类型。
- **直播 / 录播列表**：进入课程查看该课程的直播与录播记录，展示上课日期、星期、节次、时间范围、教室、视频时长以及视频机位（教师机位 / HDMI 等），并标注「直播中 / 可回看 / 未开始」状态。
- **视频播放**：
  - 支持教师机位 + HDMI（PPT）双视频**同步播放**；
  - 支持「双屏 / 左视频 / 右视频」三种视图模式；
  - 支持播放 / 暂停、前后快退快进 10 秒、进度条拖动，播放时自动隐藏控制栏；
  - 支持 0.5x / 0.75x / 1.0x / 1.25x / 1.5x / 2.0x **倍速播放**，双路视频同步变速；
  - 支持录播课**字幕 / 讲稿**显示，可在控制栏一键开关。

## 项目结构

```
lib/
├── main.dart                      # 应用入口
├── app.dart                       # 应用根组件
├── constants/
│   └── app_constants.dart         # URL 等常量配置
├── models/                        # 接口数据模型
│   ├── api_envelope.dart          # 通用响应封装
│   ├── class_list.dart            # 课程列表
│   ├── json_parsing.dart          # JSON 解析工具
│   ├── live_record.dart           # 直播 / 录播记录
│   ├── term.dart                  # 学期
│   ├── timetable.dart             # 周课表 / 课程安排
│   ├── video_class_info.dart      # 视频信息
│   └── video_point_info.dart      # 字幕 / 讲稿时间轴
├── pages/
│   ├── login_page.dart            # 登录页（WebView + SSO 接管）
│   ├── main_page.dart             # 主页面（底部导航：课表 / 课程回放）
│   ├── timetable_page.dart        # 周课表页（周次切换 / 课程详情 / 回放入口）
│   ├── video_list_page.dart       # 直播 / 录播列表页
│   └── video_player_page.dart     # 双视频播放页（倍速 / 字幕 / 视图切换）
├── util/
│   ├── app_log.dart               # 日志工具
│   ├── ilearn_api.dart            # 网络层（Dio + Cookie 管理）
│   └── sso_parsing.dart           # SSO 凭据解析
└── widgets/
    ├── double_video_player.dart   # 双视频同步播放组件与控制器
    └── webview_container.dart     # CAS 登录 WebView 容器
```

## 环境要求

- Flutter 3.41.1（CI 与本地开发使用的版本，Dart SDK `^3.11.0`）
- Android 设备 / 模拟器（iOS 适配中）

## 使用方法

1. 克隆项目并安装依赖：
   ```bash
   git clone https://github.com/3297207993/iLearn.git
   cd iLearn
   flutter pub get
   ```
2. 运行应用：
   ```bash
   flutter run
   ```
3. 使用吉林大学校园网账号（统一身份认证账号密码）登录，登录成功后即可查看课程、回看录播视频。

> 注：登录过程需连接可访问校园网 CAS 服务（cas.jlu.edu.cn）的网络环境。

## 技术栈

- **Flutter / Dart**：跨平台 UI 框架
- **webview\_flutter**：CAS 登录用的 WebView 容器
- **Dio + dio\_cookie\_manager + cookie\_jar**：网络请求与会话 Cookie 管理
- **media\_kit / media\_kit\_video / media\_kit\_libs\_android\_video**：原生视频播放（Android）
- **logger**：日志输出

## 开发与测试

```bash
flutter analyze   # 静态检查
flutter test      # 单元 / 组件测试
```

推送 `v*` 格式的 tag（如 `v1.0.0`）会触发 GitHub Actions 自动构建并发布 Android APK，详见 `.github/workflows/release.yml`。

## 许可证

本项目基于 [MIT License](LICENSE) 开源。

## 免责声明

1. 本项目仅用于个人学习与交流，请遵守校方及平台的相关规定，勿将本项目用于任何商业用途或违反校规校纪的行为。
2. 登录所需的账号密码仅用于完成平台自身的统一身份认证流程，仅在本地使用，不会上传至任何第三方服务器。
3. iLearn 平台接口可能随时变更，本应用不保证长期可用；使用过程中如遇问题，请以官方平台为准。
4. 使用本项目产生的任何后果（包括但不限于账号异常、数据丢失等）由使用者自行承担，作者不承担任何责任。

