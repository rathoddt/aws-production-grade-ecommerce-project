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
# Stop execution on error
$ErrorActionPreference = "Stop"

Write-Host "==============================="
Write-Host "STEP-1: Destroy EKS Cluster"
Write-Host "==============================="

Set-Location "02_EKS_terraform-manifests"
terraform init
terraform destroy -auto-approve

Write-Host ""
Write-Host "🧹 Cleaning up local Terraform cache..."

Remove-Item -Recurse -Force ".terraform" -ErrorAction SilentlyContinue
Remove-Item -Force ".terraform.lock.hcl" -ErrorAction SilentlyContinue

Write-Host ""
Write-Host "==============================="
Write-Host "STEP-2: Destroy VPC"
Write-Host "==============================="

Set-Location "..\01_VPC_terraform-manifests"
terraform init
terraform destroy -auto-approve

Write-Host ""
Write-Host "🧹 Cleaning up local Terraform cache..."

Remove-Item -Recurse -Force ".terraform" -ErrorAction SilentlyContinue
Remove-Item -Force ".terraform.lock.hcl" -ErrorAction SilentlyContinue

cd ..
Write-Host ""
Write-Host "✅ EKS Cluster and VPC destroyed and cleaned up successfully!"
# -------------------------------------------------------------------------------
# Restore normal behavior
# [PInvoke.Win32]::SetThreadExecutionState([uint32]0x80000000)
# -------------------------------------------------------------------------------