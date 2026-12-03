@rem passwd([options] [LOGIN]): N in env:ERRORLEVEL
@rem   changeOrReportPasswordLikeShadowUtils(options, login)
:passwd
@set ".argp.code=2"
@for %%V in (all act acts status quiet inact) do @set ".pw.%%V="
@set ".pw.acts=#"
@goto .argp.parse

@rem arg: actions on the account
:arg[-d][--delete]
@set ".pw.act=delete"&@set ".pw.acts=%.pw.acts%d"&@goto .argp.next
:arg[-e][--expire]
@set ".pw.act=expire"&@set ".pw.acts=%.pw.acts%e"&@goto .argp.next
:arg[-l][--lock]
@set ".pw.act=lock"&@set ".pw.acts=%.pw.acts%l"&@goto .argp.next
:arg[-u][--unlock]
@set ".pw.act=unlock"&@set ".pw.acts=%.pw.acts%u"&@goto .argp.next

@rem arg: reporting and modifiers
:arg[-S][--status]
@set ".pw.status=1"&@goto .argp.next
:arg[-a][--all]
@set ".pw.all=1"&@goto .argp.next
:arg[-q][--quiet]
@set ".pw.quiet=1"&@goto .argp.next
:arg[-k][--keep-tokens]
@goto .argp.next

@rem arg: options with a value
:arg[-i][--inactive]
@set ".argp.ret=pw.inact.got"&@goto .argp.take
  :pw.inact.got
  @if defined .argp.end (@goto .argp.need)
@set ".pw.inact=-"
  @if defined .argp.w (@set ".pw.inact=%.argp.w:{q}=%")
@set ".pw.t=#%.pw.inact%"
@for %%C in (0 1 2 3 4 5 6 7 8 9) do @call set ".pw.t=%%.pw.t:%%C=%%"
  @if "%.pw.t%" == "#-" (@if NOT "%.pw.inact%" == "-1" (@set ".pw.t=bad"))
  @if NOT "%.pw.t%" == "#" (@if NOT "%.pw.inact%" == "-1" (@set ".argp.err=invalid numeric argument '%.pw.inact%'"&@set ".argp.code=3"&@call :pw.clean&@goto .argp.fail))
@goto .argp.next
:arg[-n][--mindays][-x][--maxdays][-w][--warndays]
@set ".argp.ret=pw.aging.got"&@goto .argp.take
  :pw.aging.got
  @if defined .argp.end (@goto .argp.need)
@set ".argp.err=option '%.argp.o%': Windows keeps password aging per machine, not per account (see net accounts)"
@set ".argp.code=3"&@call :pw.clean&@goto .argp.fail
:arg[-r][--repository][-R][--root]
@set ".argp.ret=pw.repo.got"&@goto .argp.take
  :pw.repo.got
  @if defined .argp.end (@goto .argp.need)
@set ".argp.err=option '%.argp.o%' is not supported"&@set ".argp.code=3"&@call :pw.clean&@goto .argp.fail

@rem arg: -h --help
:arg[-h][--help]
@call :pw.usage
@call :pw.clean&@goto .argp.stop

@rem main(): N in env:ERRORLEVEL
@rem   dispatchPasswordAction()
:main
@set ".pw.rc=2"
  @if %argc% GTR 1 (@call :pw.usage 1>&2&@goto main.end)
  @if NOT "%.pw.acts:~2%" == "" (@call :pw.usage 1>&2&@goto main.end)
  @if defined .pw.all (@if NOT defined .pw.status (@call :pw.usage 1>&2&@goto main.end))
  @if defined .pw.status (@if defined .pw.act (@call :pw.usage 1>&2&@goto main.end))
  @if defined .pw.status (@if defined .pw.inact (@call :pw.usage 1>&2&@goto main.end))
  @if defined .pw.all (@if NOT "%argc%" == "0" (@call :pw.usage 1>&2&@goto main.end))
@set ".pw.name=%USERNAME%"&@set ".pw.self=1"&@set ".pw.rc=1"
  @if "%argc%" == "1" (@set ".pw.name=%argv[1]%")
  @if "%argc%" == "1" (@if /i NOT "%argv[1]%" == "%USERNAME%" (@set ".pw.self="))
