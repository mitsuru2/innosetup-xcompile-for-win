# innosetup-xcompile-for-win

Windows 向けインストーラー作成ツールの Inno Setup の開発環境を Linux (WSL2 + Docker) 上に構築する POC プロジェクト。
サンプルとして、 `payload/angular_tauri_sample.exe` を `c:\Program Folder\mitsu\angular_tauri_sample` にインストールする。

## 前提条件

- Linux 環境であること。Windowsの場合は WSL2 Ubuntu 推奨。
- Docker CE, VS Code, Git がインストール済であること。
- VS Code に Remote Development 拡張パック (`ms-vscode-remote.vscode-remote-extensionpack`) がインストール済であること。

## セットアップ

1. Git リポジトリをクローン。
2. VS Code 起動。
3. `F1` キー押下。 `Dev Containers: Open Foloder in Container...` を選択。
   その後、ウィザードに従い `Dockerfile` を指定してコンテナを起動。

## 使用方法
### インストーラービルド

1. `scripts/build.sh` を実行する。
2. `output` フォルダに `AngularTauriSampleInstaller.exe` が生成される。

## 備考
### 署名処理について

作成されるインストーラーへの署名処理は対象外です。

