# --- Script to Enable Xbox Fullscreen Experience (ViVeTool & Registry) ---
# This script automates the process of enabling the hidden Xbox Fullscreen Experience feature.
# It requires Administrator privileges to run.

# Set the log file to the same directory as the script.
$LogFile = Join-Path -Path $PSScriptRoot -ChildPath "Xbox_Fullscreen_Setup.log"
$ToolUrl = "https://github.com/thebookisclosed/ViVe/releases/download/v0.3.4/ViVeTool-v0.3.4-IntelAmd.zip"
$ZipName = "ViveTool.zip"
$TargetDir = "C:\ViveTool"
$TempPath = Join-Path $env:TEMP $ZipName
$ErrorActionPreference = "Stop" # Ensure errors are caught

# Start logging and clear previous log
"--- STARTING XBOX FULLSCREEN SETUP SCRIPT ---" | Out-File $LogFile -Force
"Execution Time: $(Get-Date)" | Add-Content $LogFile

Write-Host "--- Xbox Fullscreen Experience Setup ---" -ForegroundColor Green
Write-Host "Log file created at: $LogFile" -ForegroundColor Yellow

# Function to write log and host message
function Log-Action {
    param([string]$Message, [string]$HostColor="Cyan", [string]$LogContent=$Message)
    Write-Host "$Message" -ForegroundColor $HostColor
    "$LogContent" | Add-Content $LogFile
}

# ----------------------------------------------------
# 0. Failsafe: Check for Administrator privileges
# ----------------------------------------------------
Log-Action -Message "0. Checking for Administrator privileges..."
if (-NOT ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Log-Action -Message "    ERROR: This script must be run with Administrator privileges. Please re-run as an Administrator." -HostColor Red -LogContent "ADMIN CHECK FAILED: Not running as Administrator."
    pause
    exit 1
}
Log-Action -Message "    Administrator check passed." -HostColor Green

# ----------------------------------------------------
# 1. Download ViVeTool
# ----------------------------------------------------
Log-Action -Message "1. Downloading ViVeTool from GitHub..." -LogContent "Attempting download from $ToolUrl"
try {
    Invoke-WebRequest -Uri $ToolUrl -OutFile $TempPath
    # Failsafe: Validate the downloaded file
    if (-not (Test-Path $TempPath) -or (Get-Item $TempPath).Length -eq 0) {
        Log-Action -Message "    ERROR: Downloaded file is missing or empty. (See log for details)" -HostColor Red -LogContent "DOWNLOADED FILE CHECK FAILED: File not found or is 0 bytes."
        pause
        exit 1
    }
    Log-Action -Message "    Download successful and file validated." -HostColor Green
}
catch {
    Log-Action -Message "    ERROR: Failed to download ViveTool. Check internet connection or URL. (See log for details)" -HostColor Red -LogContent "DOWNLOAD FAILED: $($_.Exception.Message)"
    pause
    exit 1
}

Read-Host "`nPress Enter to proceed to extraction and setup..." | Out-Null

# ----------------------------------------------------
# 2. Extract and Move to C:\ViveTool
# ----------------------------------------------------
Log-Action -Message "2. Creating and setting up $TargetDir..."
try {
    if (Test-Path $TargetDir) {
        Log-Action -Message "    Removing existing $TargetDir..." -HostColor Yellow
        Remove-Item $TargetDir -Recurse -Force
    }
    
    New-Item -ItemType Directory -Path $TargetDir -Force | Out-Null
    Expand-Archive -Path $TempPath -DestinationPath $TargetDir -Force
    Remove-Item $TempPath -Force
    
    Log-Action -Message "    Extraction and setup complete." -HostColor Green
}
catch {
    Log-Action -Message "    ERROR: Failed to extract or move ViVeTool. (See log for details)" -HostColor Red -LogContent "EXTRACTION FAILED: $($_.Exception.Message)"
    pause
    exit 1
}

Read-Host "`nPress Enter to proceed to ViVeTool execution..." | Out-Null

