@rem ip([-4] [-br] [-o] [-c] OBJECT [COMMAND [ARGS]]): N in env:ERRORLEVEL
@rem   showOrManipulateDevicesAddressesRoutesAndNeighbours(options, object, command)
:ip
@set ".argp.code=255"&@set ".ip.br="&@set ".ip.one="&@set ".ip.fam="
@goto .argp.parse

@rem arg: -4 -6
:arg[-4]
@set ".ip.fam=4"&@goto .argp.next
:arg[-6]
@set ".ip.fam=6"&@goto .argp.next

@rem arg: -br -brief
:arg[-br][-brief][--brief]
@set ".ip.br=1"&@goto .argp.next

@rem arg: -o -oneline
:arg[-o][-oneline][--oneline]
@set ".ip.one=1"&@goto .argp.next

@rem arg: accepted and ignored
:arg[-c][-color][--color][-d][-details][-s][-stats][-statistics][-h][-human][-human-readable]
@goto .argp.next

@rem arg: -V -Version
:arg[-V][-Version][--version]
@echo %~n0 utility, banix-0.1
@set ".ip.br="&@set ".ip.one="&@set ".ip.fam="&@goto .argp.stop

@rem arg: --help
:arg[--help][-help]
@call :.ip.usage
@set ".ip.br="&@set ".ip.one="&@set ".ip.fam="&@goto .argp.stop

