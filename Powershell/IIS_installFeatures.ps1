<#

author:dfn5002
obj: Powershell script to proceed through list of servers and install IIS  and certain dotnet frameworks. Transcript file will be logged with details.
This is split into 3 phases:
Install main IIS feature
Install additional IIS features
Install dotnet hosting 

PreReq:
Ensure you have dotnet-hosting file on your local machine.
Ensure path to donet hosting file on local machine is placed in $source var.
Ensure name of dotnet hosting file on remote machine matches the one listed on "Invoke-Command" line.

#>

function LogMsg {
    param ([string] $msg)
    $time = "[{0:MM/dd/yy} {0:HH:mm:ss}]" -f (Get-Date)
    Write-Host $time $msg
}

$date = Get-Date -format "dd-MMM-yyyy"
$LogFile="C:\IISInstall_logger"+"_"+ $env:COMPUTERNAME + "_" + $date+".txt"

Remove-item -path $LogFile
$ErrorActionPreference="SilentlyContinue"
Stop-Transcript | out-null
$ErrorActionPreference = "Continue"
Start-Transcript -path $LogFile -Force

$servers= Get-Content "C:\winHosts2.txt"

$source="C:\ManualPackages\dotnet-hosting-6.0.2-win.exe" #location of dotnet-hosting.exe on local machine


foreach ($server in $servers) {
    LogMsg "Attemping to connect to $server"
    if (Test-Connection $server) {
        LogMsg "Connection to $server established!"
        LogMsg "Attemping to install main IIS feature: Web-Server"
        Install-WindowsFeature -ComputerName $server -Name Web-Server -IncludeManagementTools
        LogMsg "End of installing main IIS feature on $server."
        LogMsg "Now Installing remaining IIS additional features on $server."
        #Install-WindowsFeature -ComputerName $server -Name Web-Default-Doc -IncludeManagementTools
        #Install-WindowsFeature -ComputerName $server -Name Web-Dir-Browsing -IncludeManagementTools
        #Install-WindowsFeature -ComputerName $server -Name Web-Http-Errors -IncludeManagementTools
        #Install-WindowsFeature -ComputerName $server -Name Web-Static-Content -IncludeManagementTools
        Install-WindowsFeature -ComputerName $server -Name Web-Http-Redirect -IncludeManagementTools
        #Install-WindowsFeature -ComputerName $server -Name Web-Http-Logging -IncludeManagementTools
        Install-WindowsFeature -ComputerName $server -Name Web-Log-Libraries -IncludeManagementTools
        Install-WindowsFeature -ComputerName $server -Name Web-Request-Monitor -IncludeManagementTools
        Install-WindowsFeature -ComputerName $server -Name Web-Http-Tracing -IncludeManagementTools
        #Install-WindowsFeature -ComputerName $server -Name Web-Stat-Compression -IncludeManagementTools
        #Install-WindowsFeature -ComputerName $server -Name Web-Filtering -IncludeManagementTools
        Install-WindowsFeature -ComputerName $server -Name Web-Basic-Auth -IncludeManagementTools
        Install-WindowsFeature -ComputerName $server -Name Web-Windows-Auth -IncludeManagementTools
        #Install-WindowsFeature -ComputerName $server -Name Web-Net-Ext -IncludeManagementTools
        Install-WindowsFeature -ComputerName $server -Name Web-Net-Ext45 -IncludeManagementTools
        Install-WindowsFeature -ComputerName $server -Name Web-ASP -IncludeManagementTools
        Install-WindowsFeature -ComputerName $server -Name Web-Asp-Net45 -IncludeManagementTools
        Install-WindowsFeature -ComputerName $server -Name Web-CGI -IncludeManagementTools
        #Install-WindowsFeature -ComputerName $server -Name Web-ISAPI-Ext -IncludeManagementTools
        #Install-WindowsFeature -ComputerName $server -Name Web-ISAPI-Filter -IncludeManagementTools
        #Install-WindowsFeature -ComputerName $server -Name Web-Mgmt-Console -IncludeManagementTools
        Install-WindowsFeature -ComputerName $server -Name Web-Mgmt-Compat -IncludeManagementTools
        #Install-WindowsFeature -ComputerName $server -Name Web-Metabase -IncludeManagementTools
        Install-WindowsFeature -ComputerName $server -Name Web-Lgcy-Mgmt-Console -IncludeManagementTools
        Install-WindowsFeature -ComputerName $server -Name Web-Lgcy-Scripting -IncludeManagementTools
        #Install-WindowsFeature -ComputerName $server -Name Web-WMI -IncludeManagementTools

        LogMsg "End of installing additional IIS features on $server."
        LogMsg "Now copying dotnet-hosting.exe from local to $server C: drive."
        Copy-Item -Path $source -Destination \\$server\C$ #copy to remote machine.
        #below shows how to trigger exe on remote machine. we first need to start cmd.exe on machine then pass path to exe.
        Invoke-Command -ComputerName $server -ScriptBlock {cmd.exe /c C:\dotnet-hosting-6.0.2-win.exe /install /quiet /norestart} -Verbose
        LogMsg "End of installting dotnet-hosting.exe on $server."
        LogMsg "Installation of IIS and required features are complete on $server."

    }
    else {
        LogMsg "Unable to connect to $server."
    }
}
LogMsg "End of Script."

Stop-Transcript