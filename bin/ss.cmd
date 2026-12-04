@rem ss([-tulanpHs46]): N in env:ERRORLEVEL
@rem   listSocketsLikeIproute2Ss(options)
:ss
@set ".argp.code=1"
@for %%V in (t u l a p H s 4 6) do @set ".ss.%%V="
@goto .argp.parse

@rem arg: -t --tcp
:arg[-t][--tcp]
@set ".ss.t=1"&@goto .argp.next

@rem arg: -u --udp
:arg[-u][--udp]
@set ".ss.u=1"&@goto .argp.next

@rem arg: -l --listening
:arg[-l][--listening]
@set ".ss.l=1"&@goto .argp.next

@rem arg: -a --all
:arg[-a][--all]
@set ".ss.a=1"&@goto .argp.next

@rem arg: -n --numeric -r --resolve -e --extended -o --options -i --info -m --memory
:arg[-n][--numeric][-r][--resolve][-e][--extended][-o][--options][-i][--info][-m][--memory]
@goto .argp.next

@rem arg: -p --processes
:arg[-p][--processes]
@set ".ss.p=1"&@goto .argp.next

@rem arg: -H --no-header
:arg[-H][--no-header]
@set ".ss.H=1"&@goto .argp.next

@rem arg: -s --summary
:arg[-s][--summary]
@set ".ss.s=1"&@goto .argp.next

@rem arg: -4 --ipv4
:arg[-4][--ipv4]
@set ".ss.4=1"&@goto .argp.next

@rem arg: -6 --ipv6
:arg[-6][--ipv6]
@set ".ss.6=1"&@goto .argp.next

