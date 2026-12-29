# WindowsPS_CISHardeningWin11

PowerShell scripts that apply CIS-style hardening to Windows 11 machines, including ones that are not joined to a domain, by setting the registry values, audit policies, services and firewall settings a CIS benchmark checks for.

Most of the recommendations to harden Windows 11 machines are based on GPOs or simply recommend you spin up a CIS Hardened image in the cloud. While this is great, I wanted to create a script for non-domain joined machines, or at least, a generic script that could be run by another service. I could not find any examples to go off of so I took the results from a SIEM, exported them, and converted the values into Powershell commands that can be run locally or remotely. The scripts modifies registry keys to get the necessary results.

PLEASE REVIEW THE CODE AND COMMENT OUT ANYTHING YOU DO NOT NEED OR THAT MAY CAUSE ISSUES IN YOUR ENVIRONMENT!

To run locally, copy all the Powershell files to C:\ComplianceToolkit, open Powershell as an Administrator, and execute .\Run-ComplianceToolkit.ps1 -DryRun (Remove -DryRun when you want it to make changes)

To run remotely on another computer be sure to first edit the $computers variable in the Deploy-ComplianceToolkitRemotely.ps1 file based on your use case. You can list them in an array or use Get-ADComputer to filter to your liking. Copy all the Powershell files to C:\ComplianceToolkit, open Powershell as an Administrator and execute .\Deploy-ComplianceToolkitRemotely.ps1 -DryRun (Remove -DryRun when you want it to make changes). It'll ask you for credentials and provided the account you provide has the appropriate permissions and your AV doesn't block it, will perform a DryRun or remediate accordingly! ;)

## Modules

| Script | What it changes |
|---|---|
| `AccountPolicies.ps1` | Password length, history and age, lockout and related account settings |
| `AuditPolicies.ps1` | Advanced audit policy subcategories |
| `DefenderHardening.ps1` | Microsoft Defender settings |
| `FirewallConfig.ps1` | Turns on all three firewall profiles, blocks inbound by default, turns on logging |
| `BitLockerConfig.ps1` | BitLocker policy for OS, fixed and removable drives |
| `DeviceGuard.ps1` | Virtualization-based security and Credential Guard |
| `PrivacyControls.ps1` | Telemetry and privacy settings |
| `RemoteDesktopLockdown.ps1` | **Turns Remote Desktop off** and locks down RDP settings |
| `WindowsUpdate.ps1` | Windows Update policy |
| `ServiceHardening.ps1` | Disables services the benchmark flags |
| `MiscUXLockdown.ps1` | Other UI and system settings |

`Run-ComplianceToolkit.ps1` runs them all in that order and writes a log to `Logs\`. `Deploy-ComplianceToolkitRemotely.ps1` copies the folder to each computer in `$computers` and runs it there over PowerShell remoting, saving each machine's output to `RemoteLogs\`.

Before you run it on a machine you manage remotely, note that the RDP and firewall modules can cut off remote access. Comment those lines out if you need them.

## License

Copyright (C) 2025 [Richamillion](https://github.com/Richamillion). Licensed under the [GNU General Public License v3.0](LICENSE): you can use, share and change it, as long as you keep this credit and share your changes under the same license.
