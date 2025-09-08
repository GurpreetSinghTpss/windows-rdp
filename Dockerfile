# Simple Windows RDP Container - No Authentication Test
FROM mcr.microsoft.com/windows/servercore:ltsc2022

# Set PowerShell as default shell
SHELL ["powershell", "-Command", "$ErrorActionPreference = 'Stop';"]

# Enable RDP with no authentication
RUN Set-ItemProperty -Path 'HKLM:\System\CurrentControlSet\Control\Terminal Server' -Name 'fDenyTSConnections' -Value 0; \
    Enable-NetFirewallRule -DisplayGroup 'Remote Desktop'; \
    Set-ItemProperty -Path 'HKLM:\System\CurrentControlSet\Control\Terminal Server\Winstations\RDP-Tcp' -Name 'UserAuthentication' -Value 0; \
    Set-ItemProperty -Path 'HKLM:\System\CurrentControlSet\Control\Terminal Server\Winstations\RDP-Tcp' -Name 'SecurityLayer' -Value 0; \
    Set-ItemProperty -Path 'HKLM:\System\CurrentControlSet\Control\Terminal Server' -Name 'fAllowToGetHelp' -Value 1

# Enable Guest account and set no password
RUN Enable-LocalUser -Name 'Guest'; \
    Set-LocalUser -Name 'Guest' -Password (ConvertTo-SecureString '' -AsPlainText -Force); \
    Add-LocalGroupMember -Group 'Remote Desktop Users' -Member 'Guest'

# Start RDP service automatically
RUN Set-Service -Name 'TermService' -StartupType Automatic

# Create simple startup script
RUN echo 'Start-Service -Name TermService' > C:\start.ps1; \
    echo 'Write-Host "RDP enabled on port 3389 - Guest access (no password)"' >> C:\start.ps1; \
    echo 'while ($true) { Start-Sleep -Seconds 60 }' >> C:\start.ps1

# Expose RDP port
EXPOSE 3389

# Start RDP and keep container running
CMD ["powershell", "-File", "C:\\start.ps1"]
