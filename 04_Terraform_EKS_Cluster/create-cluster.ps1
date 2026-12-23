# -------------------------------------------------------------------------------
# Prevent sleep
# -------------------------------------------------------------------------------
# Add-Type -Name Win32 -Namespace PInvoke -MemberDefinition @"
# [DllImport("kernel32.dll")]
# public static extern uint SetThreadExecutionState(uint esFlags);
# "@

# # Use UInt32 explicitly
# $ES_CONTINUOUS      = [uint32]0x80000000
# $ES_SYSTEM_REQUIRED = [uint32]0x00000001

# # Keep system awake
# [PInvoke.Win32]::SetThreadExecutionState($ES_CONTINUOUS -bor $ES_SYSTEM_REQUIRED)
# -------------------------------------------------------------------------------

$ErrorActionPreference = "Stop"

function Run-Terraform($path) {
    if (-Not (Test-Path $path)) {
        throw "Directory not found: $path"
    }

    Set-Location $path
    terraform init
    terraform apply -auto-approve
}

Write-Host "STEP-1: Create VPC"
Run-Terraform "01_VPC_terraform-manifests"

Write-Host "STEP-2: Create EKS Cluster"
Run-Terraform "..\02_EKS_terraform-manifests"

cd ..
Write-Host "✅ Completed successfully!"

# # -------------------------------------------------------------------------------
# # Restore normal behavior
# [PInvoke.Win32]::SetThreadExecutionState([uint32]0x80000000)
# # -------------------------------------------------------------------------------