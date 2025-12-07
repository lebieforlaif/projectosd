@echo off
title Tugas 2: SETUP LINGKUNGAN DATA
color 0B

set "Source_Dir=Data_Proyek_Asli"
set "Backup_Dir=Backup_Destination"

echo.
echo === SETUP LINGKUNGAN DATA DIMULAI ===
echo.

:: Hapus folder lama dan buat folder baru untuk percobaan bersih
if exist "%Source_Dir%" rmdir /S /Q "%Source_Dir%"
if exist "%Backup_Dir%" rmdir /S /Q "%Backup_Dir%"
mkdir "%Source_Dir%"

echo [Log Setup] Direktori Data_Proyek_Asli berhasil dibuat. >> recovery_log.txt

:: Membuat file dengan ekstensi yang diminta (.pdf, .docx)
echo Data penting dokumen >> "%Source_Dir%\Kontrak_Proyek.docx"
echo Laporan final tahunan >> "%Source_Dir%\Laporan_Keuangan.pdf"
echo Detail rapat mingguan >> "%Source_Dir%\Notulen_Rapat.docx"

:: Membuat file yang HARUS DIABAIKAN (.txt, .log)
echo Catatan sementara >> "%Source_Dir%\Catatan_Sistem.txt"
echo History Error >> "%Source_Dir%\Error_2025.log"

echo [Log Setup] Berhasil membuat 5 file data (3 penting, 2 diabaikan). >> recovery_log.txt
echo [Log Setup] Proses Setup Selesai. >> recovery_log.txt

echo.
echo *******************************************
echo ** SETUP SELESAI! **
echo ** Data siap untuk di-backup dengan script modifikasi. **
echo *******************************************
echo.
pause