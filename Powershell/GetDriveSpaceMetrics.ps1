
<#
Author: dfn5002
Get Used and Available Disk space per drive on a machine.
Default is to use local machine but can be used for other machines on network by adding machine name in call ie. DriveSpace remotemachine.domain.com
#>
param( [string] $strComputer= $env:COMPUTERNAME)
function DriveSpace {

    # Does the server responds to a ping (otherwise the WMI queries will fail)
    $query = "select * from win32_pingstatus where address = '$strComputer'"
    $result = Get-WmiObject -query $query

    if ($result.protocoladdress) {

        # Get the Disks for this computer, filter drive types if needed
        #$colDisks = get-wmiobject Win32_LogicalDisk -computername $strComputer -Filter "DriveType = 3"
        $colDisks = get-wmiobject Win32_LogicalDisk -computername $strComputer

        # For each disk calculate the free space
        foreach ($disk in $colDisks) {
           if ($disk.size -gt 0) {
              $PercentFree = [Math]::round((($disk.freespace/$disk.size) * 100))
              $PercentUsed = 100- $PercentFree
           }
           else {
                $PercentFree = 0
                $PercentUsed = 0
           
           }

           $results += [PSCustomObject]@{
                Machine= $strComputer
                Drive = $disk.DeviceID
                'Free Space %' = $PercentFree
                'Used Space %' = $PercentUsed
           }
           
        }
    }

    $results | Format-Table -AutoSize
}


DriveSpace $strComputer

