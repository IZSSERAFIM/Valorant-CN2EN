@echo off
setlocal EnableDelayedExpansion

:: ============================================================
:: VALORANT 一键真实拉伸工具
:: ============================================================

chcp 65001 >nul
title VALORANT 一键真实拉伸工具

:MENU
cls
echo.
echo ============================================================
echo                VALORANT 一键真实拉伸工具
echo ============================================================
echo.

:: ============================================================
:: 分辨率选择（循环等待用户输入，回车确认）
:: ============================================================

:RESOLUTION_INPUT
echo 请选择需要设置的分辨率：
echo.
echo  1. 3840 x 2160
echo  2. 2560 x 1440
echo  3. 1920 x 1200
echo  4. 1920 x 1080
echo  5. 1680 x 1050
echo  6. 1600 x 1200
echo  7. 1600 x 900
echo  8. 1440 x 1080
echo  9. 1440 x 900
echo 10. 1366 x 768
echo 11. 1280 x 960
echo 12. 1280 x 800
echo 13. 1280 x 720
echo 14. 1024 x 768
echo 15. 800 x 600
echo.

set "RES_CHOICE="
set /P "RES_CHOICE=请输入对应编号（1-15），按回车确认："

:: 去除首尾空格
for /f "tokens=* delims= " %%a in ("!RES_CHOICE!") do set "RES_CHOICE=%%a"

if "!RES_CHOICE!"=="" (
    echo.
    echo [错误] 输入不能为空！
    echo.
    pause
    goto RESOLUTION_INPUT
)

if "!RES_CHOICE!"=="1" (
    set WIDTH=3840
    set HEIGHT=2160
) else if "!RES_CHOICE!"=="2" (
    set WIDTH=2560
    set HEIGHT=1440
) else if "!RES_CHOICE!"=="3" (
    set WIDTH=1920
    set HEIGHT=1200
) else if "!RES_CHOICE!"=="4" (
    set WIDTH=1920
    set HEIGHT=1080
) else if "!RES_CHOICE!"=="5" (
    set WIDTH=1680
    set HEIGHT=1050
) else if "!RES_CHOICE!"=="6" (
    set WIDTH=1600
    set HEIGHT=1200
) else if "!RES_CHOICE!"=="7" (
    set WIDTH=1600
    set HEIGHT=900
) else if "!RES_CHOICE!"=="8" (
    set WIDTH=1440
    set HEIGHT=1080
) else if "!RES_CHOICE!"=="9" (
    set WIDTH=1440
    set HEIGHT=900
) else if "!RES_CHOICE!"=="10" (
    set WIDTH=1366
    set HEIGHT=768
) else if "!RES_CHOICE!"=="11" (
    set WIDTH=1280
    set HEIGHT=960
) else if "!RES_CHOICE!"=="12" (
    set WIDTH=1280
    set HEIGHT=800
) else if "!RES_CHOICE!"=="13" (
    set WIDTH=1280
    set HEIGHT=720
) else if "!RES_CHOICE!"=="14" (
    set WIDTH=1024
    set HEIGHT=768
) else if "!RES_CHOICE!"=="15" (
    set WIDTH=800
    set HEIGHT=600
) else (
    echo.
    echo [错误] 无效的编号！请输入 1 到 15 之间的数字。
    echo.
    pause
    goto RESOLUTION_INPUT
)

echo.
echo 已选择分辨率：
echo !WIDTH! x !HEIGHT!
echo.

:: ============================================================
:: 输入 VALORANT live 目录（循环等待用户输入，回车确认）
:: ============================================================

:INPUT_PATH

echo ============================================================
echo 请输入 VALORANT 安装目录
echo （必须精确到 live 文件夹）
echo.
echo 示例：
echo C:\WeGameApps\rail_apps\无畏契约(2001715)\live
echo C:\Program Files (x86)\Tencent Games\VALORANT\live
echo ============================================================
echo.

set "LIVE_DIR="
set /P "LIVE_DIR=安装目录："

:: 删除首尾引号，支持拖拽文件夹
if "!LIVE_DIR:~0,1!"=="""" (
    set "LIVE_DIR=!LIVE_DIR:~1!"
)

if "!LIVE_DIR:~-1!"=="""" (
    set "LIVE_DIR=!LIVE_DIR:~0,-1!"
)

:: 去除首尾空格
for /f "tokens=* delims= " %%a in ("!LIVE_DIR!") do set "LIVE_DIR=%%a"

:: 检查输入是否为空
if "!LIVE_DIR!"=="" (
    echo.
    echo [错误] 路径不能为空！
    echo.
    pause
    goto INPUT_PATH
)

