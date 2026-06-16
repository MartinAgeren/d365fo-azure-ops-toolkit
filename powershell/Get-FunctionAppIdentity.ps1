# Make sure that the function app that is queried is the one you expect
function Get-FunctionAppIdentity {
    param (
        [Parameter(Mandatory = $true)]
        [string] $ResourceGroupName,

        [Parameter(Mandatory = $true)]
        [string] $FunctionAppName
    )

    $json = az functionapp show `
        --resource-group $ResourceGroupName `
        --name $FunctionAppName `
        --output json 2>&1

    if ($LASTEXITCODE -ne 0) {
        throw "Function App '$FunctionAppName' was not found or could not be read. Azure CLI returned: $json"
    }

    return $json | ConvertFrom-Json
}
