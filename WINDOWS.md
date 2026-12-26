# WindowsでMoodle＋STACKを試す

## どこまで確認できるか

- **Windows x64 実機（Intel／AMD）** では、[Docker Desktop の動作要件](https://docs.docker.com/desktop/setup/install/windows-install/)を満たす PC で、WSL 2 と Linux コンテナーを使います。初回導入から採点までの実機検証は未完了です。
- **M2 Mac の Parallels Desktop 上の Windows 11 Arm** では、手順 2 の `--help` まで確認できます。[Parallels の制限](https://kb.parallels.com/en/129497)により WSL 2 に必要な入れ子仮想化が使えません。WSL 1 では代替できません。Docker を使う手順 3 以降は対応 PC で実施してください。Windows Arm 実機での動作は未検証です。

## 1. Git と Python を準備する

Windows の PowerShell を開きます。Make や Bash は不要です。まず導入済みのツールを確認します。

```powershell
git --version
py -3 --version
```

`py` が見つからない場合は `python --version` を試してください。どちらかで `Python 3.13.x` のように **3.10 以上のバージョン番号** が出れば使えます。`Python` とだけ表示される場合は下の「Python 本体を探す」に進みます。

未導入のものだけ、次の行を選んで実行します。winget がない場合は [Git for Windows](https://git-scm.com/downloads/win) と [Python for Windows](https://www.python.org/downloads/windows/) を利用できます。

```powershell
winget install --id Git.Git -e --source winget
winget install --id Python.Python.3.13 -e --source winget
```

インストール後は Windows Terminal と PowerShell のウィンドウをすべて閉じ、スタートメニューから PowerShell を開き直してバージョンを再確認します。

### Python 本体を探す

インストール済みでも `py` が見つからず、`python` がバージョンを表示しない場合に使います。

```powershell
where.exe py
where.exe python
winget list --name Python
Get-ChildItem "$env:LOCALAPPDATA\Programs\Python\Python*\python.exe" -File |
    Select-Object -ExpandProperty FullName
```

`WindowsApps\python.exe` だけが PATH 上にあり、起動できない場合は、最後のコマンドで見つけた本体を直接確認します。次は Arm64 版の例です。**実際に見つかったフォルダー名**に合わせてください（例：`Python313`）。

```powershell
$pythonDir = "$env:LOCALAPPDATA\Programs\Python\Python313-arm64"
& "$pythonDir\python.exe" --version
```

3.10 以上と確認できたら、今の PowerShell でだけ検索順を変更します。

```powershell
$env:Path = "$pythonDir;$env:Path"
python --version
```

そのまま同じウィンドウで手順 2 へ進めます。次回以降も使うには、スタートメニューで「環境変数」を検索し、ユーザー環境変数の `Path` に本体のあるフォルダーを追加して `WindowsApps` より上に移動します。既存の項目は残し、ターミナルを開き直します。本体が見つからない場合は Python のインストール先と PATH への追加設定を確認してください。

## 2. Docker なしで管理コマンドの起動を確認する

OneDrive やネットワークドライブの外にある個人用フォルダーで実行します。既に clone 済みなら、その作業フォルダーで最後の行だけ実行します。

```powershell
git clone https://github.com/yositomi-opu/MoodleSTACKSetup.git
cd MoodleSTACKSetup
.\moodle.cmd --help
```

`doctor` や `setup` を含むヘルプが出れば、Python と管理スクリプトの起動確認は完了です。`moodle.cmd` は `py` があれば `py -3`、なければ `python` を使います。`py` が古い Python を選ぶ場合は、動作確認済みの `python .\scripts\manage.py --help` で直接起動し、以降も同様にコマンドを置き換えられます。

## 3. Docker を確認する（対応 PC のみ）

[Docker Desktop for Windows](https://docs.docker.com/desktop/setup/install/windows-install/) を導入し、WSL 2 と仮想化を有効にします。管理者権限や再起動が必要な場合は管理者に相談してください。Docker Desktop を起動してエンジンの起動を待ち、PowerShell を開き直して作業フォルダーに戻ります。

```powershell
wsl --version
docker version
docker compose version
.\moodle.cmd doctor
```

`docker version` に Client と Server の両方が表示され、`doctor` で **Dockerの準備完了** と出たら次へ進みます。失敗した場合は下の「よくある停止箇所」を確認してください。

## 4. 初回起動

```powershell
.\moodle.cmd setup start
```

初回は公式ソース・イメージの取得とビルドで時間がかかります。setupはMoodleのGPLライセンスへ同意する公式CLIオプションを使います。失敗した場合は後続のstartを実行しません。

起動後に `.\moodle.cmd credentials` で初期パスワードを確認し、http://localhost:8088 を開いて `admin` でログインします。認証情報の出力を共有チャットやスクリーンショットへ含めないでください。ログイン後のパスワード変更後は初期パスワードは使えません。

既存cloneは作業内容を保存してから `git pull --ff-only` で更新します。既存サイトに対するsetupはDB更新を伴う場合があります。先に `backup` を実行して確認してください。`start`だけではソースを更新しません。

## 日常操作

```powershell
.\moodle.cmd start
.\moodle.cmd check
.\moodle.cmd status
.\moodle.cmd logs
.\moodle.cmd open
.\moodle.cmd stop
.\moodle.cmd restart
.\moodle.cmd backup
```

`stop`はDBと教材を保持します。backupは書込み処理を停止し、DB・ファイル・設定を `backups/日時/` に保存します。保存後は停止したままなので、確認後に `start` で再開します。失敗したバックアップには `FAILED` を付け、復元用として扱いません。PowerShellの `>` を介さずバイナリーで書くため、DBダンプとtarの文字コード変換を避けます。自動復元・データ削除コマンドはありません。

Make と `py -3` が使える場合は同じ作業フォルダーで `make setup start` も使えます。ネイティブPowerShellからの上記手順が基本です。WSL内でMac用の `scripts/manage.sh` を実行する方法は対象外です。ランチャーが使えない場合は `py -3 scripts/manage.py setup start` のようにPythonから直接呼び出せます。

## Windows 実機での確認項目

1. `doctor`でCompose・LinuxエンジンがOKになる。
2. `setup start`が完了し、ブラウザーでadminログインできる。
3. `check`でSTACK公式ヘルスチェック（CAS接続・数式・プロット等）が成功する。
4. コースでSTACK問題のXMLを1件取り込み、プレビュー表示・正答と誤答の採点を確認する。
5. 問題・コースを作成後に `stop` → `start` し、保持されることを確認する。
6. `setup start`を再実行し、同じ教材とログイン情報が保持されることを確認する。
7. `backup`でDBダンプ・ファイルアーカイブ・設定が保存され、再度 `start` できることを確認する。バックアップ復元試験は別途必要。

失敗報告には、Windowsの版・CPU（x64/Arm）・Docker/Python/Composeの版・実行したコマンド・エラーを添えてください。`.env`・初期パスワード・コースデータは添付しないでください。`credentials`はログ収集へ含めません。

## よくある停止箇所

| 表示・症状 | 確認 |
|---|---|
| `py`が見つからない | 手順 1 の「Python 本体を探す」を参照。`python --version`だけ通る場合は `python scripts/manage.py ...` も使用可能 |
| `Docker is not on PATH` | `where.exe docker` で CLI を確認。対応 PC で Docker Desktop 導入後にターミナルを開き直す。Mac 側だけにインストールしても Windows の PATH には入りません |
| Dockerが準備できない | Docker Desktopの起動、WSL 2、仮想化、大学PCの制限を確認 |
| Linux containersの案内 | Docker DesktopでLinuxコンテナーへ切替 |
| 8088が使用中 | 他アプリを確認し、`.env`のMOODLE_PORTだけ空きポートへ変更。既存サイトでは変更後にsetupで整合性を確認 |
| 初回取得・ビルド失敗 | Docker Hub/GitHubへの接続、プロキシ、ディスク空き容量を確認。失敗したままstartを続けない |
| STACKチェック失敗 | `logs`と`check`の出力を確認。Dockerのメモリー割当てとMaximaの状態も確認 |

`.env`はKEY=valueの設定ファイルです。PowerShellスクリプトとして実行しません。自動生成値を使用してください。DBと管理者パスワードの変更は単なる`.env`書換えだけでは既存DBへ反映されません。

## English

Use Windows x64, Docker Desktop with Linux containers (WSL 2 recommended), Git and Python 3.10+ via `py -3` or `python`. If `python --version` prints only “Python”, follow step 1 to locate the interpreter and put its directory first on PATH. Reopen Windows Terminal after installation. On an M2 Mac with Parallels, stop after `.\moodle.cmd --help` in step 2 because WSL 2 is unavailable. Windows Arm and full Windows Docker/Moodle operation remain unverified. On a supported PC, start Docker Desktop before running `doctor`; the launcher does not change OS settings or install dependencies.

In PowerShell, clone into a private local folder outside OneDrive, then run `.\moodle.cmd doctor`, `.\moodle.cmd setup start`, and `.\moodle.cmd credentials`. Open http://localhost:8088. Make and Bash are optional/unneeded; GNU Make installations with `py -3` can use `make setup start`. `py -3 scripts/manage.py setup start` is an alternative entry point. No PowerShell execution-policy changes are needed.

Versions remain pinned to Moodle 4.5.17 and STACK 4.13.1. Existing Docker project/volume names are retained. Repeat setup preserves credentials and uses Moodle's normal upgrade path; back up before upgrades. Backups stop writers, write binary bytes directly and leave services stopped. Keep `.env` and backups private using Windows folder permissions. No automatic restore or data reset is provided.

For acceptance, verify doctor, initial setup/login, official STACK healthcheck, XML import and correct/incorrect grading, stop/start persistence, repeated setup, and backup followed by restart. Unit tests cover orchestration only and do not establish successful Docker installation or grading. Report OS/CPU/Python/Docker/Compose versions and failing commands, excluding credentials and private course data.


## Moodle 5.3の追加

上記の導入準備後、別サイトを追加できます。

```powershell
.\moodle.cmd setup53 start53
.\moodle.cmd credentials53
.\moodle.cmd check53
```

URLは http://localhost:8090、設定は`.env53`です。4.5のデータや認証情報を置き換えません。Windows 実機での確認項目の各操作は、`setup53`／`start53`／`stop53`／`check53`／`backup53`へ読み替えて確認してください。Windows実機のDocker・ブラウザー・採点確認は未実施です。

English: To add the isolated 5.3 site, run `.\moodle.cmd setup53 start53`, then credentials53 and check53. Use http://localhost:8090. The earlier acceptance checklist applies with 53-suffixed actions; Windows Docker/browser/grading validation is still required.