@call "%~dp0..\..\.balib\acct\acct.cmd" :.acct.root
@set ".pw.root=%.acct.r%"
  @if NOT defined .pw.root (@if NOT defined .pw.self (@echo(%~n0: You may not view or modify password information for %.pw.name%.>&2&@goto main.end))
  @if NOT defined .pw.root (@if defined .pw.all (@echo(%~n0: You may not view or modify password information for root.>&2&@goto main.end))
  @if NOT defined .pw.root (@if defined .pw.act (@echo(%~n0: Permission denied.>&2&@goto main.end))
  @if NOT defined .pw.root (@if defined .pw.inact (@echo(%~n0: Permission denied.>&2&@goto main.end))
  @if defined .pw.all (@call :pw.status.all&@set ".pw.rc=0"&@goto main.end)
@call "%~dp0..\..\.balib\acct\acct.cmd" :.acct.user "%.pw.name%"
  @if NOT defined .acct.r (@echo(%~n0: user '%.pw.name%' does not exist>&2&@goto main.end)
  @if defined .pw.status (@call :pw.status "%.pw.name%"&@set ".pw.rc=0"&@goto main.end)
  @if defined .pw.inact (@call :pw.inactive)
  @if defined .pw.act (@goto main.act)
  @if defined .pw.inact (@goto main.changed)
@goto main.new
  :main.act
  @if "%.pw.act%" == "lock" (@set .acct.cmd=user "%.pw.name%" /active:no)
  @if "%.pw.act%" == "unlock" (@set .acct.cmd=user "%.pw.name%" /active:yes)
  @if "%.pw.act%" == "delete" (@set .acct.cmd=user "%.pw.name%" "")
  @if "%.pw.act%" == "expire" (@set .acct.cmd=user "%.pw.name%" /logonpasswordchg:yes)
@call "%~dp0..\..\.balib\acct\acct.cmd" :.acct.run
  @if NOT "%.acct.rc%" == "0" (@echo(%~n0: unexpected failure, nothing done>&2&@set ".pw.rc=3"&@goto main.end)
  :main.changed
  @if NOT defined .pw.quiet (@echo(%~n0: password expiry information changed.)
@set ".pw.rc=0"&@goto main.end
  :main.new
  @if defined .pw.self (@if NOT defined .pw.quiet (@echo(Changing password for %.pw.name%.))
  @if NOT defined .pw.root (@goto main.denied)
@set ".pw.try=0"
  :main.try
@set /a ".pw.try+=1"
@set .acct.cmd=user "%.pw.name%" *
  @if defined BANIX_DRYRUN (@call "%~dp0..\..\.balib\acct\acct.cmd" :.acct.run) else (@call "%WinDir%\System32\net.exe" user "%.pw.name%" *&@call :pw.rc)
  @if "%.acct.rc%" == "0" (@echo(%~n0: password updated successfully&@set ".pw.rc=0"&@goto main.end)
  @if %.pw.try% LSS 3 (@goto main.try)
@echo(%~n0: Have exhausted maximum number of retries for service>&2
@echo(%~n0: password unchanged>&2
@set ".pw.rc=10"&@goto main.end
  :main.denied
@echo(%~n0: Authentication token manipulation error>&2
@echo(%~n0: password unchanged>&2
@echo(%~n0: Windows changes passwords through net user only from an elevated prompt>&2
@set ".pw.rc=10"
  :main.end
@call :pw.clean&@call "%~dp0..\..\.balib\acct\acct.cmd" :.acct.clean&@set "ERRORLEVEL=%.pw.rc%"&@set ".pw.rc="&@goto .std.err.out

@rem pw.rc(): N in env:.acct.rc
@rem   rememberExitCodeOfNet()
:pw.rc
@set ".acct.rc=%ERRORLEVEL%"
@goto :eof

@rem pw.inactive(): void in database
@rem   rememberInactiveDays()
:pw.inactive
@set ".acct.v=%.pw.inact%"
  @if defined BANIX_DRYRUN (@echo(+ db user.%.pw.name%.inactive=%.pw.inact%&@goto :eof)
@call "%~dp0..\..\.balib\acct\acct.cmd" :.acct.meta "%.pw.name%" inactive
@goto :eof

@rem pw.status(name): void
@rem   printShadowStatusLine(accountName)
:pw.status
  @if NOT defined .pw.ref (@call :pw.defaults)
@call "%~dp0..\..\.balib\acct\acct.cmd" :.acct.fields "%~1"
  @if "%.acct.fn%" == "0" (@goto :eof)
@set ".pw.st=P"
  @if NOT "%.acct.f[6]%" == "%.pw.ref%" (@set ".pw.st=L")
@set ".pw.d="
@for /f "tokens=1" %%D in ("%.acct.f[8]%") do @set ".pw.d=%%D"
@call "%~dp0..\..\.balib\acct\acct.cmd" :.acct.iso "%.pw.d%"
  @if NOT defined .acct.iso (@set ".acct.iso=1970-01-01")
@set ".pw.in=-1"
@for /f "delims==" %%V in ('@set ".pw.x." 2^>NUL') do @set "%%V="
@call "%~dp0..\..\.balib\bdb\bdb.cmd" :.bdb.load "%.acct.dbf%" "user.%.acct.mid%.%~1." ".pw.x."
  @if defined .pw.x.inactive (@set ".pw.in=%.pw.x.inactive%")
@echo(%~1 %.pw.st% %.acct.iso% %.pw.min% %.pw.max% %.pw.warn% %.pw.in%
@goto :eof

@rem pw.statusAll(): void
@rem   printStatusOfEveryLocalAccount()
:pw.status.all
@call :pw.defaults
@set ".pw.seen="&@set ".pw.prev="
@for /f "delims=" %%L in ('@call "%WinDir%\System32\net.exe" user 2^>NUL') do @set ".pw.l=%%L"&@call :pw.status.line
@goto :eof
  :pw.status.line
  @if "%.pw.l:~0,3%" == "---" (@set ".pw.seen=1"&@goto :eof)
  @if NOT defined .pw.seen (@goto :eof)
  @if defined .pw.prev (@call :pw.status.cols)
@set ".pw.prev=%.pw.l%"
@goto :eof
  :pw.status.cols
@set ".pw.q=%.pw.prev%                                                                           "
@for %%C in (0 25 50) do @call :pw.status.col %%C
@goto :eof
  :pw.status.col
@call set ".pw.c=%%.pw.q:~%~1,25%%#"
  :pw.status.col.trim
  @if "%.pw.c:~-2%" == " #" (@set ".pw.c=%.pw.c:~0,-2%#"&@goto pw.status.col.trim)
@set ".pw.c=%.pw.c:~0,-1%"
  @if NOT defined .pw.c (@goto :eof)
@call :pw.status "%.pw.c%"
@goto :eof

@rem pw.defaults(): S in env:.pw.ref .pw.min .pw.max .pw.warn
@rem   machineWidePasswordPolicy()
:pw.defaults
@call "%~dp0..\..\.balib\acct\acct.cmd" :.acct.fields "%USERNAME%"
@set ".pw.ref=%.acct.f[6]%"
  @if NOT defined .pw.ref (@set ".pw.ref=Yes")
@set ".pw.min=0"&@set ".pw.max=99999"&@set ".pw.warn=5"&@set ".pw.i=0"
@for /f "delims=" %%L in ('@call "%WinDir%\System32\net.exe" accounts 2^>NUL') do @set ".pw.l=%%L"&@call :pw.defaults.line
@for /f "tokens=3" %%W in ('@call "%WinDir%\System32\reg.exe" query "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Winlogon" /v PasswordExpiryWarning 2^>NUL ^| "%WinDir%\System32\find.exe" "0x"') do @set /a ".pw.warn=%%W"
@call "%~dp0..\..\.balib\acct\acct.cmd" :.acct.db
@goto :eof
  :pw.defaults.line
@set /a ".pw.i+=1"
@set ".pw.w=%.pw.l:*:=%"
@for /f "tokens=*" %%W in ("%.pw.w%") do @set ".pw.w=%%W"
@set ".pw.t=#%.pw.w%"
@for %%C in (0 1 2 3 4 5 6 7 8 9) do @call set ".pw.t=%%.pw.t:%%C=%%"
  @if NOT "%.pw.t%" == "#" (@goto :eof)
  @if "%.pw.i%" == "2" (@set ".pw.min=%.pw.w%")
  @if "%.pw.i%" == "3" (@set ".pw.max=%.pw.w%")
@goto :eof

@rem pw.usage(): void
@rem   printShadowUsage()
:pw.usage
@echo Usage: %~n0 [options] [LOGIN]
@echo(
@echo Options:
@echo   -a, --all                     report password status on all accounts
@echo   -d, --delete                  delete the password for the named account
@echo   -e, --expire                  force expire the password for the named account
@echo   -h, --help                    display this help message and exit
@echo   -k, --keep-tokens             change password only if expired
@echo   -i, --inactive INACTIVE       set password inactive after expiration
@echo                                 to INACTIVE
@echo   -l, --lock                    lock the password of the named account
@echo   -n, --mindays MIN_DAYS        set minimum number of days before password
@echo                                 change to MIN_DAYS
@echo   -q, --quiet                   quiet mode
@echo   -r, --repository REPOSITORY   change password in REPOSITORY repository
@echo   -R, --root CHROOT_DIR         directory to chroot into
@echo   -S, --status                  report password status on the named account
@echo   -u, --unlock                  unlock the password of the named account
@echo   -w, --warndays WARN_DAYS      set expiration warning days to WARN_DAYS
@echo   -x, --maxdays MAX_DAYS        set maximum number of days before password
@echo                                 change to MAX_DAYS
@echo(
@goto :eof

@rem pw.clean(): void
@rem   removeVariables()
:pw.clean
@for %%P in (argv[ argk[ .pw.) do @for /f "delims==" %%V in ('@set %%P 2^>NUL') do @set "%%V="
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
