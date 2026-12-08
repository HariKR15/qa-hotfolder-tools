@echo off
setlocal EnableDelayedExpansion

REM ============================================
REM Ordered Continuous Hot Folder Submission
REM Multiple input folders -> Multiple hot folders
REM ============================================

REM Source folders (each in quotes, separated by spaces)
set SOURCES="D:\testfile\OriginalFiles" "D:\testfile\OriginalFiles2"

REM Destination hot folders (each in quotes, separated by spaces)
set HOTFOLDERS="C:\Users\Admin\Desktop\qa-ypr" "C:\Users\Admin\Desktop\qa-ypr2"

REM Waiting time between files (seconds)
set "INTERVAL=20"

REM Wait when no files are found (seconds)
set "IDLE_WAIT=20"

set "FILELIST=%TEMP%\HotFolder_FileList.txt"

echo ============================================
echo Ordered Continuous Hot Folder Test (Multi)
echo Sources     : %SOURCES%
echo Hot Folders : %HOTFOLDERS%
echo Interval    : %INTERVAL% seconds
echo ============================================

:START_CYCLE
echo.
echo ===== Starting New Print Cycle =====

set "FOUND=0"

for %%S in (%SOURCES%) do (
    if not exist "%%~S\" (
        echo WARNING: Source not found: %%~S
    ) else (
        dir /b /a-d "%%~S" 2>nul | sort > "%FILELIST%"

        for /f "usebackq delims=" %%F in ("%FILELIST%") do (
            if exist "%%~S\%%F" (
                set "FOUND=1"
                echo.
                echo [!date! !time!] Importing: %%~S\%%F

                for %%H in (%HOTFOLDERS%) do (
                    if not exist "%%~H\" (
                        echo   ERROR: Hot folder not found: %%~H
                    ) else (
                        copy /Y "%%~S\%%F" "%%~H\" >nul
                        if errorlevel 1 (
                            echo   ERROR: Failed to copy to %%~H
                        ) else (
                            echo   SUCCESS: copied to %%~H
                        )
                    )
                )

                echo Waiting %INTERVAL% seconds...
                timeout /t %INTERVAL% /nobreak >nul
            )
        )
    )
)

if "!FOUND!"=="0" (
    echo No print files found in any source folder.
    timeout /t %IDLE_WAIT% /nobreak >nul
)

echo.
echo ===== Cycle complete. Starting next cycle... =====
goto START_CYCLE
