@rem useradd([options] LOGIN | -D): N in env:ERRORLEVEL
@rem   registerAccountLikeShadowUtils(options, login)
:useradd
@set ".argp.code=2"
@for %%V in (comment home expire inactive gid groups mkhome pass shell skel badname defaults want bad) do @set ".ua.%%V="
@goto .argp.parse

@rem arg: options with a value
:arg[-c][--comment]
@set ".ua.want=comment"&@goto ua.take
:arg[-d][--home-dir]
@set ".ua.want=home"&@goto ua.take
:arg[-e][--expiredate]
@set ".ua.want=expire"&@goto ua.take
:arg[-f][--inactive]
@set ".ua.want=inactive"&@goto ua.take
:arg[-g][--gid]
@set ".ua.want=gid"&@goto ua.take
:arg[-G][--groups]
@set ".ua.want=groups"&@goto ua.take
:arg[-k][--skel]
@set ".ua.want=skel"&@goto ua.take
:arg[-p][--password]
@set ".ua.want=pass"&@goto ua.take
:arg[-s][--shell]
@set ".ua.want=shell"&@goto ua.take
:arg[-u][--uid]
@set ".ua.want=uid"&@goto ua.take
  :ua.take
@set ".argp.ret=ua.took"&@goto .argp.take
  :ua.took
  @if defined .argp.end (@goto .argp.need)
@set ".ua.%.ua.want%.set=1"&@set ".ua.%.ua.want%="
  @if defined .argp.w (@set ".ua.t=%.argp.w:{q}=%")
  @if defined .argp.w (@set ".ua.%.ua.want%=%.ua.t%")
  @if "%.ua.want%" == "uid" (@set ".argp.err=option '%.argp.o%' is not supported: Windows assigns SIDs itself"&@set ".argp.code=3"&@goto .argp.fail)
@goto .argp.next

@rem arg: flags
:arg[-D][--defaults]
@set ".ua.defaults=1"&@goto .argp.next
:arg[-m][--create-home]
@set ".ua.mkhome=1"&@goto .argp.next
:arg[-M][--no-create-home]
@set ".ua.mkhome="&@goto .argp.next
:arg[--badname]
@set ".ua.badname=1"&@goto .argp.next
:arg[-N][--no-user-group][-U][--user-group][-o][--non-unique][-r][--system][-l][--no-log-init]
@goto .argp.next

@rem arg: -h --help
:arg[-h][--help]
@call :ua.usage
@call :ua.clean&@goto .argp.stop

@rem main(): N in env:ERRORLEVEL
@rem   createAccount()
:main
  @if defined .ua.defaults (@goto main.defaults)
  @if NOT "%argc%" == "1" (@call :ua.usage 1>&2&@set ".ua.rc=2"&@goto main.end)
