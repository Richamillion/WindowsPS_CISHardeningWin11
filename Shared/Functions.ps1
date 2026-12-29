# WindowsPS_CISHardeningWin11 - Copyright (C) 2025 Richamillion (https://github.com/Richamillion)
# Licensed under the GNU General Public License v3.0. Keep this notice when you share or change this file.

# Shared\Functions.ps1

# Keep dry-run on if the wrapper already turned it on, or if this module was run with -DryRun
$Global:DryRun = [bool]$Global:DryRun -or [bool]$DryRun

function Set-RegistryValueIfNeeded {
    param (
        [string]$Path,
        [string]$Name,
        [object]$DesiredValue,
        [string]$Type = 'DWord'
    )
    # The modules write paths as 'HKLM\...'. PowerShell needs 'HKLM:\...', otherwise Test-Path
    # looks for a folder on disk and every setting is skipped.
    $Path = $Path -replace '^(HKLM|HKCU)\\', '$1:\'

    # Policy keys often don't exist until something sets them, so create the key when it's missing.
    if (-not (Test-Path $Path)) {
        if ($Global:DryRun) {
            Write-Host "Dry-run: would create $Path and set $Name to '$DesiredValue'"
            return
        }
        try {
            New-Item -Path $Path -Force -ErrorAction Stop | Out-Null
            Write-Host "Created registry key $Path"
        } catch {
            Write-Warning "Could not create $Path. Skipping $Name. $_"
            return
        }
    }

    if (Test-Path $Path) {
        $currentValue = Get-ItemProperty -Path $Path -Name $Name -ErrorAction SilentlyContinue | Select-Object -ExpandProperty $Name
        if ($currentValue -ne $DesiredValue) {
            Write-Host "Updating $Name at $Path from '$currentValue' to '$DesiredValue'"
            if (-not $Global:DryRun) {
                try {
                    Set-ItemProperty -Path $Path -Name $Name -Value $DesiredValue -Type $Type -ErrorAction Stop
                } catch {
                    Write-Warning "Could not set $Name at $Path. $_"
                }
            } else {
                Write-Host "Dry-run: Skipped setting $Name"
            }
        } else {
            Write-Host "$Name at $Path already set to desired value '$DesiredValue'. Skipping."
        }
    } else {
        Write-Warning "Registry path $Path does not exist. Skipping $Name."
    }
}

function Disable-ServiceIfNeeded {
    param (
        [string]$ServiceName
    )
    $svc = Get-Service -Name $ServiceName -ErrorAction SilentlyContinue
    if ($svc) {
        if ($svc.StartType -ne 'Disabled') {
            Write-Host "Disabling service: $ServiceName"
            if (-not $Global:DryRun) {
                Set-Service -Name $ServiceName -StartupType Disabled
            } else {
                Write-Host "Dry-run: Skipped disabling $ServiceName"
            }
        } else {
            Write-Host "Service $ServiceName already disabled. Skipping."
        }
    } else {
        Write-Warning "Service $ServiceName not found."
    }
}

function Set-AuditPolicyIfNeeded {
    param (
        [string]$Subcategory,
        [string]$Success = $null,
        [string]$Failure = $null
    )
    $current = auditpol /get /subcategory:"$Subcategory" | Select-String "$Subcategory"
    if ($current) {
        if ($Success -and ($current -notmatch "Success\s+Enabled")) {
            Write-Host "Enabling Success auditing for $Subcategory"
            if (-not $Global:DryRun) {
                auditpol /set /subcategory:"$Subcategory" /success:enable
            } else {
                Write-Host "Dry-run: Skipped enabling Success for $Subcategory"
            }
        }
        if ($Failure -and ($current -notmatch "Failure\s+Enabled")) {
            Write-Host "Enabling Failure auditing for $Subcategory"
            if (-not $Global:DryRun) {
                auditpol /set /subcategory:"$Subcategory" /failure:enable
            } else {
                Write-Host "Dry-run: Skipped enabling Failure for $Subcategory"
            }
        }
    } else {
        Write-Warning "Audit subcategory $Subcategory not found."
    }
}
