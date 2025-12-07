@echo off
title Tugas 1: RECOVERY BASIC
color 0A

echo.
echo === FASE RECOVERY DIMULAI ===
echo.

:: Menambahkan Timestamp ke Log
echo. >> recovery_log.txt
echo [Log Recovery] Waktu Mulai Recovery: %date% %time% >> recovery_log.txt

:: 1. Verifikasi Sumber Backup
if exist Backup_Restore (
    echo [Log Recovery] Sumber backup ditemukan.
) else (
    echo [Log Recovery] ERROR: Folder backup tidak ditemukan!
    echo.
    echo RECOVERY GAGAL. Cek kembali folder Backup_Restore.
    goto :end
)

:: 2. Membuat Ulang Direktori Data (Jika Hilang)
if not exist Data_Penting (
    mkdir Data_Penting
    echo [Log Recovery] Direktori Data_Penting berhasil dibuat ulang.
)

:: 3. Menyalin Data dari Backup ke Lokasi Asli (Pemulihan)
xcopy Backup_Restore Data_Penting /E /I /Y > nul

:: 4. Verifikasi Pemulihan
if exist Data_Penting\dokumen_penting.txt (
    echo [Log Recovery] dokumen_penting.txt berhasil dipulihkan!
    echo.
    echo *******************************************
    echo ** RECOVERY BERHASIL! **
    echo ** Cek folder Data_Penting dan file log. **
    echo *******************************************
) else (
    echo [Log Recovery] ERROR: Pemulihan dokumen_penting.txt GAGAL.
    echo.
    echo RECOVERY GAGAL.
)

:: Menambahkan Status Selesai ke Log
echo [Log Recovery] Proses Recovery Selesai. >> recovery_log.txt

:end
echo.
pause