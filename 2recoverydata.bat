@echo off
title Tugas 2: MODIFIKASI SCRIPT (BACKUP INTERMEDIATE)
color 0A

:: --- VARIABEL LOKASI ---
set "Source_Dir=Data_Proyek_Asli"
set "Backup_Dir=Backup_Destination"
set "Zip_File_Name=%Backup_Dir%_%date:~-4%%date:~-7,2%%date:~-10,2%.zip"
set /a Counter=0
set "TotalFilesToCopy=0"

echo.
echo === FASE BACKUP MODIFIKASI DIMULAI ===
echo [Log Recovery] Waktu Mulai Backup: %date% %time% >> recovery_log.txt
echo.

:: 1. Menghapus folder backup lama dan membuat yang baru
if exist "%Backup_Dir%" rmdir /S /Q "%Backup_Dir%"
mkdir "%Backup_Dir%"
echo [Log Recovery] Direktori backup sementara dibuat. >> recovery_log.txt

:: 2. Hitung total file PDF dan DOCX untuk Progress Bar
FOR %%f IN ("%Source_Dir%\*.pdf" "%Source_Dir%\*.docx") DO (
    set /a TotalFilesToCopy+=1
)
echo Ditemukan %TotalFilesToCopy% file (.pdf & .docx) yang akan di-backup.
echo.

:: 3. Backup Hanya File Tertentu (.pdf dan .docx) & Progress Counter
echo --- Memulai Backup (Hanya .PDF dan .DOCX) ---
FOR %%f IN ("%Source_Dir%\*.pdf" "%Source_Dir%\*.docx") DO (
    set /a Counter+=1
    :: Tampilkan Progress Bar/Counter
    echo. | set /p "=Proses Backup: %Counter%/%TotalFilesToCopy%. Menyalin: %%~nxf ... "
    COPY "%%f" "%Backup_Dir%" > nul
    echo Selesai.
    echo [Log Recovery] File %%~nxf berhasil disalin. >> recovery_log.txt
)

echo.
echo --- VERIFIKASI INTEGRITAS DATA (Checksum & Ukuran) ---
set "VerifyFile=Laporan_Keuangan.pdf"

:: Verifikasi Ukuran File
echo. | set /p "=Membandingkan ukuran file %VerifyFile%..."
FOR %%A IN ("%Source_Dir%\%VerifyFile%") DO SET "SizeAsli=%%~zA"
FOR %%B IN ("%Backup_Dir%\%VerifyFile%") DO SET "SizeBackup=%%~zB"

if "%SizeAsli%"=="%SizeBackup%" (
    echo BERHASIL (Ukuran: %SizeAsli% bytes).
    echo [Log Recovery] Verifikasi Ukuran %VerifyFile%: BERHASIL. Ukuran: %SizeAsli% >> recovery_log.txt
) else (
    echo GAGAL (Asli: %SizeAsli%, Backup: %SizeBackup% bytes).
    echo [Log Recovery] Verifikasi Ukuran %VerifyFile%: GAGAL. >> recovery_log.txt
)

:: 4. Verifikasi Checksum SHA256 (Menggunakan certutil)
echo. | set /p "=Menghitung Checksum SHA256 file %VerifyFile% di folder backup..."
certutil -hashfile "%Backup_Dir%\%VerifyFile%" SHA256 > "%Backup_Dir%\checksum_file.txt"
echo Selesai.

echo Checksum SHA256 untuk %VerifyFile%:
type "%Backup_Dir%\checksum_file.txt" | find /V "hashfile"
echo [Log Recovery] Checksum SHA256 untuk %VerifyFile% tercatat. >> recovery_log.txt

echo.
echo --- COMPRESS KE .ZIP ---
echo. | set /p "=Membuat kompresi file ZIP (%Zip_File_Name%)... "

:: 5. Kompres hasil backup ke .zip (Menggunakan PowerShell)
PowerShell -Command "Compress-Archive -Path '%Backup_Dir%\*' -DestinationPath '%Zip_File_Name%' -Force"

echo BERHASIL.
echo [Log Recovery] Hasil backup berhasil dikompres ke %Zip_File_Name%. >> recovery_log.txt

echo.
echo *******************************************
echo ** TUGAS 2 SELESAI! **
echo ** Cek file %Zip_File_Name% dan file recovery_log.txt **
echo *******************************************

echo [Log Recovery] Proses Tugas 2 Selesai. >> recovery_log.txt
echo.
pause