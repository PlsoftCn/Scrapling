@echo off
chcp 65001 >nul
setlocal enabledelayedexpansion
cd /d "%~dp0"
title Scrapling 启动器 - D:\GtHbProj\Scrapling
set PY=.venv\Scripts\python.exe
set SCRAPLING=.venv\Scripts\scrapling.exe

:menu
cls
echo ============================================================
echo  Scrapling  v0.5.2  启动器
echo  %CD%
echo ------------------------------------------------------------
echo  采集请遵守目标站 robots.txt 与 ToS，只取公开可采集数据
echo ============================================================
echo.
echo   [1] 创建虚拟环境并安装依赖   (uv venv + pip install -e .[shell])
echo   [2] 安装浏览器组件           (scrapling install)
echo   [3] 打开交互式抓取 Shell     (scrapling shell)
echo   [4] 抓取单个页面为文件       (scrapling extract get)
echo   [5] 启动 MCP 服务器          (scrapling-mcp，供 AI 客户端接入)
echo   [6] 环境自检                 (python / 依赖 / 浏览器组件)
echo   [7] 打开官方文档
echo   [0] 退出
echo.
set /p choice=请输入编号后回车:

if "%choice%"=="1" goto setup
if "%choice%"=="2" goto browsers
if "%choice%"=="3" goto shell_go
if "%choice%"=="4" goto extract_go
if "%choice%"=="5" goto mcp_go
if "%choice%"=="6" goto check
if "%choice%"=="7" goto docs
if "%choice%"=="0" exit /b 0
goto menu

:setup
echo.
if exist "%PY%" (
  echo 虚拟环境已存在，直接安装/更新依赖...
) else (
  echo 创建虚拟环境 .venv ...
  where uv >nul 2>&1 && (uv venv .venv) || (python -m venv .venv)
)
echo 安装依赖（首次约 2-5 分钟）...
if exist "C:\Users\%USERNAME%\.local\bin\uv.exe" (
  "C:\Users\%USERNAME%\.local\bin\uv.exe" pip install -e ".[shell]" --python "%PY%"
) else (
  "%PY%" -m pip install -U pip
  "%PY%" -m pip install -e ".[shell]"
)
echo.
echo 完成。下一步建议执行 [2] 安装浏览器组件。
pause
goto menu

:browsers
echo.
if not exist "%SCRAPLING%" (echo 未找到 scrapling 命令，请先执行 [1]。& pause & goto menu)
echo 下载 Playwright 浏览器内核（数百 MB，网络慢时耐心等）...
"%SCRAPLING%" install
echo.
pause
goto menu

:shell_go
if not exist "%SCRAPLING%" (echo 未找到 scrapling，请先执行 [1]。 & pause & goto menu)
cls
"%SCRAPLING%" shell
goto menu

:extract_go
if not exist "%SCRAPLING%" (echo 未找到 scrapling，请先执行 [1]。 & pause & goto menu)
echo.
echo 请先确认该页面对外公开、允许采集。
set /p url=目标 URL（回车默认 https://quotes.toscrape.com/ ）:
if "%url%"=="" set url=https://quotes.toscrape.com/
set /p out=输出文件名（回车默认 output.md）:
if "%out%"=="" set out=output.md
echo.
"%SCRAPLING%" extract get "%url%" "%out%"
echo.
if exist "%out%" echo 已生成 %CD%\%out%
pause
goto menu

:mcp_go
if not exist ".venv\Scripts\scrapling-mcp.exe" (echo 未找到 scrapling-mcp，请先执行 [1]。 & pause & goto menu)
echo.
echo 启动 MCP 服务器（默认 HTTP，Ctrl+C 结束）。接入方式见官方文档 AI 章节。
.venv\Scripts\scrapling-mcp.exe
pause
goto menu

:check
echo.
if exist "%PY%" ("%PY%" --version) else (echo   虚拟环境未创建)
if exist "%PY%" ("%PY%" -c "import scrapling,sys;print('   scrapling',scrapling.__version__)" 2>nul || echo   依赖未安装)
if exist "%PY%" ("%PY%" -c "import playwright;print('   playwright ok')" 2>nul || echo   浏览器组件未安装)
where uv >nul 2>&1 && echo   uv 可用 || echo   uv 不在 PATH
pause
goto menu

:docs
start "" "https://scrapling.readthedocs.io/"
goto menu
