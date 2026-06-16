# Get the variable-value from the Azure Function App
function Get-FunctionAppSettingValue {
    param (
        [Parameter(Mandatory = $true)]
        [string] $ResourceGroupName,

        [Parameter(Mandatory = $true)]
        [string] $FunctionAppName,

        [Parameter(Mandatory = $true)]
        [string] $SettingName
    )

       
    $value = az functionapp config appsettings list `
        --resource-group $ResourceGroupName `
        --name $FunctionAppName `
        --query "[?name=='$SettingName'].value | [0]" `
        --output tsv 2>&1

    if ($LASTEXITCODE -ne 0) {
        throw "Failed to read app settings from Function App '$FunctionAppName'. Azure CLI returned: $value"
    }

    return $value
}

