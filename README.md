# innosetup-xcompile-for-win

Windows 向けインストーラー作成ツールの Inno Setup の開発環境を Linux (WSL2 + Docker) 上に構築する POC プロジェクト。
サンプルとして、 `payload/angular_tauri_sample.exe` を `c:\Program Folder\mitsu\angular_tauri_sample` にインストールする。

## 前提条件

- Linux 環境であること。Windowsの場合は WSL2 Ubuntu 推奨。
- Docker CE, VS Code, Git がインストール済であること。
- VS Code に Remote Development 拡張パック (`ms-vscode-remote.vscode-remote-extensionpack`) がインストール済であること。

## 開発環境

本プロジェクトの開発環境は、以下の技術階層で構成されています。

```
Host (Linux / WSL2)
 └─ Docker コンテナ (VS Code Dev Container)
     └─ Debian (trixie-slim)
         └─ Wine (WINEARCH=win32)
             └─ Inno Setup 7 (ISCC.exe)
                 └─ src/iss/*.iss + payload/* → output/*.exe
```

- **Docker コンテナ**: リポジトリ直下の `Dockerfile` から構築される、Inno Setup 専用のビルド環境。VS Code の Dev Containers 拡張機能でアタッチして開発する。
- **Wine**: Windows 用バイナリである `ISCC.exe` (Inno Setup のコマンドラインコンパイラ) を Linux 上で実行するための互換レイヤー。32bit プレフィックス (`WINEARCH=win32`) を使用。
- **Inno Setup 7**: コンテナのビルド時に [issrc](https://github.com/jrsoftware/issrc) の GitHub Releases からダウンロードし、Wine 上へサイレントインストール済み。
- **ヘルパースクリプト** (`/opt/bin`):
  - `iscc`: Unix パスを Windows パスへ変換してから `wine ISCC.exe` を呼び出すラッパー。
  - `wine-x11-run` / `waitonprocess`: Inno Setup 自体のインストール時など、仮想ディスプレイ (Xvfb) が必要な処理のためのユーティリティ。`ISCC.exe` によるコンパイル自体はディスプレイなしで実行できる。
- **`scripts/build.sh`**: コンテナ内で `iscc src/iss/setup.iss` を実行し、`output/AngularTauriSampleInstaller.exe` を生成するビルドラッパー。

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

### `scripts/build.sh` 実行時に表示されるエラーメッセージについて

`scripts/build.sh` の実行時、標準エラー出力に以下のような Wine のエラーメッセージが表示されることがありますが、ビルド結果には影響しないため無視して問題ありません（`output` フォルダにインストーラーが正常に生成され、`build.sh` の終了コードは `0` になります）。

```
error: XDG_RUNTIME_DIR is invalid or not set in the environment.
0048:err:vulkan:vulkan_init_once Failed to load libvulkan.so.1
0048:err:winediag:nodrv_CreateWindow Application tried to create a window, but no driver could be loaded.
0048:err:winediag:nodrv_CreateWindow L"The explorer process failed to start."
0048:err:systray:initialize_systray Could not create tray window
00c4:err:ntoskrnl:ZwLoadDriver failed to create driver L"\Registry\Machine\System\CurrentControlSet\Services\winebth": c00000e5
```

- `vulkan_init_once Failed to load libvulkan.so.1`: Wine が GPU/DirectX 機能検出のために Vulkan ライブラリを探しますが、コンテナには GPU も libvulkan も無いため失敗します。`ISCC.exe` はコマンドライン専用のコンパイラで描画処理を行わないため無関係です。
- `ZwLoadDriver failed to create driver ... winebth`（エラーコード: `c00000e5` = `STATUS_INTERNAL_ERROR`）: Wine 起動時に仮想 Bluetooth ドライバの初期化を試みますが、コンテナには Bluetooth サブシステムが無いため失敗します。これもインストーラーのビルド処理とは無関係です。

これらは Dockerfile の `ENV WINEDEBUG=-all,err+all`（エラーチャンネルを常に表示する設定）により出力されています。本当のビルドエラーもこのチャンネルに出力されるため、あえてメッセージ自体は抑制していません。