@set ".ua.name=%argv[1]%"&@set ".ua.rc=0"
@call "%~dp0..\..\.balib\acct\acct.cmd" :.acct.root
  @if NOT defined .acct.r (@echo(%~n0: Permission denied.>&2&@echo(%~n0: cannot lock the user database; try again later.>&2&@set ".ua.rc=1"&@goto main.end)
@set ".ua.strict=1"
  @if defined .ua.badname (@set ".ua.strict=")
@call "%~dp0..\..\.balib\acct\acct.cmd" :.acct.valid "%.ua.name%" %.ua.strict%
  @if "%.acct.why%" == "regex" (@echo(%~n0: invalid user name '%.ua.name%': use --badname to ignore>&2&@set ".ua.rc=3"&@goto main.end)
  @if defined .acct.why (@echo(%~n0: invalid user name '%.ua.name%'>&2&@set ".ua.rc=3"&@goto main.end)
@call "%~dp0..\..\.balib\acct\acct.cmd" :.acct.user "%.ua.name%"
  @if defined .acct.r (@echo(%~n0: user '%.ua.name%' already exists>&2&@set ".ua.rc=9"&@goto main.end)
  @if defined .ua.gid (@call :ua.group.check "%.ua.gid%")
  @if defined .ua.groups (@call :ua.groups ua.group.check)
  @if defined .ua.bad (@echo(%~n0: group '%.ua.bad%' does not exist>&2&@set ".ua.rc=6"&@goto main.end)
@set ".ua.exp="
  @if defined .ua.expire.set (@call :ua.expire)
  @if defined .ua.bad (@echo(%~n0: invalid date '%.ua.expire%'>&2&@set ".ua.rc=3"&@goto main.end)
@call :ua.build
@call "%~dp0..\..\.balib\acct\acct.cmd" :.acct.run
  @if NOT "%.acct.rc%" == "0" (@echo(%~n0: failure while writing changes to the user database>&2&@set ".ua.rc=1"&@goto main.end)
  @if defined .ua.gid (@call :ua.join "%.ua.gid%")
  @if defined .ua.groups (@call :ua.groups ua.join)
  @if defined .ua.bad (@echo(%~n0: cannot add '%.ua.name%' to group '%.ua.bad%'>&2&@set ".ua.rc=10"&@goto main.end)
  @if defined .ua.mkhome (@call :ua.mkhome)
@call :ua.meta
  :main.end
@call :ua.clean&@call "%~dp0..\..\.balib\acct\acct.cmd" :.acct.clean&@set "ERRORLEVEL=%.ua.rc%"&@goto .std.err.out
  :main.defaults
  @if NOT "%argc%" == "0" (@call :ua.usage 1>&2&@set ".ua.rc=2"&@goto main.end)
@call "%~dp0..\..\.balib\acct\acct.cmd" :.acct.users.group&@call "%~dp0..\..\.balib\acct\acct.cmd" :.acct.home.root
@echo(GROUP=%.acct.ug%
@echo(HOME=%.acct.home%
@echo(INACTIVE=-1
@echo(EXPIRE=
@echo(SHELL=%ComSpec%
@echo(SKEL=
@echo(CREATE_MAIL_SPOOL=no
@set ".ua.rc=0"&@goto main.end

@rem ua.groupCheck(group): void in env:.ua.bad
@rem   rememberFirstMissingGroup(groupName)
:ua.group.check
  @if "%~1" == "" (@goto :eof)
  @if defined .ua.bad (@goto :eof)
@call "%~dp0..\..\.balib\acct\acct.cmd" :.acct.group "%~1"
  @if NOT defined .acct.r (@set ".ua.bad=%~1")
@goto :eof

@rem ua.groups(action): void
@rem   applyActionToEachSupplementaryGroup(labelName)
:ua.groups
@for %%G in ("%.ua.groups:,=" "%") do @call :%~1 %%G
@goto :eof

@rem ua.join(group): void in env:.ua.bad
@rem   addNewAccountToGroup(groupName)
:ua.join
  @if "%~1" == "" (@goto :eof)
  @if defined .ua.bad (@goto :eof)
@set .acct.cmd=localgroup "%~1" "%.ua.name%" /add
@call "%~dp0..\..\.balib\acct\acct.cmd" :.acct.run
  @if NOT "%.acct.rc%" == "0" (@set ".ua.bad=%~1")
@goto :eof

@rem ua.expire(): S in env:.ua.exp .ua.bad
@rem   expireDateForNet(isoDateIn.ua.expire)
:ua.expire
@set ".ua.exp=never"
  @if NOT defined .ua.expire (@goto :eof)
  @if "%.ua.expire%" == "-1" (@goto :eof)
@set ".ua.t=#%.ua.expire%"
@for %%C in (0 1 2 3 4 5 6 7 8 9) do @call set ".ua.t=%%.ua.t:%%C=%%"
  @if NOT "%.ua.t%" == "#--" (@set ".ua.bad=1"&@goto :eof)
@call "%~dp0..\..\.balib\acct\acct.cmd" :.acct.date "%.ua.expire%"
  @if NOT defined .acct.date (@set ".ua.bad=1"&@goto :eof)
@set ".ua.exp=%.acct.date%"
@goto :eof

@rem ua.build(): S in env:.acct.cmd
@rem   composeNetUserAddCommand()
:ua.build
@set ".ua.active=no"
  @if defined .ua.pass (@set ".ua.active=yes")
@set .acct.cmd=user "%.ua.name%"

  @if defined .ua.pass (@set .acct.cmd=%.acct.cmd% "%.ua.pass%")
@set .acct.cmd=%.acct.cmd% /add /active:%.ua.active%

  @if defined .ua.comment (@set .acct.cmd=%.acct.cmd% /fullname:"%.ua.comment%")

  @if defined .ua.home (@set .acct.cmd=%.acct.cmd% /homedir:"%.ua.home%")
  @if defined .ua.exp (@set .acct.cmd=%.acct.cmd% /expires:%.ua.exp%)
@goto :eof

@rem ua.mkhome(): void in env:.ua.rc
@rem   createExplicitHomeDirectory()
:ua.mkhome
  @if NOT defined .ua.home (@echo(%~n0: warning: the profile is created at first logon; use adduser to create it now>&2&@goto :eof)
  @if defined BANIX_DRYRUN (@echo(+ md "%.ua.home%"&@goto :eof)
  @if NOT exist "%.ua.home%\" (@md "%.ua.home%" 2>NUL)
  @if NOT exist "%.ua.home%\" (@echo(%~n0: cannot create directory %.ua.home%>&2&@set ".ua.rc=12"&@goto :eof)
  @if defined .ua.skel (@"%WinDir%\System32\xcopy.exe" "%.ua.skel%" "%.ua.home%\" /e /i /h /k /y /q >NUL 2>NUL)
@goto :eof

@rem ua.meta(): void
@rem   rememberShellGecosAndInactivity()
:ua.meta
@for %%F in (shell comment inactive) do @call :ua.meta.one %%F
@goto :eof
  :ua.meta.one
@call set ".acct.v=%%.ua.%~1%%"
  @if NOT defined .acct.v (@goto :eof)
@set ".ua.f=%~1"
  @if "%~1" == "comment" (@set ".ua.f=gecos")
  @if defined BANIX_DRYRUN (@echo(+ db %.ua.name%.%.ua.f%&@goto :eof)
@call "%~dp0..\..\.balib\acct\acct.cmd" :.acct.meta "%.ua.name%" %.ua.f%
@goto :eof

@rem ua.usage(): void
@rem   printShadowUtilsStyleUsage()
:ua.usage
@echo(Usage: %~n0 [options] LOGIN
@echo(       %~n0 -D
@echo(
@echo(Options:
@echo(      --badname                 do not check for bad names
@echo(  -c, --comment COMMENT         GECOS field of the new account
@echo(  -d, --home-dir HOME_DIR       home directory of the new account
@echo(  -D, --defaults                print default useradd configuration
@echo(  -e, --expiredate EXPIRE_DATE  expiration date of the new account (YYYY-MM-DD)
@echo(  -f, --inactive INACTIVE       password inactivity period of the new account
@echo(  -g, --gid GROUP               local group of the new account
@echo(  -G, --groups GROUPS           list of supplementary groups of the new account
@echo(  -h, --help                    display this help message and exit
@echo(  -k, --skel SKEL_DIR           use this alternative skeleton directory
@echo(  -m, --create-home             create the user's home directory (with -d)
@echo(  -M, --no-create-home          do not create the user's home directory
@echo(  -p, --password PASSWORD       password of the new account (plain text on Windows)
@echo(  -s, --shell SHELL             login shell of the new account
@echo(  -N, -U, -o, -r, -l            accepted for compatibility; no effect on Windows
@goto :eof

@rem ua.clean(): void
@rem   removeCommandVariables()
:ua.clean
@for %%P in (.ua. argv[ argk[) do @for /f "delims==" %%V in ('@set %%P 2^>NUL') do @set "%%V="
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