# ----------------------------------------------------
# 3. Execute ViVeTool commands
# ----------------------------------------------------
Log-Action -Message "3. Executing ViVeTool commands to enable features..."
Set-Location $TargetDir

try {
    # Feature ID 52580392
    Log-Action -Message "    Enabling feature ID 52580392..." -HostColor DarkCyan
    $result1 = (.\vivetool.exe /enable /id:52580392)
    Log-Action -Message "    Status: $result1" -HostColor Gray -LogContent "ID 52580392 Result: $result1"
    # Failsafe: Check command output
    if ($result1 -notmatch "Successfully set feature configuration" -and $result1 -notmatch "is already enabled") {
        Log-Action -Message "    ERROR: ViVeTool command for ID 52580392 failed. (See log for details)" -HostColor Red -LogContent "VIVETOOL EXECUTION FAILED FOR ID 52580392: $result1"
        pause
        exit 1
    }
    
    # Feature ID 50902630
    Log-Action -Message "    Enabling feature ID 50902630..." -HostColor DarkCyan
    $result2 = (.\vivetool.exe /enable /id:50902630)
    Log-Action -Message "    Status: $result2" -HostColor Gray -LogContent "ID 50902630 Result: $result2"
    # Failsafe: Check command output
    if ($result2 -notmatch "Successfully set feature configuration" -and $result2 -notmatch "is already enabled") {
        Log-Action -Message "    ERROR: ViVeTool command for ID 50902630 failed. (See log for details)" -HostColor Red -LogContent "VIVETOOL EXECUTION FAILED FOR ID 50902630: $result2"
        pause
        exit 1
    }
    
    Log-Action -Message "    ViVeTool execution complete." -HostColor Green
}
catch {
    Log-Action -Message "    ERROR: ViVeTool command failed. (See log for details)" -HostColor Red -LogContent "VIVETOOL FAILED: $($_.Exception.Message)"
    pause
    exit 1
}

Read-Host "`nPress Enter to proceed to Registry edit..." | Out-Null

# ----------------------------------------------------
# 4. Edit Registry (DeviceForm)
# ----------------------------------------------------
Log-Action -Message "4. Applying Registry edit (DeviceForm = 46)..."
$RegistryPath = "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\OEM"
$ValueName = "DeviceForm"
$ValueData = 46 # Decimal value (2E Hex)

try {
    New-Item -Path $RegistryPath -ErrorAction SilentlyContinue | Out-Null
    Set-ItemProperty -Path $RegistryPath -Name $ValueName -Value $ValueData -Type DWORD -Force
    # Failsafe: Validate the registry write
    $writtenValue = Get-ItemProperty -Path $RegistryPath -Name $ValueName -ErrorAction SilentlyContinue | Select-Object -ExpandProperty $ValueName
    if ($writtenValue -ne $ValueData) {
        Log-Action -Message "    ERROR: Registry write validation failed. The key was not set correctly." -HostColor Red -LogContent "REGISTRY VALIDATION FAILED: Expected '$ValueData', but found '$writtenValue'."
        pause
        exit 1
    }
    Log-Action -Message "    Registry successfully updated and validated." -HostColor Green -LogContent "Registry Key $ValueName set to $ValueData."
}
catch {
    Log-Action -Message "    ERROR: Failed to modify the registry. (See log for details)" -HostColor Red -LogContent "REGISTRY FAILED: $($_.Exception.Message)"
    pause
    exit 1
}

# ----------------------------------------------------
# 5. Final Instructions
# ----------------------------------------------------
Write-Host ""
Write-Host "--- SETUP COMPLETE ---" -ForegroundColor Yellow
Write-Host "The script finished successfully. Check the log file on your desktop for details." -ForegroundColor Yellow
Write-Host "You must RESTART YOUR PC now for the changes to take effect." -ForegroundColor Yellow
Write-Host "After the restart, go to Settings > Gaming to find the new 'Full screen experience' tab." -ForegroundColor Yellow

"--- SCRIPT COMPLETED SUCCESSFULLY ---" | Add-Content $LogFile

# Final pause to keep the window open
Read-Host "`nPress Enter to close the script window." | Out-Null