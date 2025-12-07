@echo off
title Tugas 1: SETUP BASIC RECOVERY
color 0B

echo.
echo === FASE SETUP DIMULAI ===
echo.

:: 1. Membuat Direktori Data dan Backup
mkdir Data_Penting
mkdir Backup_Restore
echo [Log Setup] Direktori Data_Penting dan Backup_Restore berhasil dibuat. >> recovery_log.txt

:: 2. Membuat File Data Penting
echo Ini adalah data asli dan sangat penting. > Data_Penting\dokumen_penting.txt
echo [Log Setup] dokumen_penting.txt berhasil dibuat. >> recovery_log.txt

:: 3. Membuat Backup Awal
xcopy Data_Penting Backup_Restore /E /I /Y > nul
echo [Log Setup] Backup awal berhasil disimpan di Backup_Restore. >> recovery_log.txt

echo.
echo *******************************************
echo ** SETUP SELESAI! **
echo ** Data anda sekarang di-backup. **
echo *******************************************

:: 4. Simulasi Kehilangan Data (Menghapus data asli)
echo.
echo --- SIMULASI KEHILANGAN DATA (DELIBERATE) ---
del Data_Penting\dokumen_penting.txt
rmdir /S /Q Data_Penting
echo [Log Setup] Direktori Data_Penting TELAH DIHAPUS. >> recovery_log.txt
echo [Log Setup] Proses Setup Selesai. >> recovery_log.txt

echo.
pause