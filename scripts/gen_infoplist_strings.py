#!/usr/bin/env python3
# InfoPlist.strings 五语生成单源（真机链 build-app2.d/10-tail.sh
# 与模拟器链 scripts/revyl-sim-build.sh 共读，禁止另抄副本）。
# 根治：模拟器链此前只抽 Info.plist 不生成 .lproj，英文系统下
# 定位弹窗系统面英文 + 用途串中文混排（2026-12-09 用户实报）。
# 编码 UTF-16LE+BOM（.strings 规范编码，裸 UTF-8 无 BOM 系统
# 可能不认而回落主 plist 中文默认值）。
# 用法：gen_infoplist_strings.py <Moment.app 目录>
# 文案真源 = docs/reports/v0.9.md §四，
# 改文案先改报告再改此处（verify B34-3 锁双链共读）。
import pathlib, sys

KEYS = [
    "CFBundleDisplayName",
    "NSLocationWhenInUseUsageDescription",
    "NSCameraUsageDescription",
    "NSPhotoLibraryUsageDescription",
    "NSPhotoLibraryAddUsageDescription",
    "NSMicrophoneUsageDescription",
    "NSSiriUsageDescription",
    "NSFaceIDUsageDescription",
    "NSLocalNetworkUsageDescription",
    "NSCalendarsUsageDescription",
    "NSCalendarsFullAccessUsageDescription",
    "NSRemindersUsageDescription",
    "NSRemindersFullAccessUsageDescription",
]

LOCALES = {
    "zh-Hans": ["此刻", "用于显示你所在城市的天气",
        "用于拍摄照片并添加到备忘",
        "用于从相册选取照片和视频添加到备忘",
        "用于把备忘中的图片保存到相册",
        "用于录制语音并添加到备忘",
        "用于通过 Siri 新建和打开备忘",
        "用于通过面容 ID 解锁应用",
        "用于在局域网内发现并连接你的其他设备",
        "用于访问你的日历", "用于访问你的日历",
        "用于访问你的提醒事项", "用于访问你的提醒事项"],
    "zh-Hant": ["此刻", "用於顯示你所在城市的天氣",
        "用於拍攝照片並加入備忘",
        "用於從相簿選取照片和影片加入備忘",
        "用於把備忘中的圖片儲存到相簿",
        "用於錄製語音並加入備忘",
        "用於透過 Siri 新增和開啟備忘",
        "用於透過面容 ID 解鎖應用程式",
        "用於在區域網路內尋找並連接你的其他裝置",
        "用於存取你的日曆", "用於存取你的日曆",
        "用於存取你的提醒事項", "用於存取你的提醒事項"],
    "en": ["Moment", "Show the weather for the city you are in",
        "Take photos and add them to your notes",
        "Pick photos and videos from your library to add to your notes",
        "Save images from your notes to your photo library",
        "Record voice and add it to your notes",
        "Create and open notes with Siri",
        "Unlock the app with Face ID",
        "Discover and connect to your other devices on the local network",
        "Access your calendar", "Access your calendar",
        "Access your reminders", "Access your reminders"],
    "ja": ["瞬間", "現在いる都市の天気を表示するために使用します",
        "写真を撮影してメモに追加するために使用します",
        "ライブラリから写真やビデオを選んでメモに追加するために使用します",
        "メモの画像をフォトライブラリに保存するために使用します",
        "音声を録音してメモに追加するために使用します",
        "Siriでメモを作成・開くために使用します",
        "Face IDでアプリのロックを解除するために使用します",
        "ローカルネットワーク上の他のデバイスを検出して接続するために使用します",
        "カレンダーにアクセスするために使用します",
        "カレンダーにアクセスするために使用します",
        "リマインダーにアクセスするために使用します",
        "リマインダーにアクセスするために使用します"],
    "ko": ["순간", "현재 계신 도시의 날씨를 표시하는 데 사용됩니다",
        "사진을 촬영해 메모에 추가하는 데 사용됩니다",
        "보관함에서 사진과 동영상을 선택해 메모에 추가하는 데 사용됩니다",
        "메모의 이미지를 사진 보관함에 저장하는 데 사용됩니다",
        "음성을 녹음해 메모에 추가하는 데 사용됩니다",
        "Siri로 메모를 만들고 여는 데 사용됩니다",
        "Face ID로 앱 잠금을 해제하는 데 사용됩니다",
        "로컬 네트워크에서 다른 기기를 찾아 연결하는 데 사용됩니다",
        "캘린더에 접근하는 데 사용됩니다",
        "캘린더에 접근하는 데 사용됩니다",
        "미리 알림에 접근하는 데 사용됩니다",
        "미리 알림에 접근하는 데 사용됩니다"],
}

def main():
    app = pathlib.Path(sys.argv[1])
    for loc, vals in LOCALES.items():
        assert len(vals) == len(KEYS), loc
        d = app / f"{loc}.lproj"
        d.mkdir(parents=True, exist_ok=True)
        body = "".join(
            f'"{k}" = "{v}";\n' for k, v in zip(KEYS, vals))
        (d / "InfoPlist.strings").write_bytes(
            b"\xff\xfe" + body.encode("utf-16-le"))
    print(f"InfoPlist.strings injected ({len(LOCALES)} locales, UTF-16)")

if __name__ == "__main__":
    main()
