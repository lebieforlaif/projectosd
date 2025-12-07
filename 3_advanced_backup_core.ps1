# Requires Windows 7/Server 2008 R2 or later (for Compress-Archive)

param(
    [Parameter(Mandatory=$true)]
    [string]$SourcePath,
    [Parameter(Mandatory=$true)]
    [string]$DestPath
)

# --- KONFIGURASI PENTING ---
$Minutes = 5  # X menit untuk Scheduled Backup. Ganti angka ini sesuai kebutuhan.
$EmailTo = "target.email@example.com" # Ganti dengan email tujuan (misal: email mahasiswa)
$EmailFrom = "backup.server@localhost" # Ganti dengan email pengirim
$SmtpServer = "smtp.mailserver.com" # Ganti dengan server SMTP yang valid (misal: smtp.gmail.com)
$LogFile = "advanced_log.txt"
$DateTime = Get-Date -Format "yyyyMMdd_HHmmss"

# ========================================================
# 1. INCREMENTAL BACKUP CORE
# ========================================================

function Perform-IncrementalBackup {
    Write-Host "--- Memulai Incremental Backup ---"
    Add-Content -Path $LogFile -Value "[Log Advanced] Memulai Incremental Backup pada $DateTime."

    # Membuat folder backup berdasarkan waktu
    $CurrentDest = Join-Path -Path $DestPath -ChildPath "Backup_$DateTime"
    New-Item -ItemType Directory -Path $CurrentDest | Out-Null
    
    # Mencari file yang BARU atau BERUBAH sejak backup terakhir.
    # Kriteria: LastWriteTime lebih besar dari file backup sebelumnya.
    $LastBackupDir = Get-ChildItem -Path $DestPath | Sort-Object LastWriteTime -Descending | Select-Object -First 1

    if ($LastBackupDir -and ($LastBackupDir.Name -ne "Backup_$DateTime")) {
        $ReferenceDate = $LastBackupDir.LastWriteTime
        Write-Host "Mengacu pada backup terakhir: $($LastBackupDir.Name) ($ReferenceDate)"
        $FilesToCopy = Get-ChildItem -Path $SourcePath -Recurse | Where-Object { $_.LastWriteTime -gt $ReferenceDate -and -not $_.PSIsContainer }
        $BackupType = "Incremental"
    } else {
        # Jika tidak ada backup sebelumnya, lakukan Full Backup
        $FilesToCopy = Get-ChildItem -Path $SourcePath -Recurse | Where-Object { -not $_.PSIsContainer }
        $BackupType = "Full"
    }
    
    $Count = 0
    Write-Host "Tipe Backup: $BackupType. File yang ditemukan: $($FilesToCopy.Count)"
    
    foreach ($File in $FilesToCopy) {
        $Count++
        $DestFile = Join-Path -Path $CurrentDest -ChildPath (Split-Path -Path $File.FullName -NoQualifier -Qualifier $SourcePath)
        $DestDir = Split-Path -Path $DestFile -Parent
        
        if (-not (Test-Path $DestDir)) {
            New-Item -ItemType Directory -Path $DestDir | Out-Null
        }
        
        # Copy file yang BERUBAH/BARU
        Copy-Item -Path $File.FullName -Destination $DestDir -Force
        
        # Progress Counter
        Write-Progress -Activity "Incremental Backup $SourcePath" -Status "Menyalin file ($Count/$($FilesToCopy.Count))" -PercentComplete (($Count / $FilesToCopy.Count) * 100)
    }

    $ZipPath = Join-Path -Path $DestPath -ChildPath "Backup_$DateTime.zip"
    Compress-Archive -Path "$CurrentDest\*" -DestinationPath $ZipPath -Force
    Remove-Item -Path $CurrentDest -Recurse -Force
    
    $BackupStatus = "Berhasil ($BackupType) - $Count file disalin."
    Add-Content -Path $LogFile -Value "[Log Advanced] Backup $BackupType Selesai: $BackupStatus"
    
    # 2. EMAIL NOTIFICATION
    Send-Notification $BackupStatus $ZipPath
    
    Write-Host "Backup selesai. File ZIP: $ZipPath"
}

# ========================================================
# 2. SCHEDULED BACKUP (Menggunakan Panggilan Sederhana)
# ========================================================
# Untuk tugas ini, kita hanya melakukan satu kali run dan mengasumsikan scheduled job
# akan diatur di Windows Task Scheduler untuk memanggil skrip ini setiap X menit.
# Namun, sebagai simulasi, kita tunjukkan fungsi yang akan dipanggil.

function Start-ScheduledBackup {
    Write-Host "Simulasi Scheduled Backup: Script ini akan dipanggil setiap $Minutes menit."
    Add-Content -Path $LogFile -Value "[Log Advanced] Pengaturan Scheduled Backup: Setiap $Minutes menit."
    
    # Di lingkungan nyata, baris di bawah ini akan diatur sebagai Scheduled Task
    Perform-IncrementalBackup
}

# ========================================================
# 3. EMAIL NOTIFICATION
# ========================================================

function Send-Notification {
    param(
        [string]$Status,
        [string]$AttachmentPath
    )
    
    $Subject = "Notifikasi Backup Selesai - Status: $Status"
    $Body = "Backup data folder '$SourcePath' telah selesai pada $DateTime. Status: $Status. (File ZIP: $AttachmentPath)"
    
    # --- BARIS BERIKUT DINONAKTIFKAN (SIMULASI EMAIL) ---
    try {
        # Send-MailMessage -To $EmailTo -From $EmailFrom -Subject $Subject -Body $Body -SmtpServer $SmtpServer -Attachments $AttachmentPath
        
        # --- NOTIFIKASI SIMULASI ---
        Write-Host "==================================================="
        Write-Host " NOTIFIKASI EMAIL (SIMULASI) " -ForegroundColor Green
        Write-Host "---------------------------------------------------"
        Write-Host "To: $EmailTo"
        Write-Host "From: $EmailFrom"
        Write-Host "Subject: $Subject"
        Write-Host "Body: $Body"
        Write-Host "Status: Pengiriman email ASLI dinonaktifkan." -ForegroundColor Yellow
        Write-Host "==================================================="
        
        Add-Content -Path $LogFile -Value "[Log Advanced] Notifikasi email berhasil disimulasikan. Status: $Status"
    }
    catch {
        Write-Host "Terjadi kesalahan saat mencoba mengirim notifikasi (simulasi dinonaktifkan)." -ForegroundColor Yellow
        Add-Content -Path $LogFile -Value "[Log Advanced] ERROR: Gagal mengirim email (Simulasi dinonaktifkan)."
    }
}

# --- JALANKAN FUNGSI UTAMA ---
Start-ScheduledBackup

Write-Host "Script Selesai."