@rem main(): N in env:ERRORLEVEL
@rem   dispatchObject()
:main
@set ".ip.rc=0"&@set ".ip.j=0"
  @if "%.ip.fam%" == "6" (@echo(%~n0: banix ip handles IPv4 only>&2&@set ".ip.rc=1"&@goto main.end)
@call :.ip.arg
  @if NOT defined .ip.w (@call :.ip.usage>&2&@set ".ip.rc=255"&@goto main.end)
@set ".ip.obj="
@for %%O in (link address route neighbour neighbor help) do @if NOT defined .ip.obj @call :.ip.pick %%O
  @if "%.ip.obj%" == "neighbor" (@set ".ip.obj=neighbour")
  @if "%.ip.obj%" == "help" (@call :.ip.usage&@goto main.end)
  @if NOT defined .ip.obj (@for /f "delims=" %%W in ("%.ip.w%") do @echo(Object "%%W" is unknown, try "%~n0 help".>&2)
  @if NOT defined .ip.obj (@set ".ip.rc=255"&@goto main.end)
@call :.ip.load
@call :.ip.do.%.ip.obj%
  :main.end
@call "%~dp0..\..\.balib\ifname\ifname.cmd" :.ifn.clean&@call :.ip.clean&@set "ERRORLEVEL=%.ip.rc%"&@goto .std.err.out

@rem ip.usage(): void
@rem   printUsage()
:.ip.usage
@echo Usage: %~n0 [ OPTIONS ] OBJECT { COMMAND ^| help }
@echo where  OBJECT := { link ^| address ^| route ^| neigh }
@echo        OPTIONS := { -4 ^| -br[ief] ^| -o[neline] ^| -c[olor] ^| -V[ersion] }
@echo(
@echo        %~n0 link [ show [ [dev] NAME ] ]
@echo        %~n0 link set [dev] NAME { up ^| down ^| mtu MTU }
@echo        %~n0 address [ show [ [dev] NAME ] ]
@echo        %~n0 address { add ^| del } IFADDR[/PLEN] dev NAME
@echo        %~n0 route [ show [ dev NAME ] ]
@echo        %~n0 route { add ^| del } { default ^| PREFIX } [ via ADDR ] [ dev NAME ] [ metric N ]
@echo        %~n0 neigh [ show [ dev NAME ] ]
@echo        %~n0 neigh add ADDR lladdr LLADDR dev NAME
@echo        %~n0 neigh { del ADDR ^| flush } [ dev NAME ]
@echo(
@echo banix: IPv4 only; NAME is a Linux name (eth0, wlan0, lo) or a connection name.
@echo Changes go through netsh, route and arp and need an elevated prompt;
@echo BANIX_DRYRUN=1 prints those commands instead of running them.
@goto :eof

@rem ip.arg(): S in env:.ip.w
@rem   nextCommandWord()
:.ip.arg
@set /a ".ip.j+=1"
@set ".ip.w="
  @if %.ip.j% GTR %argc% (@goto :eof)
@call set ".ip.w=%%argv[%.ip.j%]%%"
@goto :eof

@rem ip.is(full): B in env:.ip.m
@rem   wordIsAbbreviationOf(wordIn.ip.w, fullWord)
:.ip.is
@set ".ip.m="&@set ".ip.f=%~1"
  @if NOT defined .ip.w (@set ".ip.m=0"&@goto :eof)
@for /l %%N in (1,1,24) do @if NOT defined .ip.m @call :.ip.is.n %%N
@goto :eof
  :.ip.is.n
@call set ".ip.t=%%.ip.w:~%~1%%"
  @if defined .ip.t (@goto :eof)
@call set ".ip.t=%%.ip.f:~0,%~1%%"
  @if "%.ip.t%" == "%.ip.w%" (@set ".ip.m=1") else (@set ".ip.m=0")
@goto :eof

@rem ip.pick(full): S in env:.ip.obj
@rem   chooseObjectIfWordAbbreviatesIt(fullWord)
:.ip.pick
@call :.ip.is %~1
  @if "%.ip.m%" == "1" (@set ".ip.obj=%~1")
@goto :eof

@rem ip.which(fullWords...): S in env:.ip.verb
@rem   chooseFirstCommandTheWordAbbreviates(fullWords)
:.ip.which
@set ".ip.verb="
@for %%C in (%*) do @if NOT defined .ip.verb @call :.ip.which.c %%C
@goto :eof
  :.ip.which.c
@call :.ip.is %~1
  @if "%.ip.m%" == "1" (@set ".ip.verb=%~1")
@goto :eof

@rem ip.load(): void in env:.ip.n .ip.<field>[i] .ip.ord .ip.byip.<addr>
@rem   readInterfacesAddressesIndexesAndMacs()
:.ip.load
@set ".ip.n=0"&@set ".ip.i="
@for /f "delims=" %%L in ('@call "%WinDir%\System32\netsh.exe" interface ip show config 2^>NUL') do @set ".ip.l=%%L"&@call :.ip.load.line
@set ".ip.dash="
@for /f "tokens=1-3*" %%A in ('@call "%WinDir%\System32\netsh.exe" interface show interface 2^>NUL') do @set ".ip.l=%%D"&@set ".ip.t=%%A"&@set ".ip.cs=%%B"&@call :.ip.load.state
@set ".ip.dash="
@for /f "tokens=1-4*" %%A in ('@call "%WinDir%\System32\netsh.exe" interface ipv4 show interfaces 2^>NUL') do @set ".ip.l=%%E"&@set ".ip.t=%%A"&@set ".ip.v=%%C"&@set ".ip.cs=%%D"&@call :.ip.load.idx
@for %%G in (getmac.exe) do @if NOT "%%~$PATH:G" == "" @for /f "tokens=1,3 delims=," %%A in ('@call "%%~$PATH:G" /v /fo csv /nh 2^>NUL') do @set ".ip.l=%%~A"&@set ".ip.t=%%~B"&@call :.ip.load.mac
@call "%~dp0..\..\.balib\ifname\ifname.cmd" :.ifn.load
@for /l %%I in (1,1,%.ip.n%) do @call :.ip.load.lx %%I
@call :.ip.order
@for %%V in (l t v k cs dash pq fi i f) do @set ".ip.%%V="
@goto :eof
  :.ip.load.line
@set ".ip.l=%.ip.l:"={q}%"
  @if NOT "%.ip.l:~0,1%" == " " (@goto .ip.load.head)
  @if NOT defined .ip.i (@goto :eof)
@set ".ip.v="
@for /f "tokens=1* delims=:" %%A in ("%.ip.l%") do @for /f "tokens=*" %%V in ("%%B") do @set ".ip.v=%%V"
  @if NOT defined .ip.v (@goto :eof)
@set /a ".ip.fi+=1"
  @if "%.ip.fi%" == "1" (@set ".ip.dhcp[%.ip.i%]=%.ip.v%"&@goto :eof)
@call :.ip.kind
  @if "%.ip.k%" == "quad" (@set ".ip.pq=%.ip.v%"&@goto :eof)
  @if NOT "%.ip.k%" == "prefix" (@goto :eof)
  @if NOT defined .ip.pq (@goto :eof)
@for /f "tokens=1" %%A in ("%.ip.v%") do @for /f "tokens=2 delims=/" %%B in ("%%A") do @call set ".ip.addr[%.ip.i%]=%%.ip.addr[%.ip.i%]%% %.ip.pq%/%%B"
@set ".ip.pq="
@goto :eof
  :.ip.load.head
@set ".ip.t=%.ip.l:*{q}=%"
  @if "%.ip.t%" == "%.ip.l%" (@set ".ip.i="&@goto :eof)
@set /a ".ip.n+=1"
@set ".ip.i=%.ip.n%"&@set ".ip.fi=0"&@set ".ip.pq="
@set ".ip.name[%.ip.n%]=%.ip.t:~0,-3%"
@set ".ip.up[%.ip.n%]=1"
@goto :eof
  :.ip.load.state
  @if "%.ip.t:~0,3%" == "---" (@set ".ip.dash=1"&@goto :eof)
  @if NOT defined .ip.dash (@goto :eof)
  @if NOT defined .ip.l (@goto :eof)
@call :.ip.find
  @if defined .ip.f (@goto .ip.load.state.cr)
@set /a ".ip.n+=1"
@set ".ip.f=%.ip.n%"
@set ".ip.name[%.ip.n%]=%.ip.l%"
  :.ip.load.state.cr
  @if /i "%.ip.cs%" == "Connected" (@set ".ip.cr[%.ip.f%]=1")
@goto :eof
  :.ip.load.idx
  @if "%.ip.t:~0,3%" == "---" (@set ".ip.dash=1"&@goto :eof)
  @if NOT defined .ip.dash (@goto :eof)
  @if NOT defined .ip.l (@goto :eof)
@call :.ip.find
  @if NOT defined .ip.f (@goto :eof)
@set ".ip.idx[%.ip.f%]=%.ip.t%"&@set ".ip.mtu[%.ip.f%]=%.ip.v%"
  @if /i "%.ip.cs%" == "connected" (@set ".ip.cr[%.ip.f%]=1")
@goto :eof
  :.ip.load.mac
  @if NOT defined .ip.t (@goto :eof)
@call :.ip.find
  @if NOT defined .ip.f (@goto :eof)
  @if "%.ip.t:-=%" == "%.ip.t%" (@goto :eof)
@set ".ip.t=%.ip.t:-=:%"
@for %%C in (a b c d e f) do @call set ".ip.t=%%.ip.t:%%C=%%C%%"
@set ".ip.mac[%.ip.f%]=%.ip.t%"
@goto :eof
  :.ip.load.lx
@call set ".ip.t=%%.ip.name[%~1]%%"
@call "%~dp0..\..\.balib\ifname\ifname.cmd" :.ifn.of.win "%.ip.t%"
@set ".ip.lx[%~1]=%.ifn.r%"
@call set ".ip.v=x%%.ip.addr[%~1]%%"
  @if "%.ip.v:~2,4%" == "127." (@set ".ip.lx[%~1]=lo"&@set ".ip.lo[%~1]=1")
  @if /i "%.ifn.r%" == "lo" (@set ".ip.lo[%~1]=1")
  @if NOT defined .ip.lo[%~1] @if NOT defined .ifn.r (@set ".ip.lx[%~1]=%.ip.t%")
@call set ".ip.v=%%.ip.addr[%~1]%%"
  @if NOT defined .ip.v (@goto :eof)
@for %%A in (%.ip.v%) do @for /f "delims=/" %%B in ("%%A") do @set ".ip.byip.%%B=%~1"
@goto :eof

@rem ip.order(): S in env:.ip.ord
@rem   indexesSortedByInterfaceIndex()
:.ip.order
@set ".ip.ord="&@set ".ip.max=0"
@for /l %%I in (1,1,%.ip.n%) do @call :.ip.order.max %%I
@for /l %%I in (1,1,%.ip.n%) do @call :.ip.order.fill %%I
@for /l %%K in (1,1,%.ip.max%) do @if defined .ip.at.%%K @call set ".ip.ord=%%.ip.ord%% %%.ip.at.%%K%%"
@for /f "delims==" %%V in ('@set .ip.at. 2^>NUL') do @set "%%V="
@goto :eof
  :.ip.order.max
@call set ".ip.t=%%.ip.idx[%~1]%%"
  @if NOT defined .ip.t (@goto :eof)
  @if %.ip.t% GTR %.ip.max% (@set ".ip.max=%.ip.t%")
@set ".ip.at.%.ip.t%=%~1"
@goto :eof
  :.ip.order.fill
  @if defined .ip.idx[%~1] (@goto :eof)
@set /a ".ip.max+=1"
@set ".ip.idx[%~1]=%.ip.max%"&@set ".ip.at.%.ip.max%=%~1"
@goto :eof

@rem ip.kind(): S in env:.ip.k
@rem   classifyValueByShape(valueIn.ip.v)
:.ip.kind
@set ".ip.k=text"
  @if NOT defined .ip.v (@goto :eof)
@set ".ip.t=x%.ip.v%"
@for %%D in (0 1 2 3 4 5 6 7 8 9) do @call set ".ip.t=%%.ip.t:%%D=%%"
  @if "%.ip.t%" == "x" (@set ".ip.k=num"&@goto :eof)
  @if "%.ip.t%" == "x..." (@set ".ip.k=quad"&@goto :eof)
  @if "%.ip.t%" == "x.../" (@set ".ip.k=cidr"&@goto :eof)
@set ".ip.t=%.ip.v:/=%"
  @if "%.ip.t%" == "%.ip.v%" (@goto :eof)
@set ".ip.t=%.ip.v:(=%"
  @if NOT "%.ip.t%" == "%.ip.v%" (@set ".ip.k=prefix")
@goto :eof

@rem ip.find(): N in env:.ip.f
@rem   findInterfaceByConnectionName(nameIn.ip.l)
:.ip.find
@set ".ip.f="
@for /l %%I in (1,1,%.ip.n%) do @if NOT defined .ip.f @call :.ip.find.cmp %%I
@goto :eof
  :.ip.find.cmp
@call set ".ip.c=%%.ip.name[%~1]%%"
  @if /i "%.ip.c%" == "%.ip.l%" (@set ".ip.f=%~1")
@set ".ip.c="
@goto :eof

@rem ip.dev(): N in env:.ip.d
@rem   findInterfaceByLinuxOrConnectionName(nameIn.ip.w)
:.ip.dev
@set ".ip.d="
@for /l %%I in (1,1,%.ip.n%) do @if NOT defined .ip.d @call :.ip.dev.cmp %%I
  @if NOT defined .ip.d (@for /f "delims=" %%W in ("%.ip.w%") do @echo(Device "%%W" does not exist.>&2)
  @if NOT defined .ip.d (@set ".ip.rc=1")
@goto :eof
  :.ip.dev.cmp
@call set ".ip.t=%%.ip.lx[%~1]%%"
  @if /i "%.ip.t%" == "%.ip.w%" (@set ".ip.d=%~1"&@goto :eof)
@call set ".ip.t=%%.ip.name[%~1]%%"
  @if /i "%.ip.t%" == "%.ip.w%" (@set ".ip.d=%~1")
@goto :eof

@rem ip.mask(prefixLength): S in env:.ip.mask
@rem   prefixLengthToDottedMask(prefixLength)
:.ip.mask
@set ".ip.mask="
@for %%O in (0 8 16 24) do @call :.ip.mask.oct %~1 %%O
@set ".ip.mask=%.ip.mask:~1%"
@goto :eof
  :.ip.mask.oct
@set /a ".ip.t=%~1-%~2"
  @if %.ip.t% GTR 8 (@set ".ip.t=8")
  @if %.ip.t% LSS 0 (@set ".ip.t=0")
@set /a ".ip.t=(255<<(8-%.ip.t%))&255"
@set ".ip.mask=%.ip.mask%.%.ip.t%"
@goto :eof

@rem ip.plen(mask): N in env:.ip.plen
@rem   dottedMaskToPrefixLength(mask)
:.ip.plen
@set ".ip.plen=0"
@for /f "tokens=1-4 delims=." %%A in ("%~1") do @for %%O in (%%A %%B %%C %%D) do @for %%P in ("255 8" "254 7" "252 6" "248 5" "240 4" "224 3" "192 2" "128 1") do @for /f "tokens=1,2" %%X in (%%P) do @if "%%O" == "%%X" @set /a ".ip.plen+=%%Y"
@goto :eof

@rem ip.bcast(address/len): S in env:.ip.bc
@rem   broadcastOfAddressAndPrefix(cidr)
:.ip.bcast
@set ".ip.bc="&@set ".ip.ba="&@set ".ip.bl=32"
@for /f "tokens=1,2 delims=/" %%A in ("%~1") do @set ".ip.ba=%%A"&@set ".ip.bl=%%B"
@call :.ip.mask %.ip.bl%
@for /f "tokens=1-4 delims=." %%A in ("%.ip.ba%") do @for /f "tokens=1-4 delims=." %%E in ("%.ip.mask%") do @call :.ip.bcast.oct %%A %%E&@call :.ip.bcast.oct %%B %%F&@call :.ip.bcast.oct %%C %%G&@call :.ip.bcast.oct %%D %%H
@set ".ip.bc=%.ip.bc:~1%"
@goto :eof
  :.ip.bcast.oct
@set /a ".ip.t=(%~1|(~%~2&255))&255"
@set ".ip.bc=%.ip.bc%.%.ip.t%"
@goto :eof

@rem ip.cidr(word): S in env:.ip.na .ip.nl .ip.mask
@rem   parseAddressWithOptionalPrefix(wordIn.ip.w, defaultLength)
:.ip.cidr
@set ".ip.na="&@set ".ip.nl=%~1"
@set ".ip.v=%.ip.w%"&@call :.ip.kind
  @if "%.ip.k%" == "quad" (@set ".ip.na=%.ip.w%")
  @if "%.ip.k%" == "cidr" (@for /f "tokens=1,2 delims=/" %%A in ("%.ip.w%") do @set ".ip.na=%%A"&@set ".ip.nl=%%B")
  @if /i "%.ip.w%" == "default" (@set ".ip.na=0.0.0.0"&@set ".ip.nl=0")
  @if NOT defined .ip.na (@goto .ip.cidr.bad)
@for /f "tokens=1-4 delims=." %%A in ("%.ip.na%") do @for %%O in (%%A %%B %%C %%D) do @if %%O GTR 255 @set ".ip.na="
  @if NOT defined .ip.na (@goto .ip.cidr.bad)
@set ".ip.v=%.ip.nl%"&@call :.ip.kind
  @if NOT "%.ip.k%" == "num" (@goto .ip.cidr.bad)
  @if %.ip.nl% GTR 32 (@goto .ip.cidr.bad)
@call :.ip.mask %.ip.nl%
@goto :eof
  :.ip.cidr.bad
@set ".ip.na="
@for /f "delims=" %%W in ("%.ip.w%") do @echo(Error: any valid prefix is expected rather than "%%W".>&2
@set ".ip.rc=1"
@goto :eof

@rem ip.root(): B in env:.ip.root
@rem   isElevatedOrDryRun()
:.ip.root
@set ".ip.root=1"
  @if defined BANIX_DRYRUN (@goto :eof)
@"%WinDir%\System32\net.exe" session >NUL 2>NUL
  @if NOT errorlevel 1 (@goto :eof)
@"%WinDir%\System32\fltmc.exe" >NUL 2>NUL
  @if NOT errorlevel 1 (@goto :eof)
@set ".ip.root="&@set ".ip.rc=2"
@echo(RTNETLINK answers: Operation not permitted>&2
@goto :eof

@rem ip.exec(): N in env:.ip.rc
@rem   runOrPrintSystemCommand(programIn.ip.exe, argumentsIn.ip.cmd)
:.ip.exec
  @if defined BANIX_DRYRUN (@echo(+ %.ip.exe% %.ip.cmd%&@goto :eof)
@"%WinDir%\System32\%.ip.exe%.exe" %.ip.cmd% >NUL
  @if errorlevel 1 (@echo(RTNETLINK answers: %.ip.exe% refused the change>&2&@set ".ip.rc=2")
@goto :eof

@rem ip.do.link(): N in env:.ip.rc
@rem   linkObject(argv[2..argc])
:.ip.do.link
@call :.ip.arg
@call :.ip.which show list lst set help
  @if NOT defined .ip.w (@goto .ip.show.link)
  @if "%.ip.verb%" == "set" (@goto .ip.link.set)
  @if "%.ip.verb%" == "help" (@goto .ip.usage)
  @if defined .ip.verb (@call :.ip.arg&@goto .ip.show.link)
@goto .ip.unknown

@rem ip.do.address(): N in env:.ip.rc
@rem   addressObject(argv[2..argc])
:.ip.do.address
@call :.ip.arg
@call :.ip.which show list lst add delete help
  @if NOT defined .ip.w (@goto .ip.show.addr)
  @if "%.ip.verb%" == "add" (@goto .ip.addr.add)
  @if "%.ip.verb%" == "delete" (@goto .ip.addr.del)
  @if "%.ip.verb%" == "help" (@goto .ip.usage)
  @if defined .ip.verb (@call :.ip.arg&@goto .ip.show.addr)
@goto .ip.unknown

@rem ip.unknown(): N in env:.ip.rc
@rem   reportUnknownCommand(wordIn.ip.w)
:.ip.unknown
@for /f "delims=" %%W in ("%.ip.w%") do @echo(Command "%%W" is unknown, try "%~n0 %.ip.obj% help".>&2
@set ".ip.rc=255"
@goto :eof

@rem ip.show.select(): N in env:.ip.sel
@rem   parseShowSelectors(argv[j..argc])
:.ip.show.select
@set ".ip.sel="&@set ".ip.sel.up="
  :.ip.show.select.loop
  @if NOT defined .ip.w (@goto :eof)
  @if "%.ip.w%" == "dev" (@call :.ip.arg)
  @if NOT defined .ip.w (@echo(Command line is not complete. Try option "help">&2&@set ".ip.rc=255"&@goto :eof)
  @if "%.ip.w%" == "up" (@set ".ip.sel.up=1"&@call :.ip.arg&@goto .ip.show.select.loop)
@call :.ip.dev
  @if NOT defined .ip.d (@goto :eof)
@set ".ip.sel=%.ip.d%"
@call :.ip.arg
@goto .ip.show.select.loop

@rem ip.show.link(): N in env:.ip.rc
@rem   printLinks(selectors)
:.ip.show.link
@set ".ip.mode=link"&@goto .ip.show
@rem ip.show.addr(): N in env:.ip.rc
@rem   printAddresses(selectors)
:.ip.show.addr
@set ".ip.mode=addr"
  :.ip.show
@call :.ip.show.select
  @if NOT "%.ip.rc%" == "0" (@goto :eof)
@for %%I in (%.ip.ord%) do @call :.ip.print %%I
@goto :eof

@rem ip.print(index): void
@rem   printOneInterfaceInChosenStyle(interfaceIndex)
:.ip.print
  @if defined .ip.sel @if NOT "%.ip.sel%" == "%~1" (@goto :eof)
@for %%F in (name lx idx mtu up cr mac addr dhcp lo) do @call set ".ip.s.%%F=%%.ip.%%F[%~1]%%"
  @if defined .ip.sel.up @if NOT defined .ip.s.up (@goto .ip.print.end)
@set ".ip.s.car=%.ip.s.cr%"
  @if NOT defined .ip.s.car @if defined .ip.s.addr (@set ".ip.s.car=1")
@set ".ip.t=#%.ip.s.addr%"
  @if "%.ip.t:~2,8%" == "169.254." @if NOT defined .ip.s.cr (@set ".ip.s.car=")
  @if NOT defined .ip.s.mtu (@set ".ip.s.mtu=1500")
@set ".ip.s.fl=BROADCAST,MULTICAST"&@set ".ip.s.st=DOWN"
  @if defined .ip.s.up (@set ".ip.s.fl=NO-CARRIER,BROADCAST,MULTICAST,UP")
  @if defined .ip.s.up @if defined .ip.s.car (@set ".ip.s.fl=BROADCAST,MULTICAST,UP,LOWER_UP"&@set ".ip.s.st=UP")
  @if defined .ip.s.lo (@set ".ip.s.fl=LOOPBACK,UP,LOWER_UP"&@set ".ip.s.st=UNKNOWN"&@set ".ip.s.mtu=65536"&@set ".ip.s.mac=00:00:00:00:00:00")
@set ".ip.s.ll=link/ether %.ip.s.mac% brd ff:ff:ff:ff:ff:ff"
  @if NOT defined .ip.s.mac (@set ".ip.s.ll=link/none")
  @if defined .ip.s.lo (@set ".ip.s.ll=link/loopback 00:00:00:00:00:00 brd 00:00:00:00:00:00")
@set ".ip.s.alt="
  @if /i NOT "%.ip.s.lx%" == "%.ip.s.name%" (@set ".ip.s.alt=%.ip.s.name%")
@for %%F in (lx alt) do @call :.ip.print.esc %%F
  @if defined .ip.br (@goto .ip.print.brief)
  @if "%.ip.mode%" == "addr" @if defined .ip.one (@goto .ip.print.addrs)
  @if defined .ip.one (@echo(%.ip.s.idx%: %.ip.s.lx%: ^<%.ip.s.fl%^> mtu %.ip.s.mtu% state %.ip.s.st%\    %.ip.s.ll%&@goto .ip.print.end)
@echo(%.ip.s.idx%: %.ip.s.lx%: ^<%.ip.s.fl%^> mtu %.ip.s.mtu% state %.ip.s.st%
@echo(    %.ip.s.ll%
  :.ip.print.addrs
  @if "%.ip.mode%" == "addr" @if defined .ip.s.addr (@for %%A in (%.ip.s.addr%) do @call :.ip.print.inet %%A)
  @if NOT defined .ip.one @if defined .ip.s.alt (@echo(    altname %.ip.s.alt%)
@goto .ip.print.end
  :.ip.print.brief
@set ".ip.t=%.ip.s.lx%                "
  @if "%.ip.s.lx:~16%" == "" (@set ".ip.t=%.ip.t:~0,16%") else (@set ".ip.t=%.ip.s.lx% ")
@set ".ip.v=%.ip.s.st%              "
  @if "%.ip.mode%" == "link" (@echo(%.ip.t%%.ip.v:~0,14%%.ip.s.mac% ^<%.ip.s.fl%^>&@goto .ip.print.end)
@set ".ip.s.addr=#%.ip.s.addr%"
@echo(%.ip.t%%.ip.v:~0,14%%.ip.s.addr:~2%
  :.ip.print.end
@for /f "delims==" %%V in ('@set .ip.s. 2^>NUL') do @set "%%V="
@goto :eof
  :.ip.print.esc
@call set ".ip.t=%%.ip.s.%~1%%"
  @if NOT defined .ip.t (@goto :eof)
@set ".ip.t=%.ip.t:^=^^%"
@set ".ip.t=%.ip.t:&=^&%"
@set ".ip.t=%.ip.t:)=^)%"
@set ".ip.t=%.ip.t:|=^|%"
@set ".ip.t=%.ip.t:<=^<%"
@set ".ip.t=%.ip.t:>=^>%"
@set ".ip.s.%~1=%.ip.t%"
@goto :eof
  :.ip.print.inet
@call :.ip.bcast %~1
@set ".ip.t=brd %.ip.bc% scope global "
@for /f "tokens=1,2 delims=." %%A in ("%~1") do @if "%%A.%%B" == "169.254" @set ".ip.t=brd %.ip.bc% scope link "
  @if /i "%.ip.s.dhcp%" == "Yes" (@set ".ip.t=%.ip.t%dynamic ")
  @if defined .ip.s.lo (@set ".ip.t=scope host ")
  @if defined .ip.one (@echo(%.ip.s.idx%: %.ip.s.lx%    inet %~1 %.ip.t%%.ip.s.lx%\       valid_lft forever preferred_lft forever&@goto :eof)
@echo(    inet %~1 %.ip.t%%.ip.s.lx%
@echo(       valid_lft forever preferred_lft forever
@goto :eof

@rem ip.link.set(): N in env:.ip.rc
@rem   changeLinkStateOrMtu(argv[j..argc])
:.ip.link.set
@call :.ip.arg
  @if "%.ip.w%" == "dev" (@call :.ip.arg)
  @if NOT defined .ip.w (@echo(Not enough of information: "dev" argument is required.>&2&@set ".ip.rc=255"&@goto :eof)
@call :.ip.dev
  @if NOT defined .ip.d (@goto :eof)
@call set ".ip.wn=%%.ip.name[%.ip.d%]%%"
@set ".ip.todo="
  :.ip.link.set.loop
@call :.ip.arg
  @if NOT defined .ip.w (@goto .ip.link.set.run)
  @if "%.ip.w%" == "up" (@set ".ip.todo=%.ip.todo% admin#enabled"&@goto .ip.link.set.loop)
  @if "%.ip.w%" == "down" (@set ".ip.todo=%.ip.todo% admin#disabled"&@goto .ip.link.set.loop)
  @if NOT "%.ip.w%" == "mtu" (@goto .ip.link.set.bad)
@call :.ip.arg
@set ".ip.v=%.ip.w%"&@call :.ip.kind
  @if NOT "%.ip.k%" == "num" (@goto .ip.link.set.bad)
@set ".ip.todo=%.ip.todo% mtu#%.ip.w%"
@goto .ip.link.set.loop
  :.ip.link.set.bad
  @if NOT defined .ip.w (@set ".ip.w=(nothing)")
@for /f "delims=" %%W in ("%.ip.w%") do @echo(Error: argument "%%W" is wrong: banix supports up, down and mtu N>&2
@set ".ip.rc=255"
@goto :eof
  :.ip.link.set.run
  @if NOT defined .ip.todo (@goto :eof)
@call :.ip.root
  @if NOT defined .ip.root (@goto :eof)
@for %%T in (%.ip.todo%) do @call :.ip.link.set.one %%T
@goto :eof
  :.ip.link.set.one
@set ".ip.t=%~1"
@set ".ip.t=%.ip.t:#==%"
  @if "%.ip.t:~0,4%" == "mtu=" (@set ".ip.exe=netsh"&@set .ip.cmd=interface ipv4 set subinterface "%.ip.wn%" %.ip.t% store=persistent&@goto .ip.exec)
@set ".ip.exe=netsh"&@set .ip.cmd=interface set interface name="%.ip.wn%" %.ip.t%
@goto .ip.exec

@rem ip.addr.add(): N in env:.ip.rc
@rem   addAddressToInterface(argv[j..argc])
:.ip.addr.add
@set ".ip.av=add"&@goto .ip.addr.change
@rem ip.addr.del(): N in env:.ip.rc
@rem   removeAddressFromInterface(argv[j..argc])
:.ip.addr.del
@set ".ip.av=delete"
  :.ip.addr.change
@set ".ip.na="&@set ".ip.d="&@set ".ip.aa="&@set ".ip.am="
  :.ip.addr.loop
@call :.ip.arg
  @if NOT defined .ip.w (@goto .ip.addr.run)
  @if "%.ip.w%" == "dev" (@call :.ip.arg&@goto .ip.addr.dev)
  @if "%.ip.w%" == "local" (@call :.ip.arg)
@call :.ip.cidr 32
  @if NOT defined .ip.na (@goto :eof)
@set ".ip.aa=%.ip.na%"&@set ".ip.am=%.ip.mask%"
@goto .ip.addr.loop
  :.ip.addr.dev
@call :.ip.dev
  @if NOT defined .ip.d (@goto :eof)
@goto .ip.addr.loop
  :.ip.addr.run
  @if NOT defined .ip.aa (@echo(Not enough information: "local" or address is required.>&2&@set ".ip.rc=255"&@goto :eof)
  @if NOT defined .ip.d (@echo(Not enough information: "dev" argument is required.>&2&@set ".ip.rc=255"&@goto :eof)
@call set ".ip.wn=%%.ip.name[%.ip.d%]%%"
@call :.ip.root
  @if NOT defined .ip.root (@goto :eof)
@set ".ip.exe=netsh"
  @if "%.ip.av%" == "add" (@set .ip.cmd=interface ip add address "%.ip.wn%" %.ip.aa% %.ip.am%) else (@set .ip.cmd=interface ip delete address "%.ip.wn%" %.ip.aa%)
@goto .ip.exec

@rem ip.do.route(): N in env:.ip.rc
@rem   routeObject(argv[2..argc])
:.ip.do.route
@call :.ip.arg
@call :.ip.which show list lst add delete help
  @if NOT defined .ip.w (@goto .ip.route.show)
  @if "%.ip.verb%" == "add" (@goto .ip.route.add)
  @if "%.ip.verb%" == "delete" (@goto .ip.route.del)
  @if "%.ip.verb%" == "help" (@goto .ip.usage)
  @if defined .ip.verb (@call :.ip.arg&@goto .ip.route.show)
@goto .ip.unknown

@rem ip.route.show(): N in env:.ip.rc
@rem   printMainTableFromRoutePrint(selectors)
:.ip.route.show
@set ".ip.sel="
  @if "%.ip.w%" == "dev" (@call :.ip.arg)
  @if defined .ip.w (@call :.ip.dev)
  @if defined .ip.w @if NOT defined .ip.d (@goto :eof)
  @if defined .ip.w (@set ".ip.sel=%.ip.d%")
@for /f "tokens=1-5" %%A in ('@call "%WinDir%\System32\route.exe" print 2^>NUL') do @call :.ip.route.row "%%A" "%%B" "%%C" "%%D" "%%E"
@goto :eof
  :.ip.route.row
@set ".ip.v=%~1"&@call :.ip.kind
  @if NOT "%.ip.k%" == "quad" (@goto :eof)
@set ".ip.v=%~5"&@call :.ip.kind
  @if NOT "%.ip.k%" == "num" (@goto :eof)
@set ".ip.rd=%~1"&@set ".ip.rm=%~2"&@set ".ip.rg=%~3"&@set ".ip.ri=%~4"&@set ".ip.rx=%~5"
  @if "%.ip.rm%" == "240.0.0.0" (@goto :eof)
  @if "%.ip.rd:~0,4%" == "127." (@goto :eof)
@set ".ip.v=%.ip.rg%"&@call :.ip.kind
  @if NOT "%.ip.k%" == "quad" (@set ".ip.rg=")
  @if "%.ip.rg%" == "%.ip.ri%" (@set ".ip.rg=")
  @if "%.ip.rm%" == "255.255.255.255" @if NOT defined .ip.rg (@goto :eof)
@set ".ip.rn="
@call set ".ip.rn=%%.ip.byip.%.ip.ri%%%"
  @if defined .ip.sel @if NOT "%.ip.sel%" == "%.ip.rn%" (@goto :eof)
@set ".ip.rdev=%.ip.ri%"
  @if defined .ip.rn (@call set ".ip.rdev=%%.ip.lx[%.ip.rn%]%%")
@set ".ip.rdev=%.ip.rdev:^=^^%"
@set ".ip.rdev=%.ip.rdev:&=^&%"
@set ".ip.rdev=%.ip.rdev:)=^)%"
@set ".ip.rdev=%.ip.rdev:|=^|%"
@set ".ip.rdev=%.ip.rdev:<=^<%"
@set ".ip.rdev=%.ip.rdev:>=^>%"
@call :.ip.plen %.ip.rm%
@set ".ip.rt=%.ip.rd%/%.ip.plen%"
  @if "%.ip.rt%" == "0.0.0.0/0" (@set ".ip.rt=default")
  @if defined .ip.rg (@echo(%.ip.rt% via %.ip.rg% dev %.ip.rdev% metric %.ip.rx%) else (@echo(%.ip.rt% dev %.ip.rdev% proto kernel scope link src %.ip.ri% metric %.ip.rx%)
@goto :eof

@rem ip.route.add(): N in env:.ip.rc
@rem   addRouteThroughRouteExe(argv[j..argc])
:.ip.route.add
@set ".ip.av=add"&@goto .ip.route.change
@rem ip.route.del(): N in env:.ip.rc
@rem   deleteRouteThroughRouteExe(argv[j..argc])
:.ip.route.del
@set ".ip.av=delete"
  :.ip.route.change
@for %%V in (ra rm gw d met) do @set ".ip.%%V="
  :.ip.route.loop
@call :.ip.arg
  @if NOT defined .ip.w (@goto .ip.route.run)
  @if "%.ip.w%" == "via" (@call :.ip.arg&@goto .ip.route.via)
  @if "%.ip.w%" == "dev" (@call :.ip.arg&@goto .ip.route.dev)
  @if "%.ip.w%" == "metric" (@call :.ip.arg&@goto .ip.route.met)
  @if "%.ip.w%" == "to" (@call :.ip.arg)
@call :.ip.cidr 32
  @if NOT defined .ip.na (@goto :eof)
@set ".ip.ra=%.ip.na%"&@set ".ip.rm=%.ip.mask%"
@goto .ip.route.loop
  :.ip.route.via
@set ".ip.v=%.ip.w%"&@call :.ip.kind
  @if NOT "%.ip.k%" == "quad" (@goto .ip.route.bad)
@set ".ip.gw=%.ip.w%"
@goto .ip.route.loop
  :.ip.route.dev
@call :.ip.dev
  @if NOT defined .ip.d (@goto :eof)
@goto .ip.route.loop
  :.ip.route.met
@set ".ip.v=%.ip.w%"&@call :.ip.kind
  @if NOT "%.ip.k%" == "num" (@goto .ip.route.bad)
@set ".ip.met=%.ip.w%"
@goto .ip.route.loop
  :.ip.route.bad
  @if NOT defined .ip.w (@set ".ip.w=(nothing)")
@for /f "delims=" %%W in ("%.ip.w%") do @echo(Error: argument "%%W" is wrong>&2
@set ".ip.rc=255"
@goto :eof
  :.ip.route.run
  @if NOT defined .ip.ra (@echo(Error: a destination prefix or "default" is required.>&2&@set ".ip.rc=255"&@goto :eof)
  @if defined .ip.d @if NOT defined .ip.gw (@call set ".ip.gw=%%.ip.addr[%.ip.d%]%%")
  @if defined .ip.gw (@for /f "tokens=1 delims=/ " %%A in ("%.ip.gw%") do @set ".ip.gw=%%A")
  @if "%.ip.av%" == "add" @if NOT defined .ip.gw (@echo(Error: "via" or a "dev" with an address is required.>&2&@set ".ip.rc=255"&@goto :eof)
@call :.ip.root
  @if NOT defined .ip.root (@goto :eof)
@set ".ip.exe=route"&@set ".ip.cmd=%.ip.av% %.ip.ra% mask %.ip.rm% %.ip.gw%"
  @if defined .ip.met (@set ".ip.cmd=%.ip.cmd% metric %.ip.met%")
  @if defined .ip.d @if "%.ip.av%" == "add" (@call set ".ip.cmd=%.ip.cmd% if %%.ip.idx[%.ip.d%]%%")
@goto .ip.exec

@rem ip.do.neighbour(): N in env:.ip.rc
@rem   neighbourObject(argv[2..argc])
:.ip.do.neighbour
@call :.ip.arg
@call :.ip.which show list lst add delete flush help
  @if NOT defined .ip.w (@goto .ip.neigh.show)
  @if "%.ip.verb%" == "add" (@goto .ip.neigh.change)
  @if "%.ip.verb%" == "delete" (@goto .ip.neigh.change)
  @if "%.ip.verb%" == "flush" (@goto .ip.neigh.change)
  @if "%.ip.verb%" == "help" (@goto .ip.usage)
  @if defined .ip.verb (@call :.ip.arg&@goto .ip.neigh.show)
@goto .ip.unknown

@rem ip.neigh.show(): N in env:.ip.rc
@rem   printArpCache(selectors)
:.ip.neigh.show
@set ".ip.sel="&@set ".ip.ri="
  @if "%.ip.w%" == "dev" (@call :.ip.arg)
  @if defined .ip.w (@call :.ip.dev)
  @if defined .ip.w @if NOT defined .ip.d (@goto :eof)
  @if defined .ip.w (@set ".ip.sel=%.ip.d%")
@for /f "tokens=1-4" %%A in ('@call "%WinDir%\System32\arp.exe" -a 2^>NUL') do @call :.ip.neigh.row "%%A" "%%B" "%%C" "%%D"
@goto :eof
  :.ip.neigh.row
  @if "%~3" == "---" (@set ".ip.ri=%~2"&@goto :eof)
  @if NOT defined .ip.ri (@goto :eof)
@set ".ip.v=%~1"&@call :.ip.kind
  @if NOT "%.ip.k%" == "quad" (@goto :eof)
@set ".ip.t=%~2"
  @if NOT defined .ip.t (@goto :eof)
  @if "%.ip.t:-=%" == "%.ip.t%" (@goto :eof)
  @if /i "%.ip.t%" == "ff-ff-ff-ff-ff-ff" (@goto :eof)
@for /f "tokens=1 delims=." %%O in ("%~1") do @if %%O GEQ 224 (@goto :eof)
@set ".ip.rn="
@call set ".ip.rn=%%.ip.byip.%.ip.ri%%%"
  @if defined .ip.sel @if NOT "%.ip.sel%" == "%.ip.rn%" (@goto :eof)
@set ".ip.rdev=%.ip.ri%"
  @if defined .ip.rn (@call set ".ip.rdev=%%.ip.lx[%.ip.rn%]%%")
@set ".ip.rdev=%.ip.rdev:^=^^%"
@set ".ip.rdev=%.ip.rdev:&=^&%"
@set ".ip.rdev=%.ip.rdev:)=^)%"
@set ".ip.rdev=%.ip.rdev:|=^|%"
@set ".ip.rdev=%.ip.rdev:<=^<%"
@set ".ip.rdev=%.ip.rdev:>=^>%"
@set ".ip.t=%.ip.t:-=:%"
@for %%C in (a b c d e f) do @call set ".ip.t=%%.ip.t:%%C=%%C%%"
@set ".ip.v=REACHABLE"
  @if /i "%~3" == "static" (@set ".ip.v=PERMANENT")
@echo(%~1 dev %.ip.rdev% lladdr %.ip.t% %.ip.v%
@goto :eof

@rem ip.neigh.change(): N in env:.ip.rc
@rem   addDeleteOrFlushArpEntries(argv[j..argc])
:.ip.neigh.change
@for %%V in (na mac d ra) do @set ".ip.%%V="
  :.ip.neigh.loop
@call :.ip.arg
  @if NOT defined .ip.w (@goto .ip.neigh.run)
  @if "%.ip.w%" == "dev" (@call :.ip.arg&@goto .ip.neigh.dev)
  @if "%.ip.w%" == "lladdr" (@call :.ip.arg&@goto .ip.neigh.mac)
  @if "%.ip.w%" == "nud" (@call :.ip.arg&@goto .ip.neigh.loop)
  @if "%.ip.w%" == "all" (@goto .ip.neigh.loop)
  @if "%.ip.w%" == "to" (@call :.ip.arg)
@call :.ip.cidr 32
  @if NOT defined .ip.na (@goto :eof)
@set ".ip.ra=%.ip.na%"
@goto .ip.neigh.loop
  :.ip.neigh.dev
@call :.ip.dev
  @if NOT defined .ip.d (@goto :eof)
@goto .ip.neigh.loop
  :.ip.neigh.mac
  @if NOT defined .ip.w (@goto .ip.neigh.loop)
@set ".ip.mac=%.ip.w::=-%"
@goto .ip.neigh.loop
  :.ip.neigh.run
@set ".ip.ri="
  @if defined .ip.d (@call set ".ip.ri=%%.ip.addr[%.ip.d%]%%")
  @if defined .ip.ri (@for /f "tokens=1 delims=/ " %%A in ("%.ip.ri%") do @set ".ip.ri=%%A")
  @if "%.ip.verb%" == "flush" (@set ".ip.ra=*")
  @if NOT defined .ip.ra (@echo(Error: a neighbour address is required.>&2&@set ".ip.rc=255"&@goto :eof)
  @if "%.ip.verb%" == "add" @if NOT defined .ip.mac (@echo(Error: "lladdr" is required.>&2&@set ".ip.rc=255"&@goto :eof)
@call :.ip.root
  @if NOT defined .ip.root (@goto :eof)
@set ".ip.exe=arp"&@set ".ip.cmd=-d %.ip.ra% %.ip.ri%"
  @if "%.ip.verb%" == "add" (@set ".ip.cmd=-s %.ip.ra% %.ip.mac% %.ip.ri%")
@goto .ip.exec

@rem ip.clean(): void
@rem   removeCommandVariables()
:.ip.clean
@for %%P in (.ip. argv[ argk[) do @for /f "delims==" %%V in ('@set %%P 2^>NUL') do @set "%%V="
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