@rem arg: -h --help
:arg[-h][--help]
@echo Usage: %~n0 [ OPTIONS ]
@echo(
@echo    -h, --help          this message
@echo    -V, --version       output version information
@echo    -n, --numeric       don't resolve service names ^(always^)
@echo    -a, --all           display all sockets
@echo    -l, --listening     display listening sockets
@echo    -p, --processes     show process using socket
@echo    -s, --summary       show socket usage summary
@echo    -4, --ipv4          display only IP version 4 sockets
@echo    -6, --ipv6          display only IP version 6 sockets
@echo    -t, --tcp           display only TCP sockets
@echo    -u, --udp           display only UDP sockets
@echo    -H, --no-header     Suppress header line
@echo(
@echo The sockets come from netstat -ano; Recv-Q and Send-Q are always 0.
@call :.ss.clean&@goto .argp.stop

@rem arg: -V --version
:arg[-V][--version]
@echo %~n0 (banix iproute2) 0.2
@call :.ss.clean&@goto .argp.stop

@rem main(): N in env:ERRORLEVEL
@rem   readNetstatThenPrintTheChosenSockets()
:main
  @if NOT "%argc%" == "0" (@for /f "tokens=1* delims==" %%A in ('@set argv[1] 2^>NUL') do @if "%%A" == "argv[1]" @echo(%~n0: unknown argument '%%B'>&2)
  @if NOT "%argc%" == "0" (@call :.ss.clean&@set "ERRORLEVEL=1"&@goto .std.err.out)
  @if NOT defined .ss.t @if NOT defined .ss.u (@set ".ss.t=1"&@set ".ss.u=1"&@set ".ss.both=1")
  @if defined .ss.t @if defined .ss.u (@set ".ss.both=1")
  @if defined .ss.s (@call :.ss.summary&@goto main.done)
@call :.ss.list
  :main.done
@call :.ss.clean&@set "ERRORLEVEL=0"&@goto .std.err.out

@rem ss.list(): void
@rem   printSocketTable()
:.ss.list
@set ".ss.tmp=%TEMP%\ss.%RANDOM%%RANDOM%.txt"
@setlocal EnableDelayedExpansion
@if defined .ss.p @for /f "tokens=1,2 delims=," %%A in ('@call "%SystemRoot%\System32\tasklist.exe" /fo csv /nh 2^>NUL') do @set "pn.%%~B=%%~A"
@set "wl=17"&@set "wp=17"&@set "n=0"
@type NUL >"!.ss.tmp!"
@for /f "tokens=1-5" %%A in ('@call "%SystemRoot%\System32\netstat.exe" -ano 2^>NUL') do @(
  set "proto=" & set "st=" & set "pid="
  if /i "%%A" == "TCP" (set "proto=tcp" & set "st=%%D" & set "pid=%%E")
  if /i "%%A" == "UDP" (set "proto=udp" & set "pid=%%D" & if "%%C" == "*:*" (set "st=UNCONN") else (set "st=ESTAB"))
  if defined proto (
    set "loc=%%B" & set "rem=%%C" & set "ok=1"
    if "!proto!" == "tcp" if not defined .ss.t set "ok="
    if "!proto!" == "udp" if not defined .ss.u set "ok="
    if defined .ss.4 if "!loc:~0,1!" == "[" set "ok="
    if defined .ss.6 if not "!loc:~0,1!" == "[" set "ok="
    if "!st!" == "LISTENING" set "st=LISTEN"
    if "!st!" == "ESTABLISHED" set "st=ESTAB"
    set "st=!st:_=-!"
    set "lis="
    if "!st!" == "LISTEN" set "lis=1"
    if "!st!" == "UNCONN" if "!rem!" == "*:*" set "lis=1"
    if defined lis if not defined .ss.l if not defined .ss.a set "ok="
    if not defined lis if defined .ss.l if not defined .ss.a set "ok="
    if defined ok (
      if "!rem:~-2!" == ":0" set "rem=!rem:~0,-2!:*"
      set "nm="
      if defined .ss.p for %%P in ("!pid!") do @set "nm=!pn.%%~P!"
      if defined nm (>>"!.ss.tmp!" echo(!proto! !st! !loc! !rem! users:^(^("!nm!",pid=!pid!,fd=0^)^)) else (>>"!.ss.tmp!" echo(!proto! !st! !loc! !rem!)
      set "t=!loc!" & set "l=0"
      for %%Q in (64 32 16 8 4 2 1) do @if not "!t:~%%Q,1!" == "" (set /a "l+=%%Q" & set "t=!t:~%%Q!")
      set /a "l+=1"
      if !l! gtr !wl! set "wl=!l!"
      set "t=!rem!" & set "l=0"
      for %%Q in (64 32 16 8 4 2 1) do @if not "!t:~%%Q,1!" == "" (set /a "l+=%%Q" & set "t=!t:~%%Q!")
      set /a "l+=1"
      if !l! gtr !wp! set "wp=!l!"
    )
  )
)
@set "sp=                                                                "
@if not defined .ss.H (
  set "h=Local Address:Port!sp!" & set "g=Peer Address:Port!sp!"
  set "head=State      Recv-Q Send-Q !h:~0,%wl%! Peer Address:Port"
  if defined .ss.p set "head=State      Recv-Q Send-Q !h:~0,%wl%! !g:~0,%wp%! Process"
  if defined .ss.both (echo(Netid !head!) else (echo(!head!)
)
@for /f "usebackq tokens=1-4*" %%A in ("!.ss.tmp!") do @(
  set "st=%%B!sp!" & set "a=%%C!sp!" & set "b=%%D!sp!"
  if "%%E" == "" (set "row=!st:~0,10! 0      0      !a:~0,%wl%! %%D") else (set "row=!st:~0,10! 0      0      !a:~0,%wl%! !b:~0,%wp%! %%E")
  if defined .ss.both (set "nid=%%A!sp!" & echo(!nid:~0,5! !row!) else (echo(!row!)
)
@endlocal
@del "%.ss.tmp%" >NUL 2>NUL
@goto :eof

@rem ss.summary(): void
@rem   printSocketCountsByState()
:.ss.summary
@setlocal EnableDelayedExpansion
@set "tcp=0"&@set "udp=0"&@set "est=0"&@set "tw=0"&@set "lis=0"&@set "t4=0"&@set "t6=0"&@set "u4=0"&@set "u6=0"
@for /f "tokens=1-4" %%A in ('@call "%SystemRoot%\System32\netstat.exe" -ano 2^>NUL') do @(
  if /i "%%A" == "TCP" (
    set /a "tcp+=1"
    if "%%D" == "ESTABLISHED" set /a "est+=1"
    if "%%D" == "TIME_WAIT" set /a "tw+=1"
    if "%%D" == "LISTENING" set /a "lis+=1"
    set "x=%%B" & if "!x:~0,1!" == "[" (set /a "t6+=1") else (set /a "t4+=1")
  )
  if /i "%%A" == "UDP" (set /a "udp+=1" & set "x=%%B" & if "!x:~0,1!" == "[" (set /a "u6+=1") else (set /a "u4+=1"))
)
@set /a "all=tcp+udp"&@set /a "closed=tcp-est-lis-tw"
@echo Total: !all!
@echo TCP:   !tcp! (estab !est!, closed !closed!, orphaned 0, timewait !tw!)
@echo(
@echo Transport Total     IP        IPv6
@set "a=!all!          "&@set "b=!tcp!          "&@set "c=!t4!          "&@set "d=!t6!          "&@set "e=!udp!          "&@set "g=!u4!          "
@echo RAW       0         0         0
@echo UDP       !e:~0,10!!g:~0,10!!u6!
@echo TCP       !b:~0,10!!c:~0,10!!t6!
@echo INET      !a:~0,10!
@echo FRAG      0         0         0
@endlocal
@goto :eof

@rem ss.clean(): void
@rem   removeCommandVariables()
:.ss.clean
@for %%P in (.ss. argv[ argk[) do @for /f "delims==" %%V in ('@set %%P 2^>NUL') do @set "%%V="
@set "argc="
@goto :eof

@rem argp.parse(args...): goto main
@rem   parseCommandLineArgumentsInCallerFrame(commandLine)
:.argp.parse
@set ".argp.src=%~f0"&@set ".argp.name=%~n0"&@set ".argp.cli="
  @if NOT exist "%~f0" (@for %%E in (.cmd .bat) do @if exist "%~f0%%E" @set ".argp.src=%~f0%%E")
  :.argp.parse.init
@call "%~dp0..\..\.balib\argp\argp.cmd" :.argp.begin
  @if defined .argp.err (@goto .argp.parse.fail)
  :.argp.parse.cap
@call "%~dp0..\..\.balib\argp\argp.cmd" :.argp.cap.pre
@(
  @echo on
  @for %%# in (%%#) do rem # %1 #
) >"%.argp.tmp%"
@call "%~dp0..\..\.balib\argp\argp.cmd" :.argp.cap.post
  @if defined .argp.end (@goto .argp.parse.run)
@shift /1
@goto .argp.parse.cap
  :.argp.parse.run
@call "%~dp0..\..\.balib\argp\argp.cmd" :.argp.step
  @if defined .argp.err (@goto .argp.parse.fail)
  @if defined .argp.done (@goto .argp.parse.done)
@call :%.argp.hit%
  @if defined .argp.halt (@set ".argp.halt="&@goto .std.err.out)
@goto .argp.parse.run
  :.argp.parse.done
  @if defined .argp.cli (@echo(argc=%argc%&@call "%~dp0..\..\.balib\argp\argp.cmd" :.argp.clean&@set "ERRORLEVEL=0"&@goto .std.err.out)
@call "%~dp0..\..\.balib\argp\argp.cmd" :.argp.clean
@goto main
  :.argp.parse.fail
@call "%~dp0..\..\.balib\argp\argp.cmd" :.argp.fail.out
@goto .std.err.out

@rem argp.next(): void
@rem   returnFromHandlerToParser()
:.argp.next
@goto :eof

@rem argp.stop(): void in env:.argp.halt
@rem   endProgramFromHandler()
:.argp.stop
@call "%~dp0..\..\.balib\argp\argp.cmd" :.argp.clean all
@set ".argp.halt=1"&@goto :eof

@rem argp.take(): goto .argp.ret
@rem   takeValueForHandler()
:.argp.take
@call "%~dp0..\..\.balib\argp\argp.cmd" :.argp.pop
@goto %.argp.ret%

@rem argp.peek(): goto .argp.ret
@rem   lookAtNextWordForHandler()
:.argp.peek
@call "%~dp0..\..\.balib\argp\argp.cmd" :.argp.look
@goto %.argp.ret%

@rem argp.need(): void in env:.argp.halt ERRORLEVEL
@rem   failForMissingValue()
:.argp.need
@call "%~dp0..\..\.balib\argp\argp.cmd" :.argp.need.err
  :.argp.fail
@call "%~dp0..\..\.balib\argp\argp.cmd" :.argp.fail.out
@set ".argp.halt=1"&@goto :eof

@rem std.errOut(): N in env:ERRORLEVEL
@rem   returnFrozenErrorLevel()
:.std.err.out
  @set "ERRORLEVEL="&@call "%WinDir%\System32\cmd.exe" /D /K @exit /B %ERRORLEVEL%
