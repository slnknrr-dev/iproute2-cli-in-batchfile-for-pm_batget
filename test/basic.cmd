@echo off
rem ip shows the loopback and routes on any machine, and survives every adapter name.
setlocal
set "hit="&for /f "delims=" %%L in ('call "%BIN%\ip" -br l ^| "%SystemRoot%\System32\findstr.exe" /b /c:"lo "') do set "hit=1"
if defined hit (echo ok ip -br l shows lo) else (echo FAIL ip -br l)
for %%A in ("a" "-br a" "l" "r" "-4 r" "n") do call :clean %%~A
goto :eof
:clean
call "%BIN%\ip" %* >"%TEMP%\banix-ip-test.txt" 2>&1
set "rc=%errorlevel%"
"%SystemRoot%\System32\findstr.exe" /c:"was unexpected" "%TEMP%\banix-ip-test.txt" >NUL 2>&1
if not errorlevel 1 (echo FAIL ip %*: batch syntax error& goto :eof)
if "%rc%" == "0" (echo ok ip %*) else (echo FAIL ip %*: exit %rc%)
goto :eof
