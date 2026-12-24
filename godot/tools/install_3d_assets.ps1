# MAKI ADVENTURE - Install real CC0 GLB assets into the Godot project.
# Run from the repository root in PowerShell:
#   powershell -ExecutionPolicy Bypass -File .\godot\tools\install_3d_assets.ps1
$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $PSScriptRoot
$models = Join-Path $root "assets\models"
New-Item -ItemType Directory -Force -Path $models | Out-Null

$assets = @(
    @{
        Name = "cartoon_lemur.glb"
        Url = "https://cdn.mint.gg/owned-artifacts/8ac57221305929d2c9609ee41b561edb9e1f64088562fc8b395be7a27983024b"
        ExpectedBytes = 1199124
        Source = "https://mint.gg/free-3d-models/cartoon-lemur"
    },
    @{
        Name = "zebu_cattle.glb"
        Url = "https://cdn.mint.gg/owned-artifacts/6f9436ae7fe7788165abbe7c5870297cbdc32a6b481904b154d2cce881fed804"
        ExpectedBytes = 1508500
        Source = "https://mint.gg/free-3d-models/zebu-cattle"
    },
    @{
        Name = "african_village_house.glb"
        Url = "https://cdn.mint.gg/owned-artifacts/1a92f6aa456a0622a292d19de7430476b91441eefe1d049a52bbfb16933ce147"
        ExpectedBytes = 2163956
        Source = "https://mint.gg/free-3d-models/african-village-house"
    },
    @{
        Name = "baobab_tree_lod2.glb"
        Url = "https://tevy.dev/models/baobab-tree/v1/lod2.glb"
        ExpectedBytes = 267264
        Source = "https://tevy.dev/models/baobab-tree"
    }
)

foreach ($asset in $assets) {
    $destination = Join-Path $models $asset.Name
    if (Test-Path $destination) {
        Write-Host "Already present: $($asset.Name)"
        continue
    }
    Write-Host "Downloading $($asset.Name)..."
    Invoke-WebRequest -Uri $asset.Url -OutFile $destination
    $file = Get-Item $destination
    if ($file.Length -lt 10000) {
        Remove-Item $destination -Force
        throw "Downloaded file is too small or invalid: $($asset.Name)"
    }
    Write-Host ("Installed {0} ({1:N0} bytes)" -f $asset.Name, $file.Length)
}
Write-Host "GLB assets installed in godot/assets/models. Open project.godot and wait for Godot import."
