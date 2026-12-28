@echo off
chcp 65001>nul

set msgExe=%~dp0%\msg.exe

rem 2026.11.07 調整路徑 
set phoneFile=D:\backupPhoneAndCloud\phoneFile
set diskBackupDisc=E:
set backupRoot=%diskBackupDisc%\backup_phone

rem 2026.12.28 增加檢查是否所有資料夾都備份成功 
set isSuccess=true

rem 先檢查是否插入備份硬碟 
call util.bat "checkIsHasDisk" "%diskBackupDisc%"

rem 若備份root不存在，先建其資料夾 
if not exist "%backupRoot%" (
	mkdir "%backupRoot%"
)

rem 備份文件 
rem 2026.12.28 增加清空整個目錄(含子資料夾) 
set fileName=文件
call util.bat "copyFile" "%backupRoot%" "%phoneFile%" "%fileName%"
call :checkBackup 
if "%isBackupOk%" equ "true" (
	call :deletePhoneFile ""
)

rem 備份写真 
rem 2026.02.23 合併写真、映画為圖集 
rem 2026.10.03 增加刪除目錄下特定目錄的所有檔案 
set fileName=圖集
call util.bat "copyFile" "%backupRoot%" "%phoneFile%" "%fileName%"
call :checkBackup 
if "%isBackupOk%" equ "true" (
	call :deletePhoneFile "上班"
	call :deletePhoneFile "人"
	call :deletePhoneFile "可愛生物"
	call :deletePhoneFile "教召"
	call :deletePhoneFile "日本語"
	call :deletePhoneFile "暫時"
	call :deletePhoneFile "桌面UI"
	call :deletePhoneFile "梗圖"
	call :deletePhoneFile "正妹吧"
	call :deletePhoneFile "程式"
	call :deletePhoneFile "程式畫畫"
	call :deletePhoneFile "美景"
	call :deletePhoneFile "色々"
	call :deletePhoneFile "雜項"
	call :deletePhoneFile "黃姓祖先"
)

rem 備份映画 
rem 2026.02.23 合併写真、映画為圖集 
rem set fileName=映画 
rem call util.bat "copyFile" "%backupRoot%" "%phoneFile%" "%fileName%" 

rem 備份音樂 
rem 2026.12.28 增加清空整個目錄(含子資料夾) 
set fileName=音樂
call util.bat "copyFile" "%backupRoot%" "%phoneFile%" "%fileName%"
call :checkBackup 
if "%isBackupOk%" equ "true" (
	call :deletePhoneFile ""
)

rem 2026.07.24 增加備份bubble 
rem 2026.12.28 增加清空整個目錄(含子資料夾) 
set fileName=bubble
call util.bat "copyFile" "%backupRoot%" "%phoneFile%" "%fileName%"
call :checkBackup 
if "%isBackupOk%" equ "true" (
	call :deletePhoneFile ""
)

rem 2026.12.28 增加備份bubbleTranslator 
rem 2026.12.28 增加清空整個目錄(含子資料夾) 
set fileName=bubbleTranslator
call util.bat "copyFile" "%backupRoot%" "%phoneFile%" "%fileName%"
call :checkBackup 
if "%isBackupOk%" equ "true" (
	call :deletePhoneFile ""
)

rem 2026.12.28 有資料夾失敗時另外處理 
setlocal enabledelayedexpansion
if "%isSuccess%" equ "false" (
	set msg=備份失敗
	if exist "%msgExe%" (
		"%msgExe%" ^* "!msg!" 
	)else (
		echo !msg! 
	)
	echo 請按任意鍵退出... 
	pause>nul
)else (
	set msg=備份完畢
	if exist "%msgExe%" (
		"%msgExe%" ^* "!msg!" 
	)else (
		echo !msg! 
		echo 請按任意鍵退出... 
		pause>nul
	)
)
endlocal
exit

rem 2026.12.28 檢查剛才的備份是否成功(robocopy回傳4以上視為失敗)，需緊接在copyFile之後呼叫 
:checkBackup
if errorlevel 4 (
	set isBackupOk=false
	set isSuccess=false
	echo 【%fileName%】備份失敗，略過清空 
)else (
	set isBackupOk=true
)
rem ver>nul把errorlevel歸零，避免來源不存在(沒執行robocopy)時沿用上一次的值
ver >nul
goto :eof

rem 刪除手機資料夾內指定目錄的所有檔案(參數1為指定目錄的名稱，空字串代表整個分類目錄) 
:deletePhoneFile
set deleteDir=%phoneFile%\%fileName%\%~1
if exist "%deleteDir%" (
	echo 開始刪除【%deleteDir%】內的檔案...
	rem 整個刪除後重建同名空目錄，達到清空內容、保留目錄 
	rd /s /q "%deleteDir%"
	mkdir "%deleteDir%"
	echo 【%deleteDir%】內的檔案刪除完畢
)
goto :eof