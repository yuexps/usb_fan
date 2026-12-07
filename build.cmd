@echo off
chcp 65001 > nul
setlocal EnableDelayedExpansion

echo ==================================================
echo   USB Fan 双架构编译与打包 (x86 + arm)
echo ==================================================

set CGO_ENABLED=0
set GOOS=linux

:: 1. 构建 x86 版本
echo [1/2] 正在编译 Linux amd64 并打包 x86 .fpk ...
set GOARCH=amd64
go build -trimpath -ldflags="-s -w" -o app\server\usb_fan main.go
if %ERRORLEVEL% NEQ 0 goto COMPILE_FAIL

pwsh -NoProfile -Command "(Get-Content -Raw -Encoding UTF8 manifest) -replace '(?m)^platform\s*=.*','platform              = x86' | Set-Content -NoNewline -Encoding UTF8 manifest"
fnpack.exe build
if %ERRORLEVEL% NEQ 0 goto PACK_FAIL
move /Y yuexps-usb-fan.fpk yuexps-usb-fan-x86.fpk > nul

:: 2. 构建 arm 版本
echo [2/2] 正在编译 Linux arm64 并打包 arm .fpk ...
set GOARCH=arm64
go build -trimpath -ldflags="-s -w" -o app\server\usb_fan main.go
if %ERRORLEVEL% NEQ 0 goto COMPILE_FAIL

pwsh -NoProfile -Command "(Get-Content -Raw -Encoding UTF8 manifest) -replace '(?m)^platform\s*=.*','platform              = arm' | Set-Content -NoNewline -Encoding UTF8 manifest"
fnpack.exe build
if %ERRORLEVEL% NEQ 0 goto PACK_FAIL
move /Y yuexps-usb-fan.fpk yuexps-usb-fan-arm.fpk > nul

:: 恢复 manifest 默认 platform
pwsh -NoProfile -Command "(Get-Content -Raw -Encoding UTF8 manifest) -replace '(?m)^platform\s*=.*','platform              = x86' | Set-Content -NoNewline -Encoding UTF8 manifest"

echo ==================================================
echo [成功] 双架构 FNOS 应用打包完成！
echo   - yuexps-usb-fan-x86.fpk
echo   - yuexps-usb-fan-arm.fpk
echo ==================================================
goto END

:COMPILE_FAIL
echo [错误] 编译失败，请检查上面输出的 Go 错误信息！
goto END

:PACK_FAIL
echo [错误] FNOS 应用打包失败，请检查上面输出！
goto END

:END
pause
endlocal
