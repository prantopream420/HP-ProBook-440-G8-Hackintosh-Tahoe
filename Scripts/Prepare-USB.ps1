$ErrorActionPreference = "Stop"

Write-Host "============================================================================" -ForegroundColor Cyan
Write-Host "  HP ProBook 440 G8 - macOS 26 Tahoe Hackintosh USB Builder" -ForegroundColor Cyan
Write-Host "============================================================================" -ForegroundColor Cyan
Write-Host ""

$d = Get-Disk -Number 2 -ErrorAction SilentlyContinue
if (-not $d -or $d.BusType -ne 'USB') {
    Write-Host "ERROR: Disk 2 is not a USB drive!" -ForegroundColor Red
    Read-Host "Press Enter to exit"
    exit 1
}

$sizeGB = [math]::Round($d.Size / 1GB, 2)
Write-Host "Found USB Disk 2: $($d.FriendlyName) ($sizeGB GB)" -ForegroundColor Green
Write-Host ""
Write-Host "WARNING: This will ERASE all data on Disk 2 and create:" -ForegroundColor Yellow
Write-Host "  - O:\ (2 GB FAT32 - OPENCORE: EFI + macOS 26 Tahoe Recovery)"
Write-Host "  - U:\ (~56 GB exFAT 512K - UnPlugged: InstallAssistant.pkg + PostInstall)"
Write-Host ""

$confirm = Read-Host "Type YES to continue"
if ($confirm -ne "YES") {
    Write-Host "Aborted."
    Read-Host "Press Enter to exit"
    exit 0
}

$base = $PSScriptRoot

Write-Host ""
Write-Host "[1/4] Dismounting existing USB volumes and partitioning Disk 2..." -ForegroundColor Cyan

# Release any open locks from Explorer / AutoPlay
Get-Partition -DiskNumber 2 -ErrorAction SilentlyContinue | Where-Object { $_.DriveLetter } | ForEach-Object {
    $dl = "$($_.DriveLetter):"
    Write-Host "  Dismounting $dl ..."
    & mountvol.exe $dl /p | Out-Null
}

# Cycle offline/online to clear stubborn handles, then clear readonly
Set-Disk -Number 2 -IsOffline $true -ErrorAction SilentlyContinue
Start-Sleep -Seconds 1
Set-Disk -Number 2 -IsOffline $false -ErrorAction SilentlyContinue
Set-Disk -Number 2 -IsReadOnly $false -ErrorAction SilentlyContinue
Start-Sleep -Seconds 1

# Clear and initialize as GPT
try {
    Clear-Disk -Number 2 -RemoveData -RemoveOEM -Confirm:$false -ErrorAction Stop
} catch {
    # If already uninitialized/empty, Initialize-Disk will handle it; otherwise rethrow
    if ($_.Exception.Message -notmatch "not been initialized|no partitions") {
        Write-Host "  Clear-Disk note: $($_.Exception.Message)" -ForegroundColor Yellow
        # Fallback: remove partitions individually
        Get-Partition -DiskNumber 2 -ErrorAction SilentlyContinue | Remove-Partition -Confirm:$false -ErrorAction SilentlyContinue
    }
}

$d = Get-Disk -Number 2
if ($d.PartitionStyle -eq 'RAW') {
    Initialize-Disk -Number 2 -PartitionStyle GPT
} elseif ($d.PartitionStyle -ne 'GPT') {
    Set-Disk -Number 2 -PartitionStyle GPT
}

Write-Host "  Creating O:\ (2 GB FAT32 OPENCORE)..."
$p1 = New-Partition -DiskNumber 2 -Size 2GB -DriveLetter O
Format-Volume -Partition $p1 -FileSystem FAT32 -NewFileSystemLabel "OPENCORE" -Confirm:$false | Out-Null

Write-Host "  Creating U:\ (exFAT 512K UnPlugged)..."
$p2 = New-Partition -DiskNumber 2 -UseMaximumSize -DriveLetter U
Format-Volume -Partition $p2 -FileSystem exFAT -AllocationUnitSize 524288 -NewFileSystemLabel "UnPlugged" -Confirm:$false | Out-Null

Start-Sleep -Seconds 2

Write-Host ""
Write-Host "[2/4] Copying EFI and Tahoe Recovery to O:\ ..." -ForegroundColor Cyan
& robocopy.exe (Join-Path $base "OPENCORE") "O:\" /E /NFL /NDL /NJH /NJS
if ($LASTEXITCODE -ge 8) {
    Write-Host "ERROR: Failed copying OPENCORE files to O:\ (robocopy exit $LASTEXITCODE)." -ForegroundColor Red
    Read-Host "Press Enter to exit"
    exit 1
}

Write-Host ""
Write-Host "[3/4] Copying UnPlugged and PostInstall files to U:\ ..." -ForegroundColor Cyan
& robocopy.exe (Join-Path $base "UnPlugged_Files") "U:\" /E /NFL /NDL /NJH /NJS
if ($LASTEXITCODE -ge 8) {
    Write-Host "ERROR: Failed copying UnPlugged_Files to U:\ (robocopy exit $LASTEXITCODE)." -ForegroundColor Red
    Read-Host "Press Enter to exit"
    exit 1
}

Write-Host ""
Write-Host "[4/4] Copying 18.38 GB InstallAssistant.pkg to U:\ (this may take a few minutes)..." -ForegroundColor Cyan
$pkgDir = "C:\Users\HP\Downloads\gibMacOS-master\macOS Downloads\publicrelease\142-54128 - 26.7.3 macOS Tahoe (25G342)"
& robocopy.exe $pkgDir "U:\" "InstallAssistant.pkg" /NFL /NDL /NJH /NJS
if ($LASTEXITCODE -ge 8) {
    Write-Host "ERROR: Failed copying InstallAssistant.pkg to U:\ (robocopy exit $LASTEXITCODE)." -ForegroundColor Red
    Read-Host "Press Enter to exit"
    exit 1
}

Write-Host ""
Write-Host "============================================================================" -ForegroundColor Green
Write-Host "  SUCCESS! USB Pendrive is ready." -ForegroundColor Green
Write-Host "  Please safely eject O:\ and U:\ before rebooting." -ForegroundColor Green
Write-Host "============================================================================" -ForegroundColor Green
Get-ChildItem O:\ | Format-Table Name, Length -AutoSize
Get-ChildItem U:\ | Format-Table Name, Length -AutoSize
Read-Host "Press Enter to close"
