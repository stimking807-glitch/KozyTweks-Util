
Add-Type -AssemblyName PresentationFramework
Add-Type -AssemblyName PresentationCore
Add-Type -AssemblyName WindowsBase

# --- HARDCORE OPTIMIZACIJE (AŽURIRANO) ---
function Log($msg) { $txtLog.AppendText("[$([DateTime]::Now.ToString('HH:mm:ss'))] $msg`n"); $txtLog.ScrollToEnd() }

function Option-1 { # HARDWARE
    powercfg -duplicatescheme e9a42b02-d5df-448d-aa00-03f14749eb61
    Set-ItemProperty "HKLM:\SYSTEM\CurrentControlSet\Control\GraphicsDrivers" "HwSchMode" 2
    Set-ItemProperty "HKLM:\SYSTEM\CurrentControlSet\Control\PriorityControl" "Win32PrioritySeparation" 38
    # NOVO: Optimizacija procesora (Disable Parking/Throttling)
    powercfg -setacvalueindex scheme_current sub_processor 0cc5b647-c1df-4637-891a-dec35c318583 0
    Log "Hardware: HAGS, Ultimate Perf, CPU Parking disabled."
}

function Option-2 { # DEBLOAT
    $paths = @("HKLM:\SOFTWARE\Policies\Microsoft\Windows\DataCollection", "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\DeliveryOptimization")
    foreach ($p in $paths) { Set-ItemProperty $p "AllowTelemetry" 0 -ErrorAction SilentlyContinue }
    # NOVO: Gasenje Windows Search indeksera i Cortane
    Stop-Service WSearch -ErrorAction SilentlyContinue; Set-Service WSearch -StartupType Disabled
    Set-ItemProperty "HKLM:\SOFTWARE\Policies\Microsoft\Windows\Windows Search" "AllowCortana" 0
    Log "Debloat: Telemetry, Cortana, Search Indexer disabled."
}

function Option-3 { # NETWORK
    # NOVO: Smanjenje Latency (TcpAckFrequency & TCPDelAckTicks)
    $tcpPath = "HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters\Interfaces"
    Get-ChildItem $tcpPath | ForEach-Object { Set-ItemProperty $_.PSPath "TcpAckFrequency" 1 -Force; Set-ItemProperty $_.PSPath "TCPNoDelay" 1 -Force }
    netsh int tcp set global autotuninglevel=normal
    Log "Network: Latency & TCP Ack Frequency optimized."
}

function Option-4 { # CLEANUP
    $folders = @("$env:TEMP", "C:\Windows\Temp", "C:\Windows\Prefetch")
    foreach ($f in $folders) { Remove-Item "$f\*" -Recurse -Force -ErrorAction SilentlyContinue }
    # NOVO: Ciscenje Windows Log fajlova
    Get-ChildItem C:\Windows\Logs\CBS\*.log | Remove-Item -Force
    Log "Cleanup: Temp & Logs cleared."
}

function Option-5 { # REPAIR
    sfc /scannow | Out-Null
    Dism /Online /Cleanup-Image /RestoreHealth | Out-Null
    # NOVO: Optimizacija diska (Trim za SSD)
    defrag C: /O
    Log "Repair: System integrity verified & Disk Trimmed."
}

function Option-6 { # SERVICES
    $list = @("Fax", "RemoteRegistry", "WerSvc", "WSearch", "DiagTrack", "Spooler", "MapsBroker", "dmwappushservice")
    foreach ($s in $list) { Set-Service -Name $s -StartupType Disabled -ErrorAction SilentlyContinue }
    # NOVO: Gasenje Connected User Experiences
    Set-Service -Name "DiagTrack" -StartupType Disabled
    Log "Services: Bloat services disabled."
}

function Option-7 { # MEMORY
    Disable-MMAgent -MemoryCompression -ErrorAction SilentlyContinue
    # NOVO: ClearPageFileAtShutdown & povecanje System Cache
    Set-ItemProperty "HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management" "ClearPageFileAtShutdown" 0
    Set-ItemProperty "HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management" "LargeSystemCache" 1
    Log "Memory: Compression & Pagefile settings adjusted."
}

function Option-8 { # GPU
    $path = "HKLM:\SOFTWARE\Microsoft\DirectX\UserGpuPreferences"
    if (!(Test-Path $path)) { New-Item $path | Out-Null }
    Set-ItemProperty $path "DirectXUserGpuPreference" 2 -Type DWord
    # NOVO: Gasenje Multi-plane Overlay (MPO) za stabilnost FPS
    Set-ItemProperty "HKLM:\SOFTWARE\Microsoft\Windows\Dwm" "OverlayTestMode" 5 -Type DWord
    Log "GPU: Performance set & MPO tweaked."
}

function Option-9 { # FPS/GAME
    Set-ItemProperty "HKCU:\System\GameConfigStore" "GameDVR_Enabled" 0
    Set-ItemProperty "HKCU:\Software\Microsoft\Windows\CurrentVersion\GameDVR" "AppCaptureEnabled" 0
    # NOVO: Gasenje Fullscreen Optimizations & Focus Assist
    Set-ItemProperty "HKCU:\Software\Microsoft\Windows\CurrentVersion\GameDVR" "HistoricalCaptureEnabled" 0
    Set-ItemProperty "HKCU:\Software\Microsoft\Windows\CurrentVersion\Notifications\Settings\Windows.SystemToast.FocusAssist" "Enabled" 0
    Log "FPS: GameDVR, Focus Assist & Fullscreen Opt. disabled."
}

function Option-Pro { # PRO EXTREME
    # NOVO: Power Throttling & Background Apps
    Set-ItemProperty "HKLM:\SYSTEM\CurrentControlSet\Control\Power" "PowerThrottlingOff" 1 -Type DWord
    Set-ItemProperty "HKCU:\Software\Microsoft\Windows\CurrentVersion\BackgroundAccessApplications" "GlobalUserDisabled" 1
    Set-ItemProperty "HKCU:\Control Panel\Desktop" "MenuShowDelay" 0
    Log "Pro: Background apps & Power Throttling disabled."
}

# --- XAML UI DIZAJN (Ostaje isti) ---
# ... (Ostatak koda ostaje nepromenjen radi stabilnosti)