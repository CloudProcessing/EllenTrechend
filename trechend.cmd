/* & echo off & cls
rem SPDX-FileCopyrightText: 2026 CloudProcessing
rem SPDX-License-Identifier: Apache-2.0
setlocal enableextensions enabledelayedexpansion
set "_params=_" & for /d %%z in (%1 %2 %3) do set "_params=!_params! %%~z"
set "_wnames=plumb janit throw"
if not "!_params!" equ "_" for /d %%z in (!_wnames!) do call :contains "!_params!" "%%~z" && goto %%~z
 set "_net=%SystemRoot%\System32\net.exe"
 !_net! session 1>nul 2>&1 || (echo Run this script with elevated access. & endlocal && exit /b 1)
 set "_eventlog=%SystemRoot%\System32\eventcreate.exe"
 set "_cscript=%SystemRoot%\System32\cscript.exe"
 set "_findstr=%SystemRoot%\System32\findstr.exe"
 set "_delay=%SystemRoot%\System32\timeout.exe" 
 set "_kill=%SystemRoot%\System32\taskkill.exe"
 set "_list=%SystemRoot%\System32\tasklist.exe"
 set "_town=%SystemRoot%\System32\takeown.exe"
 set "_host=%SystemRoot%\System32\conhost.exe"
 set "_attr=%SystemRoot%\System32\attrib.exe"
 set "_cacl=%SystemRoot%\System32\icacls.exe"
 set "_find=%SystemRoot%\System32\find.exe"
 set "_cmd=%SystemRoot%\System32\cmd.exe
 set "_reg=%SystemRoot%\System32\reg.exe
 set "_logpath=%SystemRoot%\System32\Logs"
 set "_hive=HKEY_CURRENT_USER" & set "_key=Software\%~n0"
 set _trash="temp","file system","filesystem","crashdumps","crashpad","component_crx_cache","to-be-removed","site characteristics database","dx9cache","d3dscache","dxcache","dxccache","shadercache","shader-cache","dawngraphitecache","dawncache","grshadercache","qmlcache","cacheddata","jumplisticonstopsites","dawnwebgpucache","gpucache","safe browsing","webcache","cryptneturlcache","ebwebview","cache_data","code cache","localcache","scriptcache","diagoutputdir","crlcache","inetcache","htmlcache","nativecache","cache2","oglcache","pricache","startupcache","caches","cache"
 set "_results=dnum fnum errs" & for /d %%z in (!_results!) do set /a "%%~z=0"
 set /a "_axiom=260" & set /a "_maxpath=!_axiom!/2"
 call :regkeychk "!_hive!\!_key!" && !_reg! delete "!_hive!\!_key!" /f 1>nul 2>&1
 call :time _ldt && (call :regdefset "!_hive!\!_key!" "!_ldt!" & set "_log=!_logpath!\!_ldt!_%~n0.csv")
 set "_svc=" & for /d %%z in ("WinMgmt","WuauServ") do set "_svc=!_svc! %%~z:" & for /f "delims=" %%y in ('!_net! stop "%%~z" /y 2^>^&1 ^|!_find! /v "help"') do set "_svc=!_svc! %%y" ||:: "WinMgmt"
 call :tee "!username! !_ldt! !cd! %~nx0 !_params:_=! !_svc!" "551" "INFORMATION"
 call :contains "!_params!" "verbose" && (set /a "_maxpath=!_axiom!" & call :regset "!_hive!\!_key!" "verbose" "1")
 set "_wmarks=" & for /d %%z in (!_wnames!) do (
   set "%%~z=!_ldt!_!random!" & set "_wmarks=!_wmarks! !%%~z!"
   call :affinity _core && start "!%%~z!" /min /realtime /affinity !_core! !_host! -ForceNoHandoff -- !_cmd! /c call "%~f0" %%~z "!%%~z!"
 )
 call :sentinel "!_wmarks!" && (
   call :aggregate "!_wmarks!" "!_results!" dnum fnum errs list && (
     call :tee "!username! !cd! %~nx0 Finished: !time! !date! Started: !_ldt! Acted: !list!  Folders: !dnum!  Files: !fnum!  Errors: !errs!" "557" "INFORMATION"
   )
 )
 endlocal && (
   %_delay% /t 1 /nobreak 1>nul 2>&1
   %_reg% delete "%_hive%\%_key%" /f 1>nul 2>&1
   exit /b
 )
goto :eof

:janit
 setlocal enableextensions enabledelayedexpansion
 set /a "verbose=0" && call :regget "!_hive!\!_key!" verbose
 set /a "_dnum=0" & set /a "_fnum=0" & set /a "_errs=0"
 for /f "delims=" %%z in ('dir /b /a:d "!public!\.." 2^>nul') do (
   if /i "%%~z" NEQ "Public" (
   if /i "%%~z" NEQ "Default" (
   if /i "%%~z" NEQ "All Users" (
   if /i "%%~z" NEQ "Default User" (
   for /d %%y in (!_trash!) do (
     for /f "delims=" %%x in ('dir /s /b /a:d "!public!\..\%%~z\%%~y" 2^>nul') do ( :: %%~z\AppData\%%~y
       set "_path=%%~fx"
       if !verbose! equ 1 (
         call :shred "!_path!" _fn _er
         set /a "_fnum+=!_fn!"
         set /a "_errs+=!_er!"
       )
       call :dropfolder "!_path!" _er && set /a "_dnum+=1"
       set /a "_errs+=!_er!"
     )
   )))))
 )
 call :regdefset "!_hive!\!_key!\%~2" "%~1"
 for /d %%z in (!_results!) do call :regset "!_hive!\!_key!\%~2" "%%~z" "!_%%~z!"
 endlocal
goto :eof

:shred
 set /a "_files=0" & set /a "_err=0"
 pushd "%~1" 1>nul 2>&1 && (
   for /f "delims=" %%z in ('dir /b /a:-d "%~1" 2^>nul') do (
     set "_file=%%~fz"
     call :dropfile "!_file!" _er && set /a "_files+=1"
     set /a "_errs+=!_er!"
   )
 ) && popd
 endlocal && (
   set /a "%2=%_files%"
   set /a "%3=%_err%"
 )
goto :eof

:throw
 setlocal enableextensions enabledelayedexpansion
 set /a "_dnum=0" & set /a "_fnum=0" & set /a "_errs=0"
 for /d %%z in (
   "%ProgramData%\Microsoft\WDF",
   "%ProgramData%\USOShared\Logs",
   "%PUBLIC%\..\All Users\Microsoft\Windows\WER\ReportArchive",
   "%SystemRoot%\System32\config\systemprofile\AppData\LocalLow\Microsoft\CryptnetUrlCache\Content",
   "%SystemRoot%\System32\config\systemprofile\AppData\LocalLow\Microsoft\CryptnetUrlCache\MetaData",
   "%SystemRoot%\System32\drivers\DriverData\Intel\iCLSClient",
   "%SystemRoot%\SoftwareDistribution\download",
   "%SystemRoot%\System32\AMD\EeuDumps",
   "%SystemRoot%\System32\WDI\LogFiles",
   "%SystemRoot%\LiveKernelReports",
   "%SystemRoot%\SystemTemp",
   "%SystemRoot%\rescache",
   "%SystemRoot%\Prefetch",
   "%SystemRoot%\Logs",
   "%SystemRoot%\Temp",
   "%TEMP%"
 ) do (
   if exist "%%~fz\" (
     call :sewer "%%~fz" _dn _fn _er
     set /a "_dnum+=!_dn!"
     set /a "_fnum+=!_fn!"
     set /a "_errs+=!_er!"
   )
 )
 call :regdefset "!_hive!\!_key!\%~2" "%~1"
 for /d %%z in (!_results!) do call :regset "!_hive!\!_key!\%~2" "%%~z" "!_%%~z!"
 endlocal
goto :eof

:sewer
 setlocal enableextensions enabledelayedexpansion
 set "_path=%~f1" & set /a "_dnum=0" & set /a "_fnum=0" & set /a "_errs=0"
 pushd "!_path!" 1>nul 2>&1 && (
   for /f "delims=" %%z in ('dir /b /a:-d "!_path!" 2^>nul') do (
     set "_file=%%~fz"
     call :dropfile "!_file!" _er && set /a "_fnum+=1"
     set /a "_errs+=!_er!"
   )
   for /f "delims=" %%z in ('dir /b /a:d "!_path!" 2^>nul') do (
     set "_folder=%%~fz"
     call :dropfolder "!_folder!" _er && set /a "_dnum+=1"
     set /a "_errs+=!_er!"
   )
 ) && popd
 endlocal && (
   set /a "%2=%_dnum%"
   set /a "%3=%_fnum%"
   set /a "%4=%_errs%"
 )
goto :eof

:plumb
 setlocal enableextensions enabledelayedexpansion
 set /a "_dnum=0" & set /a "_fnum=0" & set /a "_errs=0"
 for /d %%z in ("!SystemRoot!") do set "_main=%%~dz\"
 for /d %%z in ("!PUBLIC!") do set "_home=%%~dz\"
 if "!_main!" neq "!_home!" (
   set "_paths=!_home!,!_main!"
 ) else (
   set "_paths=!_main!"
 )
 for %%z in (!_paths!) do (
   call :filewc "%%~fz" _fn _er && set /a "_fnum+=!_fn!"
   set /a "_errs+=!_er!"
   call :dirwc "%%~fz" _dn _er && set /a "_dnum+=!_dn!"
   set /a "_errs+=!_er!"
 )
 call :regdefset "!_hive!\!_key!\%~2" "%~1"
 for /d %%z in (!_results!) do call :regset "!_hive!\!_key!\%~2" "%%~z" "!_%%~z!"
 endlocal
goto :eof

:filewc
 setlocal enableextensions enabledelayedexpansion
 set /a "_files=0" & set /a "_err=0"
 for /r "%~f1" %%z in (
   "*.etl.*",
   "*.etl",
   "*.dmp",
   "*.tmp"
 ) do (
   set "_path=%%~fz"
   if exist "!_path!" (
     if /i "%%~xz" equ "!_path:~-4!" (
       call :dropfile "!_path!" _er && set /a "_files+=1"
       set /a "_err+=!_er!"
     )
     if /i "%%~xz" equ ".merged" (
       call :dropfile "!_path!" _er && set /a "_files+=1"
       set /a "_err+=!_er!"
     )
   )
 )
 endlocal && (
   set /a "%2=%_files%"
   set /a "%3=%_err%"
 )
goto :eof

:dirwc
 setlocal enableextensions enabledelayedexpansion
 set /a "_dirs=0" & set /a "_err=0" & set "_tmp=!cd!"
 cd /d "%~f1"
   for /d /r %%z in (
     "*.tmp",
     "*dumps",
     "wdi\{*-*-*-*-*}",
     "CacheStorage\Files?"
   ) do (
     if exist "%%~fz\" (
       call :dropfolder "%%~fz" _er && set /a "_dirs+=1"
       set /a "_err+=!_er!
     )
   )
 cd /d "!_tmp!"
 endlocal && (
   set /a "%2=%_dirs%"
   set /a "%3=%_err%"
 )
goto :eof

:dropfolder
 setlocal enableextensions enabledelayedexpansion
 set "_size=" & set /a "_err=0"
 call :getfolder "%~f1" _dir _name _size _dirs _files
 !_town! /F "%~f1" /R /A /SKIPSL /D Y 1>nul 2>&1 || set /a "_err+=1"
 !_cacl! "%~f1" /grant:r *S-1-5-18:F /T /C /Q /L 1>nul 2>&1 || set /a "_err+=1"
 !_attr! -r -a -s -h "%~f1" /S /D /L 1>nul 2>&1 || set /a "_err+=1"
 rmdir /s /q "%~f1" 1>nul 2>&1 || set /a "_err+=1"
 if exist "%~f1\" (
   if !_err! equ 0 set /a "_err=1"
   call :tee "^+ !Time!  Folder: !_name!  Dir: !_dir!  Size: !_size!  Dirs: !_dirs!  Files: !_files!  Err: !_err!" "552" "WARNING"
 ) else (
   call :tee "^- !Time!  Folder: !_name!  Dir: !_dir!  Size: !_size!  Dirs: !_dirs!  Files: !_files!"
   set /a "_err=0"
 )
 endlocal && (
   set /a "%2=%_err%"
   if %_err% neq 0 (exit /b 1) else exit /b 0
 )
goto :eof

:dropfile
 setlocal enableextensions enabledelayedexpansion
 set "_size=" & set /a "_err=0"
 call :getfile "%~f1" _dir _name _size
 !_town! /F "%~f1" /A 1>nul 2>&1 || set /a "_err+=1"
 !_cacl! "%~f1" /grant:r *S-1-5-18:F /C /Q /L 1>nul 2>&1 || set /a "_err+=1"
 !_attr! -r -a -s -h "%~f1" /L 1>nul 2>&1 || set /a "_err+=1"
 erase /f /q "%~f1" 1>nul 2>&1 || set /a "_err+=1"
 if exist "%~f1" (
   if !_err! equ 0 set /a "_err=1"
   call :tee "^+ !Time!  File: !_name!  Dir: !_dir!  Size: !_size!  Err: !_err!" "554" "WARNING"
 ) else (
   call :tee "^- !Time!  File: !_name!  Dir: !_dir!  Size: !_size!"
   set /a "_err=0"
 )
 endlocal && (
  set /a "%2=%_err%"
  if %_err% neq 0 (exit /b 1) else exit /b 0
 )
goto :eof

:getfolder
 setlocal enableextensions enabledelayedexpansion
 set "_path=%~f1" & set "_size=" & set /a "_dirs=0" & set /a "_files=0" & set /a "_dots=0"
   for /f "skip=5 tokens=1,2,3,* delims= " %%a in ('dir /n /-c /a /o:gn "!_path!" 2^>nul') do (
     if "%%~b" equ "Dir(s)" (
       set /a "_dirs=%%~a-!_dots!" ||:: not including self
     ) else (
       if "%%~b" equ "File(s)" (
         set /a "_files=%%~a"
         set "_size=%%~c"
       ) else (
         if "%%~c" equ "<DIR>" (
           if "%%~d" equ "." set /a "_dots+=1"
           if "%%~d" equ ".." set /a "_dots+=1"
         )
       )
     )
   )
 call :getpath "!_path!" _dir _name
 endlocal && (
   set "%2=%_dir%"
   set "%3=%_name%"
   set "%4=%_size%" ||:: as an str and no math not to go beyond 32 bit vals
   set /a "%5=%_dirs%"
   set /a "%6=%_files%"
 )
goto :eof

:getfile
 setlocal enableextensions enabledelayedexpansion
 set "_size="
 set "_path=%~f1"
 call :getpath "!_path!" _dir _name
 set "_size=%~z1"
 endlocal && (
   set "%2=%_dir%"
   set "%3=%_name%"
   set "%4=%_size%"
 )
goto :eof

:getpath
setlocal enableextensions enabledelayedexpansion
 set "_name=%~nx1"
 call :strlen "%~f1" _len
 if !_len! lss !_maxpath! (set "_dir=%~dp1") else for %%z in ("%~dp1.") do set "_dir=%%~dz\..\%%~nxz\"
 endlocal && (
  set "%2=%_dir%"
  set "%3=%_name%"
 )
goto :eof

:strlen
 setlocal enableextensions enabledelayedexpansion
 set "_str=%~1" & set /a "_len=0"
 if defined _str (
   for %%z in (4096 2048 1024 512 256 128 64 32 16 8 4 2 1) do (
     if not "!_str:~%%z!" equ "" (set /a "_len+=%%z" & set "_str=!_str:~%%z!")
   )
   set /a "_len+=1"
 )
 endlocal && set /a "%2=%_len%"
goto :eof

:tee
 setlocal enableextensions disabledelayedexpansion
 (set /p "=%~1" 0<nul 2>nul & echo() 1>>con
 if /i "%~2" equ "log" (0<nul set /p "=%~1" 2>nul & echo() 1>>"%_log%"
 if not "%~3" equ "" %_eventlog% /ID %~2 /L APPLICATION /T %~3 /SO "%~n0" /D "%~1" 1>nul 2>&1
 endlocal
goto :eof

:contains
 setlocal enableextensions enabledelayedexpansion
 if not "%~1" equ "" ( if not "%~2" equ "" (
     set "_str=%~1" & if /i "!_str:%~2=!" equ "%~1" (
       endlocal && exit /b 1
     ) else endlocal && exit /b 0
   ) else endlocal && exit /b 1
 ) else endlocal && exit /b 1
goto :eof

:isnumber
 setlocal enableextensions enabledelayedexpansion
  set /a "_val=%~1" 2>nul 1>&2
  if /i "!_val!" equ "%~1" (endlocal && exit /b 0) else (endlocal && exit /b 1)
goto :eof

:regset
 setlocal enableextensions enabledelayedexpansion
 !_reg! add "%~1" /v "%~2" /t REG_SZ /d "%~3" /f 1>nul 2>&1
 endlocal && exit /b %errorlevel%
goto :eof

:regvalchk
 setlocal enableextensions enabledelayedexpansion
 !_reg! query "%~1" /e /c /v /f "%~2" 1>nul 2>&1
 endlocal && exit /b %errorlevel%
goto :eof

:regkeychk
 setlocal enableextensions enabledelayedexpansion
 !_reg! query "%~1" 1>nul 2>&1
 endlocal && exit /b %errorlevel%
goto :eof

:regget
 setlocal enableextensions enabledelayedexpansion
 for /f "delims=" %%w in (
   '^(!_reg! query "%~1" /e /c /v /f "%~2" ^| !_find! "    REG_"^) 2^>nul'
 ) do (
   set "_tmp=%%w" & set "_tmp=!_tmp:    =	!" ||:: Replace 4 spaces with TAB
   for /f "tokens=1,2,* delims=	" %%x in ("!_tmp!") do ( :: Delims are TAB
     set "_value=%%x" & set "_type=%%y" & set "_data=%%z"
   )
 )
 if "%~2" equ "!_value!" (
   endlocal && (set "%2=%_data%" & exit /b 0)
 ) else (
   endlocal && (set "%2=" & exit /b 1)
 )
goto :eof

:regsubkeys
 setlocal enableextensions enabledelayedexpansion
 for /f "delims=" %%u in (
   '^(!_reg! query "%~1" /s /k /f "*"^) 2^>nul'
 ) do (
   for /f "tokens=1,2,3,4,* delims= " %%v in ("%%~u") do (
     call :contains "%%~x" ":" && set /a "_subs=%%~y"
   )
 )
 endlocal && (
   set /a "%2=%_subs%"
   if %_subs% gtr 0 (exit /b 0) else exit /b 1
 )
goto :eof

:regdefset
 setlocal enableextensions enabledelayedexpansion
 !_reg! add "%~1" /ve /t REG_SZ /d "%~2" /f 1>nul 2>&1
 endlocal && exit /b %errorlevel%
goto :eof

:regdefget
 setlocal enableextensions enabledelayedexpansion
 for /f "delims=" %%w in (
   '^(!_reg! query "%~1" /ve ^| !_find! "    REG_"^) 2^>nul'
 ) do (
   set "_tmp=%%w" & set "_tmp=!_tmp:    =	!"
   for /f "tokens=1,2,* delims=	" %%x in ("!_tmp!") do (
     set "_value=%%x" & set "_type=%%y" & set "_data=%%z"
   )
 )
 if "!_value!" equ "(Default)" (
   endlocal && (set "%2=%_data%" & exit /b 0)
 ) else (
   endlocal && (set "%2=" & exit /b 1)
 )
goto :eof

:sentinel
 setlocal enableextensions enabledelayedexpansion
 set /a "_i=0" & set /a "_f=0" & set /a "_err=0" & set "_finished=0"
 for /d %%z in (%~1) do (
   set /a "_i+=1" & call :regkeychk "!_hive!\!_key!\%%~z" && (
     set /a "_f+=1" & call :regdefget "!_hive!\!_key!\%%~z" _name
     if "!_finished!" equ "0" (set "_finished=!_name!") else set "_finished=!_finished!, !_name!"
   )
 )
 if !_f! neq !_i! (set "_def=C" & set /a "_err=1") else (set "_def=X" & set /a "_err=0")
 call :dynamo !number_of_processors! _timer
 choice /c "CX" /d "!_def!" /t !_timer! /n /m "Wait !_timer! Started: !_i! Finished: !_finished! [C]ontinue or e[X]it"
 endlocal && (
   if %errorlevel% neq 2 (goto sentinel) else (
     if %_err% neq 0 for /d %%z in (%~1) do !_kill! /f /fi "windowtitle eq %%~z" 2>nul 1>&2
     exit /b %_err%
   )
 )
goto :eof

:aggregate
 setlocal enableextensions enabledelayedexpansion
 set "_list=" & set /a "_dnum=0" & set /a "_fnum=0" & set /a "_errs=0"
 for /d %%z in (%~1) do (
   call :regdefget "!_hive!\!_key!\%%~z" _def && set "_list=!_def! !_list!"
   for /d %%y in (%~2) do (
     call :regget "!_hive!\!_key!\%%~z" %%~y && (set /a "_%%~y+=!%%~y!")
   )
 )
 endlocal && (
   set /a "%3=%_dnum%"
   set /a "%4=%_fnum%"
   set /a "%5=%_errs%"
   set "%6=%_list%"
 )
goto :eof

:affinity
 setlocal enableextensions enabledelayedexpansion
 call :dynamo !number_of_processors! _core
 set "_hexdigits=1248" & set "_zeros=00000000"
 set /a "_idx=(_core-1)%%4"
 set /a "_pad=(_core-1)/4"
 call set "_digit=%%_hexdigits:~%_idx%,1%%"
 call set "_tail=%%_zeros:~0,%_pad%%%"
 endlocal && set "%1=0x%_digit%%_tail%"
goto :eof

:dynamo
 setlocal enableextensions enabledelayedexpansion
 set /a "_base=1" & set /a "_max=%~1" & set /a "_const=32768"
 set /a "_rnd=(!random!*!_max!/!_const!)+!_base!"
 endlocal && (set /a "%2=%_rnd%")
goto :eof

:time
setlocal enableextensions enabledelayedexpansion
 for /f "delims=" %%z in (
   '!_cscript! //i //nologo //e:jscript "%~f0"'
 ) do set "_ldt=%%z"
endlocal && set "%1=%_ldt%"
goto :eof

rem */
var d = new Date();
WScript.Echo(
  ('0' + d.getFullYear()).slice(-2) +
  ('0' + (d.getMonth() + 1)).slice(-2) +
  ('0' + d.getDate()).slice(-2) +
  ('0' + d.getHours()).slice(-2) +
  ('0' + d.getMinutes()).slice(-2) +
  ('0' + d.getSeconds()).slice(-2) +
  ('0' + Math.floor(d.getMilliseconds() / 10)).slice(-2)
);
