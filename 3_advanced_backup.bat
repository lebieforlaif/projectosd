@echo off
title Tugas 3: SKENARIO ADVANCED BACKUP
color 1F

echo.
echo =======================================================
echo === TUGAS 3: ADVANCED BACKUP SIMULATOR ===
echo =======================================================
echo.

:: 1. Selective Backup: Meminta input folder
set /p "FOLDER_TO_BACKUP=Masukkan NAMA FOLDER yang ingin di-backup (misal: Data_Proyek_Asli): "

if not exist "%FOLDER_TO_BACKUP%" (
    echo ERROR: Folder "%FOLDER_TO_BACKUP%" tidak ditemukan.
    echo Script dibatalkan.
    goto :end
)

set "SOURCE_FOLDER=%FOLDER_TO_BACKUP%"
set "DESTINATION_BASE=Advanced_Backup_Restore"

:: 2. Setup folder destinasi
if not exist "%DESTINATION_BASE%" mkdir "%DESTINATION_BASE%"

echo [Log Advanced] Backup dimulai pada %date% %time%. >> advanced_log.txt
echo [Log Advanced] Folder sumber: %SOURCE_FOLDER% >> advanced_log.txt

:: Menjalankan Skrip PowerShell untuk Incremental, Scheduled, dan Email
PowerShell -NoProfile -ExecutionPolicy Bypass -File "3_advanced_backup_core.ps1" -SourcePath "%SOURCE_FOLDER%" -DestPath "%DESTINATION_BASE%"

:end
echo.
pause