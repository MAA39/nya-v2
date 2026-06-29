# 🐱 Nya v2

**SNS監視 + メニューバーペットアニメーション for macOS**

メニューバーにピクセルアートの猫が住み着く。開発ツールで作業中は穏やかにくつろぎ、SNSや動画サイトに長居するとソワソワ走り回り、やがて鳴く。

## コンセプト

Nya v0.1（SNS検知→猫鳴きアラート）と Zoomies（CPU負荷→ペットアニメーション）を統合。ペットの挙動が作業状態を映す鏡になる。

| アクティブアプリ | ペットの反応 |
|---|---|
| Xcode, VSCode, Terminal | idle（穏やかにくつろぐ） |
| Slack, Zoom, メール | walk（ゆっくり歩く） |
| Twitter/X, Instagram | walk → walkFast → run（だんだん走る） |
| YouTube, Netflix | run + 鳴く（閾値超過で発火） |

## 構成

```
nya-v2/
├── Sources/
│   ├── NyaCore/           # Pure logic (AppKit非依存, テスタブル)
│   │   ├── PetAnimator.swift      # 状態機械 + ヒステリシス (Zoomies由来)
│   │   ├── SpeedMapping.swift     # イージングカーブ (Zoomies由来)
│   │   ├── FocusStateMapper.swift # アプリ種別→ペット負荷 (新規)
│   │   ├── Animal.swift           # ペットデータモデル (Zoomies由来)
│   │   └── DirectionTracker.swift # マウス方向判定 (Zoomies由来)
│   └── Nya/               # macOS app (SwiftUI + AppKit)
│       ├── main.swift
│       └── AppDelegate.swift
├── Tests/
│   └── NyaCoreTests/      # Unit tests
├── docs/
│   └── ADR-004.md         # 設計判断: Nya + Zoomies統合
├── project.yml            # XcodeGen
└── Makefile
```

## 前提

| ツール | インストール |
|---|---|
| Xcode 15+ | [developer.apple.com/xcode](https://developer.apple.com/xcode/) |
| XcodeGen | `brew install xcodegen` |

## 使い方

```sh
git clone https://github.com/MAA39/nya-v2.git
cd nya-v2
make run
```

## 由来

- [Nya v0.1](https://github.com/MAA39/Nya) — SNS監視→猫鳴きの初代MVP
- [Zoomies](https://github.com/KartikLabhshetwar/zoomies) — PetAnimator/SpeedMappingの設計を参考
- [webpets](https://github.com/sankalpaacharya/webpets) — ペットスプライト

## ライセンス

Apache License 2.0