:: 检查目录是否存在
if not exist "!LIVE_DIR!" (
    echo.
    echo [错误] 目录不存在：!LIVE_DIR!
    echo.
    pause
    goto INPUT_PATH
)

:: 检查是否以 \live 结尾
set "LAST5=!LIVE_DIR:~-5!"
if /I not "!LAST5!"=="\live" (
    echo.
    echo [错误] 路径必须以 \live 结尾！
    echo 当前路径：!LIVE_DIR!
    echo.
    pause
    goto INPUT_PATH
)

:: 检查 VALORANT 文件结构
if not exist "!LIVE_DIR!\ShooterGame\Saved\Config" (
    echo.
    echo [错误] 当前目录不是有效的 VALORANT live 目录。
    echo 未找到 ShooterGame\Saved\Config 文件夹。
    echo.
    pause
    goto INPUT_PATH
)

echo.
echo 当前游戏目录：
echo !LIVE_DIR!
echo.

:: ============================================================
:: 查找 GameUserSettings.ini
:: ============================================================

echo ============================================================
echo 正在扫描配置文件...
echo ============================================================
echo.

set FOUND=0

for /d %%U in ("!LIVE_DIR!\ShooterGame\Saved\Config\*") do (
    if exist "%%U\WindowsClient\GameUserSettings.ini" (
        set /a FOUND+=1
        echo ------------------------------------------------------------
        echo 找到配置文件：
        echo %%U\WindowsClient\GameUserSettings.ini
        echo.
        call :PatchConfig "%%U\WindowsClient\GameUserSettings.ini"
    )
)

if %FOUND% EQU 0 (
    echo.
    echo ============================================================
    echo 未找到 GameUserSettings.ini
    echo.
    echo 请确认：
    echo 1. 输入的是 live 文件夹
    echo 2. 游戏已经启动过一次
    echo 3. 配置文件没有被删除
    echo ============================================================
    echo.
    pause
    goto MENU
)

echo.
echo ============================================================
echo 修改完成！
echo ============================================================
echo.
echo 共修改 %FOUND% 个配置文件。
echo.
echo 设置：
echo 分辨率              : !WIDTH! x !HEIGHT!
echo 全屏模式            : 2
echo Letterbox           : False
echo VSync               : False
echo 动态分辨率          : False
echo.
echo 原配置已备份：
echo GameUserSettings.ini.bak
echo.

:ASK_RESTART
set "RESTART_CHOICE="
set /P "RESTART_CHOICE=是否继续修改其他配置？(Y/N)，按回车确认："
if /I "!RESTART_CHOICE!"=="Y" goto MENU
if /I "!RESTART_CHOICE!"=="N" exit /b
if /I "!RESTART_CHOICE!"=="YES" goto MENU
if /I "!RESTART_CHOICE!"=="NO" exit /b
echo [错误] 请输入 Y 或 N
echo.
pause
goto ASK_RESTART

:: ============================================================
:: 修改配置函数
:: ============================================================

:PatchConfig
set "INI_FILE=%~1"

if not exist "%INI_FILE%" exit /b

echo 正在备份...
copy /Y "%INI_FILE%" "%INI_FILE%.bak" >nul

echo 正在修改...

powershell -NoProfile -ExecutionPolicy Bypass -Command ^
"$txt = Get-Content -LiteralPath '%INI_FILE%';" ^
"$txt = $txt `
-replace '^ResolutionSizeX=.*','ResolutionSizeX=!WIDTH!' `
-replace '^ResolutionSizeY=.*','ResolutionSizeY=!HEIGHT!' `
-replace '^LastUserConfirmedResolutionSizeX=.*','LastUserConfirmedResolutionSizeX=!WIDTH!' `
-replace '^LastUserConfirmedResolutionSizeY=.*','LastUserConfirmedResolutionSizeY=!HEIGHT!' `
-replace '^LastConfirmedFullscreenMode=.*','LastConfirmedFullscreenMode=2' `
-replace '^PreferredFullscreenMode=.*','PreferredFullscreenMode=2' `
-replace '^FullscreenMode=.*','FullscreenMode=2' `
-replace '^Mature=.*','Mature=en-US' `
-replace '^bShouldLetterbox=.*','bShouldLetterbox=False' `
-replace '^bLastConfirmedShouldLetterbox=.*','bLastConfirmedShouldLetterbox=False' `
-replace '^bUseVSync=.*','bUseVSync=False' `
-replace '^bUseDynamicResolution=.*','bUseDynamicResolution=False';" ^
"Set-Content -LiteralPath '%INI_FILE%' -Value $txt"

echo 修改完成。
echo.
exit /b
