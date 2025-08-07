<#
Author: dfn5002
Obj: Script to remove SSL certs if cert is valid for more than acceptable amount of days AND if cert Subject matches the input file.

Script will create a log file C:\CertRemovalLog_date.txt . 

#>
#Enter path to hosts file
$servers= Get-Content C:\servers.txt


$date = Get-Date -format "dd-MMM-yyyy"

$LogFile="C:\CertRemovalLog" + "_" + $date+".txt"

Remove-item -path $LogFile -Force
$ErrorActionPreference="SilentlyContinue"
Stop-Transcript | out-null
$ErrorActionPreference = "Continue"
Start-Transcript -path $LogFile -Force

function LogMsg {
    $msg=$args[0]
    $extra=$args[1]
    $time = "[{0:MM/dd/yy} {0:HH:mm:ss}]" -f (Get-Date)
    Write-Host $time $msg $extra
}


function IsNullOrEmpty {
	param
	(
		[string]$str
	)
	$returnVal=$FALSE
	if ([string]::IsNullOrEmpty($str))
	{
		$returnVal=$TRUE
	}
	return $returnVal
}

Foreach($server in $servers) {
    $val = "CN=" + $server

    LogMsg "Checking $server"
    #Get results first
    $serviceini= "Invoke-Command -ComputerName " + $server + " -ScriptBlock {Get-ChildItem Cert:\localMachine -Recurse | Where-Object { " + "$"+"_.Subject -match "+"'CN=" +$server+ "'}}"
    $response= Invoke-Expression $serviceini

    LogMsg $response.count " certs found on $server"

    #Review each cert in response
    foreach($c in $response) {
        $days=0
        $days=$c.NotAfter- $c.NotBefore
        $days=$days.Days
        LogMsg $c.Thumbprint " valid for $days days"
    
        #if valid for more than allowed days, remove cert
        if ($days -gt 365) {
            LogMsg $c.Thumbprint "needs to be removed, attempting to remove"
            #$servicecmd= "Invoke-Command -ComputerName " + $server + " -ScriptBlock {Get-ChildItem Cert:\localMachine -Recurse | Where-Object { " + "$"+"_.Subject -match "+"'CN=" +$server+ "'} | Remove-item -Force}"
            $servicecmd= "Invoke-Command -ComputerName " + $server + " -ScriptBlock {Get-ChildItem Cert:\localMachine -Recurse | Where-Object { " + "$"+"_.Thumbprint -match "+"'" +$c.Thumbprint+ "'} | Remove-item -Force}"
            #LogMsg $servicecmd
            $results= Invoke-Expression $servicecmd

            #verify cert was removed
            $servicecheck= "Invoke-Command -ComputerName " + $server + " -ScriptBlock {Get-ChildItem Cert:\localMachine -Recurse | Where-Object { " + "$"+"_.Thumbprint -match "+"'" +$c.Thumbprint+ "'}}"
            $checkcmd= Invoke-Expression $servicecheck
            if (IsnullOrEmpty($checkcmd)) {
                LogMsg $c.Thumbprint " removed successfully"
            }
            else {
                LogMsg $c.Thumbprint " is still present on $server"
            }
        }
    }
    



}

LogMsg "End of Script"
Stop-Transcript