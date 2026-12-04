@echo off
rem ss against the sockets of any Windows: something always listens on TCP, as port 135 does.
setlocal
set "T=%TEMP%\banix-ss-test.%RANDOM%.txt"
call "%BIN%\ss" -tln >"%T%"
findstr /r /c:"^State  *Recv-Q Send-Q Local Address:Port  *Peer Address:Port$" "%T%" >NUL && echo ok ss -tln header
findstr /r /c:"^LISTEN  *0  *0  *[0-9.:\[\]a-f%%]*  *[0-9.:\[\]a-f%%*]*" "%T%" >NUL && echo ok ss -tln rows
findstr /r /c:"^ESTAB" /c:"^TIME-WAIT" "%T%" >NUL || echo ok ss -l shows listening only
call "%BIN%\ss" -tulpn >"%T%"
findstr /r /c:"^Netid State  *Recv-Q Send-Q Local Address:Port  *Peer Address:Port Process$" "%T%" >NUL && echo ok ss -tulpn header
findstr /c:",pid=" "%T%" >NUL && echo ok ss -p
call "%BIN%\ss" -s >"%T%"
findstr /r /c:"^Total: [0-9]" "%T%" >NUL && findstr /r /c:"^TCP:  *[0-9]* (estab [0-9]*, closed" "%T%" >NUL && echo ok ss -s
call "%BIN%\ss" -H -t >"%T%"
findstr /b /c:"State " "%T%" >NUL || echo ok ss -H
call "%BIN%\ss" --bogus 2>&1
echo rc %errorlevel%
del "%T%" >NUL 2>&1
